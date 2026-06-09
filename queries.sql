-- =========================================
-- 📊 QUERY 1: Receita, Leads, Conversão e Ticket Médio
-- =========================================
-- Objetivo: analisar o desempenho mensal do funil de vendas

WITH leads AS (
    SELECT
        DATE_TRUNC('month', visit_page_date)::DATE AS mes,
        COUNT(*) AS total_leads
    FROM sales.funnel
    GROUP BY mes
),

payments AS (
    SELECT
        DATE_TRUNC('month', fun.paid_date)::DATE AS mes,
        COUNT(fun.paid_date) AS total_vendas,
        SUM(pro.price * (1 + fun.discount)) AS receita
    FROM sales.funnel AS fun
    LEFT JOIN sales.products AS pro
        ON fun.product_id = pro.product_id
    WHERE fun.paid_date IS NOT NULL
    GROUP BY mes
)

SELECT
    leads.mes,
    leads.total_leads,
    payments.total_vendas,
    (payments.receita / 1000) AS receita_k,
    (payments.total_vendas::FLOAT / leads.total_leads::FLOAT) AS conversao,
    (payments.receita / payments.total_vendas / 1000) AS ticket_medio_k
FROM leads
LEFT JOIN payments
    ON leads.mes = payments.mes
ORDER BY leads.mes;


-- =========================================
-- 🌎 QUERY 2: Estados com Mais Vendas
-- =========================================
-- Objetivo: identificar regiões com maior volume de vendas

SELECT
    'Brazil' AS pais,
    cus.state AS estado,
    COUNT(fun.paid_date) AS total_vendas
FROM sales.funnel AS fun
LEFT JOIN sales.customers AS cus
    ON fun.customer_id = cus.customer_id
WHERE fun.paid_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY pais, estado
ORDER BY total_vendas DESC
LIMIT 5;


-- =========================================
-- 🏷️ QUERY 3: Marcas Mais Vendidas
-- =========================================
-- Objetivo: analisar desempenho por marca

SELECT
    pro.brand AS marca,
    COUNT(fun.paid_date) AS total_vendas
FROM sales.funnel AS fun
LEFT JOIN sales.products AS pro
    ON fun.product_id = pro.product_id
WHERE fun.paid_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY marca
ORDER BY total_vendas DESC
LIMIT 5;


-- =========================================
-- 🏪 QUERY 4: Lojas com Melhor Desempenho
-- =========================================
-- Objetivo: identificar as lojas que mais venderam

SELECT
    sto.store_name AS loja,
    COUNT(fun.paid_date) AS total_vendas
FROM sales.funnel AS fun
LEFT JOIN sales.stores AS sto
    ON fun.store_id = sto.store_id
WHERE fun.paid_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY loja
ORDER BY total_vendas DESC
LIMIT 5;


-- =========================================
-- 📅 QUERY 5: Visitas por Dia da Semana
-- =========================================
-- Objetivo: entender comportamento de acesso ao site

SELECT
    EXTRACT(DOW FROM visit_page_date) AS dia_semana_num,
    CASE
        WHEN EXTRACT(DOW FROM visit_page_date) = 0 THEN 'domingo'
        WHEN EXTRACT(DOW FROM visit_page_date) = 1 THEN 'segunda'
        WHEN EXTRACT(DOW FROM visit_page_date) = 2 THEN 'terça'
        WHEN EXTRACT(DOW FROM visit_page_date) = 3 THEN 'quarta'
        WHEN EXTRACT(DOW FROM visit_page_date) = 4 THEN 'quinta'
        WHEN EXTRACT(DOW FROM visit_page_date) = 5 THEN 'sexta'
        WHEN EXTRACT(DOW FROM visit_page_date) = 6 THEN 'sábado'
    END AS dia_semana,
    COUNT(*) AS total_visitas
FROM sales.funnel
WHERE visit_page_date BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY dia_semana_num
ORDER BY dia_semana_num;
