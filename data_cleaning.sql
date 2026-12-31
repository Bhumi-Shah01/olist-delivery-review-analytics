/* ============================================================================
   01_DATA_PROFILING_AND_VALIDATION.SQL
   Project: Olist E-Commerce SQL Analysis
   Database: project1
   Purpose:
     1. Missing value (NULL) audits across all 9 raw tables
     2. Duplicate row & primary/composite key checks
     3. Referential integrity (orphan record) validation
     4. Missing English category translation & date/geolocation sanity checks
   ============================================================================ */

USE project1;
GO


/* ============================================================================
   SECTION 1: MISSING VALUE (NULL) AUDITS
   ============================================================================ */

-- 1.1 Customers
SELECT
    COUNT(CASE WHEN customer_id IS NULL THEN 1 END)              AS null_customer_id,
    COUNT(CASE WHEN customer_unique_id IS NULL THEN 1 END)       AS null_unique_id,
    COUNT(CASE WHEN customer_zip_code_prefix IS NULL THEN 1 END) AS null_zip_code,
    COUNT(CASE WHEN customer_city IS NULL THEN 1 END)            AS null_city,
    COUNT(CASE WHEN customer_state IS NULL THEN 1 END)           AS null_state
FROM customers;

-- 1.2 Orders (overall NULL counts)
SELECT
    COUNT(CASE WHEN customer_id IS NULL THEN 1 END)                   AS null_customer_id,
    COUNT(CASE WHEN order_status IS NULL THEN 1 END)                  AS null_status,
    COUNT(CASE WHEN order_purchase_timestamp IS NULL THEN 1 END)      AS null_purchase_time,
    COUNT(CASE WHEN order_approved_at IS NULL THEN 1 END)             AS null_approved_at,
    COUNT(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 END)  AS null_carrier_date,
    COUNT(CASE WHEN order_delivered_customer_date IS NULL THEN 1 END) AS null_customer_date,
    COUNT(CASE WHEN order_estimated_delivery_date IS NULL THEN 1 END) AS null_estimated_date
FROM orders;

-- 1.3 Orders (NULL breakdown by order_status)
SELECT
    order_status,
    COUNT(*)                                                          AS total_orders,
    COUNT(CASE WHEN order_approved_at IS NULL THEN 1 END)             AS null_approved_at,
    COUNT(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 END)  AS null_carrier_date,
    COUNT(CASE WHEN order_delivered_customer_date IS NULL THEN 1 END) AS null_customer_date
FROM orders
GROUP BY order_status;

-- 1.4 Order Items
SELECT
    COUNT(CASE WHEN order_id IS NULL THEN 1 END)            AS null_order_id,
    COUNT(CASE WHEN order_item_id IS NULL THEN 1 END)       AS null_order_item_id,
    COUNT(CASE WHEN product_id IS NULL THEN 1 END)          AS null_product_id,
    COUNT(CASE WHEN seller_id IS NULL THEN 1 END)           AS null_seller_id,
    COUNT(CASE WHEN shipping_limit_date IS NULL THEN 1 END) AS null_shipping_limit,
    COUNT(CASE WHEN price IS NULL THEN 1 END)               AS null_price,
    COUNT(CASE WHEN freight_value IS NULL THEN 1 END)       AS null_freight_value
FROM order_items;

-- 1.5 Order Payments
SELECT
    COUNT(CASE WHEN order_id IS NULL THEN 1 END)             AS null_order_id,
    COUNT(CASE WHEN payment_sequential IS NULL THEN 1 END)   AS null_sequential,
    COUNT(CASE WHEN payment_type IS NULL THEN 1 END)         AS null_payment_type,
    COUNT(CASE WHEN payment_installments IS NULL THEN 1 END) AS null_installments,
    COUNT(CASE WHEN payment_value IS NULL THEN 1 END)        AS null_payment_value
FROM order_payments;

-- 1.6 Order Reviews
SELECT
    COUNT(CASE WHEN review_id IS NULL THEN 1 END)               AS null_review_id,
    COUNT(CASE WHEN order_id IS NULL THEN 1 END)                AS null_order_id,
    COUNT(CASE WHEN review_score IS NULL THEN 1 END)            AS null_review_score,
    COUNT(CASE WHEN review_comment_title IS NULL THEN 1 END)    AS null_comment_title,
    COUNT(CASE WHEN review_comment_message IS NULL THEN 1 END)  AS null_comment_message,
    COUNT(CASE WHEN review_creation_date IS NULL THEN 1 END)    AS null_creation_date,
    COUNT(CASE WHEN review_answer_timestamp IS NULL THEN 1 END) AS null_answer_timestamp
