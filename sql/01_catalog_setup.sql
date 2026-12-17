-- Create Catalog
CREATE CATALOG IF NOT EXISTS olist_warehouse;

-- Create Schemas
CREATE SCHEMA IF NOT EXISTS olist_warehouse.landing;

CREATE SCHEMA IF NOT EXISTS olist_warehouse.bronze;

CREATE SCHEMA IF NOT EXISTS olist_warehouse.silver;

CREATE SCHEMA IF NOT EXISTS olist_warehouse.gold;

-- Create Volume to hold data
CREATE VOLUME IF NOT EXISTS
olist_warehouse.landing.source_files;

-- Preview the uploaded Orders file
SELECT *
FROM read_files(
  '/Volumes/olist_warehouse/landing/source_files/orders/',
  format => 'csv',
  header => true
)
LIMIT 10;

-- Check whether the preview reports any rescued values across the source
SELECT
    COUNT(*) AS total_rows,
    COUNT(_rescued_data) AS rescued_rows
FROM read_files(
    '/Volumes/olist_warehouse/landing/source_files/orders/',
    format => 'csv',
    header => true
);

-- Preview the uploaded Order Items file
SELECT * 
FROM read_files(
    '/Volumes/olist_warehouse/landing/source_files/order_items/',
    format => 'csv',
    header => true,
    inferschema => false
)
LIMIT 10;