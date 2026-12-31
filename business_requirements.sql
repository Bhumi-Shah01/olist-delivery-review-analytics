/* ============================================================================
   OLIST E-COMMERCE BUSINESS ANALYSIS (BR-01 to BR-05)
   Database: project1
   Note: All queries filter to delivered orders (order_status = 'delivered')
         unless stated otherwise.
   ============================================================================ */

USE project1;
GO

/* ----------------------------------------------------------------------------
   BR-01A: Monthly Revenue & Order Volume Trend
   ---------------------------------------------------------------------------- */
SELECT
    FORMAT(o.order_purchase_timestamp, 'yyyy-MM') AS order_month,
    ROUND(SUM(i.price + i.freight_value), 2)      AS total_revenue,
    COUNT(DISTINCT o.order_id)                    AS num_orders
FROM order_items_clean AS i
INNER JOIN orders_clean AS o
    ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY FORMAT(o.order_purchase_timestamp, 'yyyy-MM')
ORDER BY order_month;


/* ----------------------------------------------------------------------------
   BR-01B: Revenue Contribution by Product Category
   ---------------------------------------------------------------------------- */
WITH tot_revenue AS (
    SELECT
        i.product_id,
        ROUND(SUM(i.price + i.freight_value), 2) AS revenue,
        COUNT(DISTINCT o.order_id)               AS num_orders
    FROM order_items_clean AS i
    INNER JOIN orders_clean AS o
        ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY i.product_id
),
product_rev AS (
    SELECT
        p.product_category_clean_name,
        SUM(t.revenue) AS category_revenue
    FROM tot_revenue AS t
    LEFT JOIN products_clean AS p
        ON t.product_id = p.product_id
    GROUP BY p.product_category_clean_name
)
SELECT
    p.product_category_clean_name,
    c.product_category_name_english,
    p.category_revenue
FROM product_rev AS p
LEFT JOIN category_translation_clean AS c
    ON p.product_category_clean_name = c.product_category_name
ORDER BY p.category_revenue DESC;


/* ----------------------------------------------------------------------------
   BR-02A: Repeat vs. One-Time Customer Split
   ---------------------------------------------------------------------------- */
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS num_orders,
        CASE
            WHEN COUNT(DISTINCT o.order_id) = 1 THEN 'One-Time-Buyer'
            ELSE 'Repeat-Customer'
        END AS customer_category
    FROM customers_clean AS c
    INNER JOIN orders_clean AS o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    customer_category,
    COUNT(*) AS num_customers,
    ROUND(
        CAST(COUNT(*) AS FLOAT) / CAST(SUM(COUNT(*)) OVER () AS FLOAT) * 100,
        2
    ) AS pct_contribution
FROM customer_orders
GROUP BY customer_category;


/* ----------------------------------------------------------------------------
   BR-02B: Top 10 High-Value Customers & Spend Tiering
   ---------------------------------------------------------------------------- */
WITH cust_det AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id)               AS num_orders,
        ROUND(SUM(i.price + i.freight_value), 2) AS total_revenue
    FROM customers_clean AS c
    INNER JOIN orders_clean AS o
        ON c.customer_id = o.customer_id
    INNER JOIN order_items_clean AS i
        ON o.order_id = i.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT TOP 10
    customer_unique_id,
    num_orders,
    total_revenue,
    CASE
        WHEN total_revenue >= 1000 THEN 'High Value'
        WHEN total_revenue >= 300  THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_tier
FROM cust_det
ORDER BY total_revenue DESC;


/* ----------------------------------------------------------------------------
   BR-03: Product Categories — Sales Performance vs. Review Scores
   Key Finding: office_furniture is a Top-15 revenue category (335K+) with
                one of the worst ratings (3.64 stars across 1,254 orders).
   ---------------------------------------------------------------------------- */
WITH rev_agg AS (
    -- Guarantee 1 row per order_id to prevent double-counting revenue
    SELECT
        order_id,
        AVG(CAST(review_score AS FLOAT)) AS avg_order_review
    FROM reviews_clean
    GROUP BY order_id
),
tot_rev AS (
    SELECT
        o.order_id,
        p.product_category_clean_name,
        c.product_category_name_english,
        SUM(i.price + i.freight_value) AS order_category_revenue,
        COUNT(DISTINCT o.order_id)     AS num_orders
    FROM orders_clean AS o
    LEFT JOIN order_items_clean AS i
        ON o.order_id = i.order_id
    LEFT JOIN products_clean AS p
        ON i.product_id = p.product_id
    LEFT JOIN category_translation_clean AS c
        ON p.product_category_name = c.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY
        o.order_id,
        p.product_category_clean_name,
        c.product_category_name_english
)
SELECT
    t.product_category_clean_name,
    t.product_category_name_english,
    ROUND(SUM(t.order_category_revenue), 2) AS total_revenue,
    SUM(t.num_orders)                       AS total_orders,
    ROUND(AVG(r.avg_order_review), 2)       AS avg_review_score
FROM tot_rev AS t
LEFT JOIN rev_agg AS r
    ON t.order_id = r.order_id
GROUP BY
    t.product_category_clean_name,
    t.product_category_name_english
ORDER BY
    avg_review_score ASC,
    total_revenue DESC;


/* ----------------------------------------------------------------------------
   BR-04: Delivery Delays vs. Customer Review Scores (Late Orders)
   Key Finding: Smooth drop from 1-star (12.36 days late) to 5-star (6.99 days
                late); unreviewed (NULL) orders averaged 14.86 days late.
   ---------------------------------------------------------------------------- */
WITH delay_day AS (
    SELECT
        o.order_id,
        r.review_score,
        DATEDIFF(DAY, o.order_estimated_delivery_date, o.order_delivered_customer_date) AS delayed_days,
        CASE
            WHEN DATEDIFF(DAY, o.order_estimated_delivery_date, o.order_delivered_customer_date) < 0 THEN 'Early'
            WHEN DATEDIFF(DAY, o.order_estimated_delivery_date, o.order_delivered_customer_date) = 0 THEN 'On Time'
            ELSE 'Late'
        END AS delivery_status
    FROM orders_clean AS o
    LEFT JOIN reviews_clean AS r
        ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)
SELECT
    review_score,
    delivery_status,
    ROUND(AVG(CAST(delayed_days AS FLOAT)), 2) AS avg_delay_days,
    COUNT(DISTINCT order_id)                   AS num_orders
FROM delay_day
WHERE delivery_status = 'Late'
GROUP BY
    review_score,
    delivery_status
ORDER BY review_score;


/* ----------------------------------------------------------------------------
   BR-05A: Revenue & Orders by Payment Method
   Key Finding: credit_card drives ~78.5% of total revenue.
   ---------------------------------------------------------------------------- */
SELECT
    p.payment_type,
    COUNT(DISTINCT o.order_id)       AS num_orders,
    ROUND(SUM(p.payment_value), 2)   AS total_revenue
FROM orders_clean AS o
INNER JOIN order_payments_clean AS p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_revenue DESC;


/* ----------------------------------------------------------------------------
   BR-05B: Average Order Value (AOV) by Installment Count
   Key Finding: AOV rises steadily from 1 installment (119.54) to 10 (411.58).
   ---------------------------------------------------------------------------- */
SELECT
    p.payment_installments,
    COUNT(DISTINCT o.order_id) AS num_orders,
    ROUND(
        SUM(p.payment_value) / COUNT(DISTINCT o.order_id),
        2
    ) AS avg_order_value
FROM orders_clean AS o
INNER JOIN order_payments_clean AS p
    ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_installments
ORDER BY p.payment_installments;