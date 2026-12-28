-- ============================================================================
-- 02_receita_frete_sla.sql
-- Projeto: Olist E-Commerce (PostgreSQL 18 / olist_portfolio)
-- Objetivo: Análise de receita, peso do frete e SLA de entrega vs. avaliação
-- Escopo: Apenas pedidos 'delivered' com data de entrega preenchida
-- ============================================================================

-- 1. Visão geral: Receita de produtos, frete total, ticket médio e % do frete
WITH pedidos_entregues AS (
    SELECT
        o.order_id,
        o.order_purchase_timestamp,
        oi.price,
        oi.freight_value
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
    COUNT(DISTINCT order_id) AS total_pedidos,
    ROUND(SUM(price), 2) AS receita_produtos,
    ROUND(SUM(freight_value), 2) AS total_frete,
    ROUND(SUM(price + freight_value), 2) AS receita_bruta_total,
    ROUND(SUM(price + freight_value) / COUNT(DISTINCT order_id), 2) AS ticket_medio,
    ROUND(100.0 * SUM(freight_value) / SUM(price + freight_value), 2) AS pct_frete_no_total
FROM pedidos_entregues;

-- 2. Receita e peso do frete por estado do cliente (Top 10)
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS qtd_pedidos,
    ROUND(SUM(oi.price), 2) AS receita_produtos,
    ROUND(AVG(oi.freight_value), 2) AS frete_medio_item,
    ROUND(100.0 * SUM(oi.freight_value) / SUM(oi.price + oi.freight_value), 2) AS pct_frete
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY receita_produtos DESC
LIMIT 10;

-- 3. SLA de entrega (no prazo vs. atrasado) e impacto no review_score
WITH sla_pedidos AS (
    SELECT
        o.order_id,
        CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
                THEN 'Atrasado'
            ELSE 'No prazo'
        END AS status_entrega,
        EXTRACT(DAY FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) AS dias_para_entrega,
        r.review_score
    FROM orders o
    LEFT JOIN order_reviews r
        ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
    status_entrega,
    COUNT(DISTINCT order_id) AS qtd_pedidos,
    ROUND(100.0 * COUNT(DISTINCT order_id) / SUM(COUNT(DISTINCT order_id)) OVER (), 2) AS pct_pedidos,
    ROUND(AVG(dias_para_entrega), 1) AS media_dias_entrega,
    ROUND(AVG(review_score), 2) AS nota_media_review
FROM sla_pedidos
GROUP BY status_entrega
ORDER BY qtd_pedidos DESC;