FROM order_reviews;

-- 1.7 Products
SELECT
    COUNT(CASE WHEN product_id IS NULL THEN 1 END)                 AS null_product_id,
    COUNT(CASE WHEN product_category_name IS NULL THEN 1 END)      AS null_category,
    COUNT(CASE WHEN product_name_lenght IS NULL THEN 1 END)        AS null_name_length,
    COUNT(CASE WHEN product_description_lenght IS NULL THEN 1 END) AS null_description_length,
    COUNT(CASE WHEN product_photos_qty IS NULL THEN 1 END)         AS null_photo_qty,
    COUNT(CASE WHEN product_weight_g IS NULL THEN 1 END)           AS null_weight_g,
    COUNT(CASE WHEN product_length_cm IS NULL THEN 1 END)          AS null_length_cm,
    COUNT(CASE WHEN product_height_cm IS NULL THEN 1 END)          AS null_height_cm,
    COUNT(CASE WHEN product_width_cm IS NULL THEN 1 END)           AS null_width_cm
FROM products;

-- 1.8 Sellers
SELECT
    COUNT(CASE WHEN seller_id IS NULL THEN 1 END)              AS null_seller_id,
    COUNT(CASE WHEN seller_zip_code_prefix IS NULL THEN 1 END) AS null_zip_code,
    COUNT(CASE WHEN seller_city IS NULL THEN 1 END)            AS null_city,
    COUNT(CASE WHEN seller_state IS NULL THEN 1 END)           AS null_state
FROM sellers;

-- 1.9 Geolocation
SELECT
    COUNT(CASE WHEN geolocation_zip_code_prefix IS NULL THEN 1 END) AS null_zip_code,
    COUNT(CASE WHEN geolocation_lat IS NULL THEN 1 END)             AS null_latitude,
    COUNT(CASE WHEN geolocation_lng IS NULL THEN 1 END)             AS null_longitude,
    COUNT(CASE WHEN geolocation_city IS NULL THEN 1 END)            AS null_city,
    COUNT(CASE WHEN geolocation_state IS NULL THEN 1 END)           AS null_state
FROM geolocation;

-- 1.10 Product Category Name Translation
SELECT
    COUNT(CASE WHEN product_category_name IS NULL THEN 1 END)         AS null_category_name,
    COUNT(CASE WHEN product_category_name_english IS NULL THEN 1 END) AS null_english_name
FROM product_category_name_translation;


/* ============================================================================
   SECTION 2: DUPLICATE KEY & EXACT DUPLICATE ROW CHECKS
   ============================================================================ */

-- 2.1 Primary / Composite Key Uniqueness
SELECT customer_id, COUNT(*) AS dup_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*) AS dup_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT order_id, order_item_id, COUNT(*) AS dup_count
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

SELECT order_id, payment_sequential, COUNT(*) AS dup_count
FROM order_payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

SELECT review_id, order_id, COUNT(*) AS dup_count
FROM order_reviews
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) AS dup_count
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT seller_id, COUNT(*) AS dup_count
FROM sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;

-- 2.2 Full-Row Exact Duplicate Checks
SELECT
    customer_id, customer_unique_id, customer_zip_code_prefix,
    customer_city, customer_state, COUNT(*) AS row_count
FROM customers
GROUP BY
    customer_id, customer_unique_id, customer_zip_code_prefix,
    customer_city, customer_state
HAVING COUNT(*) > 1;

SELECT
    order_id, customer_id, order_status, order_purchase_timestamp,
    order_approved_at, order_delivered_carrier_date,
    order_delivered_customer_date, order_estimated_delivery_date,
    COUNT(*) AS row_count
FROM orders
GROUP BY
    order_id, customer_id, order_status, order_purchase_timestamp,
    order_approved_at, order_delivered_carrier_date,
    order_delivered_customer_date, order_estimated_delivery_date
HAVING COUNT(*) > 1;

SELECT
    order_id, order_item_id, product_id, seller_id,
    shipping_limit_date, price, freight_value, COUNT(*) AS row_count
FROM order_items
GROUP BY
    order_id, order_item_id, product_id, seller_id,
    shipping_limit_date, price, freight_value
HAVING COUNT(*) > 1;

SELECT
    order_id, payment_sequential, payment_type,
    payment_installments, payment_value, COUNT(*) AS row_count
FROM order_payments
GROUP BY
    order_id, payment_sequential, payment_type,
    payment_installments, payment_value
HAVING COUNT(*) > 1;

SELECT
    review_id, order_id, review_score, review_comment_title,
    review_comment_message, review_creation_date,
    review_answer_timestamp, COUNT(*) AS row_count
