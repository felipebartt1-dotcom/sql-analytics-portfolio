-- ============================================================================
-- 01_exploracao_inicial.sql
-- Projeto: Olist E-Commerce (PostgreSQL 18 / olist_portfolio)
-- Objetivo: Validação de sanidade após ingestão e perfilamento inicial
-- ============================================================================

-- 1. Contagem de linhas por tabela (conferência pós-carga)
SELECT 'product_category_name_translation' AS tabela, COUNT(*) AS linhas FROM product_category_name_translation
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
ORDER BY linhas DESC;

-- 2. Período coberto pelos pedidos
SELECT
    MIN(order_purchase_timestamp) AS primeira_compra,
    MAX(order_purchase_timestamp) AS ultima_compra,
    COUNT(*) AS total_pedidos
FROM orders;

-- 3. Distribuição de status dos pedidos (foco em entregues vs. não entregues)
SELECT
    order_status,
    COUNT(*) AS qtd_pedidos,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_total
FROM orders
GROUP BY order_status
ORDER BY qtd_pedidos DESC;

-- 4. Pegadinha clássica da Olist: pedidos vs. clientes únicos
SELECT
    COUNT(*) AS total_linhas_customers,
    COUNT(DISTINCT customer_id) AS distinct_customer_id,
    COUNT(DISTINCT customer_unique_id) AS distinct_customer_unique_id
FROM customers;

-- 5. Nulos críticos em datas de entrega para pedidos marcados como 'delivered'
SELECT
    COUNT(*) AS entregues_sem_data_cliente
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;

-- 6. Amostra de categorias sem tradução na tabela auxiliar
SELECT
    COUNT(DISTINCT p.product_category_name) AS categorias_sem_traducao
FROM products p
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL;
