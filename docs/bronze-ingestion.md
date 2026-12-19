# ADR-002: Bronze Ingestion and Silver Reconciliation

The Olist data warehouse Bronze layer will track processed files, append source observations, and retain ingestion metadata.

## Context

Our warehouse ingests five historical Olist CSV extracts alongside incremental batches containing new orders, late-arriving records, and status corrections. Running on Databricks Free Edition, the pipeline must:

* Prevent duplicate file ingestion on repeated executions and ensure business-record reconciliation produces consistent results when rerun - idempotency.
* Preserve raw source observations while maintaining a single, accurate current state per entity.
* Handle out-of-order arrivals and valid status reversals (e.g., shipped -> canceled) without corrupting business timelines.

## Decision

We will separate file-level ingestion from business-key state resolution across Landing, Bronze, and Silver:

1. **Landing**: Store initial CSV extracts and incremental batch files in Unity Catalog.
2. **Bronze (Append-Only via COPY INTO)**: Load files using Databricks COPY INTO, appending all rows with ingestion metadata (`source_file`, `source_file_modified_at`, `ingested_at`, `ingestion_batch_id`, and optional `record_hash`) without modifying existing rows.
3. **Silver (Incremental Upsert via MERGE INTO)**: Reconcile Bronze observations using each source's validated candidate key, as defined below, using  business-event / source_updated_at timestamps rather than `ingested_at`. Apply newer updates while flagging unusual transitions (`requires_review = True`) without blocking ingestion.
4. **Payments**: Append all incoming payment observations in Bronze so late-arriving payments reconcile cleanly against existing orders while preserving arrival history.

| Silver entity | Business key |
|---|---|
| Orders | `order_id` |
| Order Items | (`order_id`, `order_item_id`) |
| Payments | (`order_id`, `payment_sequential`) |
| Customers | `customer_id` |
| Products | `product_id` |

### Incremental Update Strategy: Complete Replacement Records (Option A)

* **Decision:** Simulated incremental batches will contain complete replacement records rather than partial field updates. Each incoming record represents the authoritative state of its business entity at the specified `source_updated_at`.
* **NULL Handling:** NULL values in newer authoritative records will replace existing values in Silver, rather than automatically preserving previous values through `COALESCE`.
* **Chronology Validation:** Silver will compare `source_updated_at` values to prevent older, late-arriving observations from overwriting newer records.
* **Row-Level Validation:** Unusual changes, such as `delivered` → `shipped` or removal of a delivery timestamp, will trigger `requires_review = TRUE` when the update is otherwise valid.
* **Conflict Handling:** Records with missing or conflicting authoritative update information will be flagged and held from automatic reconciliation until their precedence can be established.
* **Historical Preservation:** Bronze will retain prior source observations. Delta Lake table history may provide additional recovery and auditing capabilities, subject to retention settings.

### Data Quality Finding on Bronze

Identified 23 delivered orders with at least one missing lifecycle timestamp. This included 14 missing approval timestamps, 2 missing carrier handoff timestamps, and 8 missing customer delivery timestamps. No malformed timestamp values were detected. These records will be preserved in Silver, with a data quality flag for review rather than attempting to reconstruct missing dates.

* 23 delivered orders have at least one missing lifecycle timestamp.
* 14 have missing approval timestamps.
* 2 have missing carrier timestamps.
* 8 have missing customer delivery timestamps.
* No malformed timestamp values were identified.

**Rationale:** Complete replacement records simplify incremental `MERGE` operations and eliminate ambiguity between omitted fields and intentionally cleared values. Although full-row replacement introduces the risk of overwriting valid information, source-version checks, row-level validation, and preserved Bronze history provide safeguards.

**Tradeoff:** Complete replacement records require more data per update and depend on reliable source timestamps and validation rules. However, they reduce the complexity of distinguishing absent values from explicit NULL corrections.

## Alternatives considered

* **Full Refresh**: Rejected because it can remove historical observations on partial extracts and does not scale or support incremental batch workflows.
* **Auto Loader (cloudFiles)**: Well-suited for continuous streaming at massive file scale, but adds checkpoint and streaming-state overhead unnecessary for five historical CSVs and small scheduled batches.
* **Custom PySpark Ingestion (spark.read)**: Rejected because it lacks native file-path tracking and creates duplicate rows on reruns without custom state management.
* **Overwrites in Bronze**: Rejected because mutating raw records breaks audit lineage and prevents deterministic Silver rebuilds.

## Rationale

* **Right-Sized for Bounded Batches**: `COPY INTO` provides built-in, retryable SQL idempotency via the Delta transaction log without streaming checkpoint complexity or Free Edition resource strain.
* **Clean Separation of Concerns**: Append-only Bronze preserves raw audit history as a design convention, while Silver `MERGE` isolates deduplication, chronology resolution, and quality checks.
* **Business Chronology Over Arrival Order**: Ordering Silver updates by business-event timestamps prevents delayed files from rolling statuses backward while allowing missing milestone dates to backfill.
* **Non-Blocking Anomaly Detection**: Accepting newer corrections (e.g., post-shipment cancellations) while setting `requires_review = True` supports accurate operational reporting and downstream financial reconciliation.
  
## Idempotency and change handling

* **Repeated Execution (Same File)**: `COPY INTO` tracks loaded file paths in the Delta transaction log and skips previously ingested files on reruns. Even if identical business data arrives under a new filename, Silver's `MERGE` matches on the business key and produces no duplicate entities. Silver will deduplicate incoming observations by their candidate business keys before `MERGE` and enforce unique current-state records.
* **New Batch Files (orders_batch_002.csv)**: `COPY INTO` detects new file paths and appends their rows to Bronze tagged with _metadata (source_file, source_file_modified_at) and ingested_at.
* **Late-Arriving / Out-of-Order Records**: Bronze appends the delayed observation. During Silver `MERGE`, candidate rows are ranked by business event time (source_updated_at / milestone timestamps), preventing an older delayed event (e.g., a late approved record) from overwriting a newer business state (shipped), while allowing missing milestone timestamps to be backfilled via `COALESCE` based on whether each batch contains complete replacement records or partial updates.
* **Corrected Records & Unusual Transitions**: When a newer source_updated_at timestamp carries an unexpected state transition (such as shipped -> canceled), Silver applies the newer status, retains prior milestone dates, and sets `requires_review = True` so analysts can investigate without stalling the pipeline.
* **Tie-Breaking & Missing Timestamps**: Missing milestone dates may be backfilled where appropriate. Complete replacement records and partial updates will follow different null-handling rules to prevent unintended retention or removal of existing values.

## Tradeoffs

* Because historical Olist CSVs are static snapshots without a general `source_updated_at` or payment timestamp, simulated batches must inject explicit update timestamps, and payment metrics need to distinguish arrival time from customer payment time.
* Append-only ingestion increases storage over time and relies on pipeline discipline instead of physical locks to keep Bronze unchanged.
* Deduplicating intra-batch rows, ranking by business chronology, and flagging anomalous transitions require stricter SQL/PySpark logic than simple overwrites.
* If ingestion later scales to millions of frequent file drops, `COPY INTO` may benefit from migrating to **Auto Loader** if file volumes, arrival frequency, or latency requirements increase.