FROM order_reviews
GROUP BY
    review_id, order_id, review_score, review_comment_title,
    review_comment_message, review_creation_date,
    review_answer_timestamp
HAVING COUNT(*) > 1;

SELECT
    product_category_name, product_category_name_english,
    COUNT(*) AS row_count
FROM product_category_name_translation
GROUP BY product_category_name, product_category_name_english
HAVING COUNT(*) > 1;

-- 2.3 Geolocation Duplicate Coordinates Check
WITH dup_geo AS (
    SELECT
        geolocation_zip_code_prefix, geolocation_lat, geolocation_lng,
        geolocation_city, geolocation_state, COUNT(*) AS row_count
    FROM geolocation
    GROUP BY
        geolocation_zip_code_prefix, geolocation_lat, geolocation_lng,
        geolocation_city, geolocation_state
    HAVING COUNT(*) > 1
)
SELECT SUM(row_count - 1) AS total_duplicate_geo_rows
FROM dup_geo;

-- 2.4 Count of Zip Prefixes with Single vs. Multiple Lat/Lng Points
SELECT
    COUNT(*) AS total_zip_prefixes,
    COUNT(CASE WHEN num_unique_values = 1 THEN 1 END) AS single_location,
    COUNT(CASE WHEN num_unique_values > 1 THEN 1 END) AS multiple_locations
FROM (
    SELECT geolocation_zip_code_prefix, COUNT(*) AS num_unique_values
    FROM (
        SELECT geolocation_zip_code_prefix, geolocation_lat, geolocation_lng
        FROM geolocation
        GROUP BY geolocation_zip_code_prefix, geolocation_lat, geolocation_lng
    ) AS geo_det
    GROUP BY geolocation_zip_code_prefix
) AS zip_summary;


/* ============================================================================
   SECTION 3: REFERENTIAL INTEGRITY (ORPHAN RECORD) VALIDATION
   ============================================================================ */

-- Orders without matching Customer
SELECT o.*
FROM orders AS o
LEFT JOIN customers AS c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Order Items without matching Order / Product / Seller
SELECT i.*
FROM order_items AS i
LEFT JOIN orders AS o ON i.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT i.*
FROM order_items AS i
LEFT JOIN products AS p ON i.product_id = p.product_id
WHERE p.product_id IS NULL;

SELECT i.*
FROM order_items AS i
LEFT JOIN sellers AS s ON i.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- Payments & Reviews without matching Order
SELECT op.*
FROM order_payments AS op
LEFT JOIN orders AS o ON op.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT r.*
FROM order_reviews AS r
LEFT JOIN orders AS o ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Data Quality Catch: Categories present in products but missing English translation
-- (Flags 'pc_gamer' and 'portateis_cozinha_e_preparadores_de_alimentos')
SELECT
    p.product_category_name,
    COUNT(*) AS affected_products
FROM products AS p
LEFT JOIN product_category_name_translation AS t
    ON p.product_category_name = t.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL
GROUP BY p.product_category_name;


/* ============================================================================
   SECTION 4: DOMAIN & LOGICAL ANOMALY CHECKS
   ============================================================================ */

-- 4.1 Orders approved before purchase timestamp
SELECT COUNT(*) AS approved_before_purchase
FROM orders
WHERE order_approved_at < order_purchase_timestamp;

-- 4.2 Orders handed to carrier before approval
SELECT
    order_status,
    COUNT(*) AS count_carrier_before_approved
FROM orders
WHERE order_delivered_carrier_date < order_approved_at
GROUP BY order_status;

-- 4.3 Delivered orders missing approval or carrier dates
SELECT COUNT(*) AS delivered_missing_approved
FROM orders
WHERE order_status = 'delivered'
  AND order_approved_at IS NULL;

SELECT COUNT(*) AS delivered_missing_carrier
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_carrier_date IS NULL;

-- 4.4 Payment & Review Value Range Checks
SELECT
    MIN(payment_value)        AS min_payment_value,
    MAX(payment_value)        AS max_payment_value,
    MIN(payment_installments) AS min_installments,
    MAX(payment_installments) AS max_installments
FROM order_payments;

SELECT
    MIN(review_score) AS min_review_score,
    MAX(review_score) AS max_review_score
FROM order_reviews;

-- 4.5 Geolocation Boundary Check (outside Brazil's approximate bounding box)
SELECT COUNT(*) AS out_of_bounds_geo_rows
FROM geolocation
WHERE geolocation_lng < -74 OR geolocation_lng > -34
   OR geolocation_lat < -34 OR geolocation_lat > 6;