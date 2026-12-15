# ADR-001: Unity Catalog Organization

The Olist data warehouse will follow a medallion architecture, with source files first stored in a landing area before processing through Bronze, Silver, and Gold layers.

```
olist_warehouse
├── bronze
├── silver
└── gold
```

## Context

Data from CSV files were profiled to be sources for our data warehouse in Databricks. Source profiling established record counts, validated candidate primary keys, and identified relationships and table grains across five datasets. The source profiling established five core datasets:

| Source | Records | Key |
|---|---:|---|
| Orders | 99,441 | `order_id` |
| Order Items | 112,650 | `order_id`, `order_item_id` |
| Payments | 103,886 | `order_id`, `payment_sequential` |
| Customers | 99,441 | `customer_id` |
| Products | 32,951 | `product_id` |

## Decision

Organize the Olist data warehouse within one Unity Catalog catalog, olist_warehouse, containing separate landing, bronze, silver, and gold schemas. This structure supports the planned medallion architecture while keeping related data assets under a consistent namespace.

| Design consideration | Assessment |
|---|---|
| Security | Separate catalogs provide stronger administrative separation |
| Business requirements | Sales, marketing, and operations share related data |
| Project scale | Five related datasets do not currently justify multiple catalogs |
| Maintainability |	Multiple catalogs introduce unnecessary organization |

For example, the Orders dataset connects to Customers, Order Items, and Payments. Those relationships allow us to analyze customer purchasing behavior, fulfillment, and recorded payment activity.

## Alternatives Considered

A multi-catalog architecture was considered, with separate catalogs for Bronze, Silver, and Gold. This approach could provide stronger administrative and governance boundaries, particularly in larger organizations with independently managed departments, distinct data ownership, or different regulatory requirements. However, the Olist warehouse currently consists of five closely related source datasets without identified requirements for catalog-level isolation. Separate catalogs would introduce additional administrative complexity without a demonstrated benefit for this project's scope.

## Rationale

A one catalog, separate schemas was selected to centralize related datasets under a consistent namespace. Although separate catalogs could provide stronger governance boundaries, the project's five source datasets share related analytical purposes and do not currently require strict catalog-level isolation. Organizing Bronze, Silver, and Gold as schemas within one catalog improves visual discoverability, naming consistency, and administrative maintainability while avoiding unnecessary fragmentation.

## Tradeoffs

The single-catalog design simplifies navigation, naming conventions, and administrative maintenance. However, it provides less catalog-level isolation than a multi-catalog design, potentially requiring more granular schema- and object-level permissions if the warehouse later introduces different security or ownership requirements.