SELECT * FROM CUSTOMERS LIMIT 50; 
SELECT * FROM GEOLOCATION LIMIT 50; 
SELECT * FROM OLIST_ORDERS LIMIT 50;
SELECT * FROM OLIST_PRODUCTS LIMIT 50;
SELECT * FROM OLIST_SELLERS LIMIT 50; 
SELECT * FROM ORDER_ITEMS LIMIT 50; 
SELECT * FROM PAYMENTS LIMIT 50; 
SELECT * FROM REVIEWS LIMIT 50; 


-- ============================================================
-- SECTION 1 : REVENUE & SALES
-- ============================================================
 
-- ------------------------------------------------------------
-- Q1. What are the top 10 product categories by total revenue?
-- ------------------------------------------------------------
SELECT OP.PRODUCT_CATEGORY, ROUND(SUM(O.PRICE+O.FREIGHT_VALUE)::NUMERIC, 2) AS TOTAL_REVENUE
FROM OLIST_PRODUCTS AS OP 
JOIN ORDER_ITEMS AS O ON OP.PRODUCT_ID = O.PRODUCT_ID 
GROUP BY 1 
ORDER BY 2 DESC 
LIMIT 10;


-- ------------------------------------------------------------
-- Q2. What is the month-over-month revenue growth? (2017-2018)
--     Note: 2016 excluded — only 329 orders (sparse data)
--     Note: Oct 2018 excluded — incomplete month
-- ------------------------------------------------------------
WITH MONTHLY_REVENUE AS (
    SELECT DATE_TRUNC('month', O.ORDER_PURCHASE_TIMESTAMP) AS MONTH,
           ROUND(SUM(I.PRICE + I.FREIGHT_VALUE)::NUMERIC, 2) AS TOTAL_REVENUE
    FROM OLIST_ORDERS O
    JOIN ORDER_ITEMS I ON O.ORDER_ID = I.ORDER_ID
    WHERE EXTRACT(YEAR FROM O.ORDER_PURCHASE_TIMESTAMP) IN (2017, 2018)
      AND NOT (EXTRACT(YEAR FROM O.ORDER_PURCHASE_TIMESTAMP) = 2018
               AND EXTRACT(MONTH FROM O.ORDER_PURCHASE_TIMESTAMP) = 10)
    GROUP BY 1)

SELECT MONTH, TOTAL_REVENUE,
       LAG(TOTAL_REVENUE) OVER (ORDER BY MONTH) AS PREV_MONTH_REVENUE,
       ROUND((TOTAL_REVENUE - LAG(TOTAL_REVENUE) OVER (ORDER BY MONTH)) /
             NULLIF(LAG(TOTAL_REVENUE) OVER (ORDER BY MONTH), 0) * 100, 2) AS MOM_GROWTH_PCT
FROM MONTHLY_REVENUE
ORDER BY MONTH;


 
-- ------------------------------------------------------------
-- Q3. Which sellers generate the top 20% of total revenue?
--     (Pareto / 80-20 Rule)
-- ------------------------------------------------------------
WITH CTE AS(SELECT OS.SELLER_ID, ROUND(SUM(O.PRICE+O.FREIGHT_VALUE)::NUMERIC, 2) AS TOTAL_REVENUE
FROM OLIST_SELLERS AS OS
JOIN ORDER_ITEMS AS O ON OS.SELLER_ID = O.SELLER_ID 
GROUP BY 1)

SELECT SELLER_ID, TOTAL_REVENUE 
FROM CTE 
WHERE TOTAL_REVENUE >= (SELECT ((SUM(PRICE+FREIGHT_VALUE))/100)*20 AS TWENTY_PERCENT FROM ORDER_ITEMS);


 
 
-- ------------------------------------------------------------
-- Q4. What is the average order value by product category?
-- ------------------------------------------------------------
SELECT OP.PRODUCT_CATEGORY, ROUND(AVG(O.PRICE+O.FREIGHT_VALUE)::NUMERIC, 2) AS AVG_VALUE
FROM OLIST_PRODUCTS AS OP 
JOIN ORDER_ITEMS AS O ON OP.PRODUCT_ID = O.PRODUCT_ID 
GROUP BY 1
ORDER BY 2 DESC;


 
 
-- ============================================================
-- SECTION 2 : CUSTOMER BEHAVIOUR
-- ============================================================
 
-- ------------------------------------------------------------
-- Q5. What percentage of customers made more than one purchase?
-- ------------------------------------------------------------
WITH CTE AS (
    SELECT C.CUSTOMER_UNIQUE_ID, COUNT(O.ORDER_ID) AS TOTAL_ORDERS
    FROM CUSTOMERS C
    JOIN OLIST_ORDERS O ON C.CUSTOMER_ID = O.CUSTOMER_ID
    GROUP BY 1)

SELECT ROUND(100.0 * COUNT(*) FILTER (WHERE TOTAL_ORDERS > 1) / COUNT(*), 2) AS REPEAT_PERCENT
FROM CTE;



-- ------------------------------------------------------------
-- Q6. Rank customers by lifetime value
-- ------------------------------------------------------------
WITH CTE AS(SELECT O.CUSTOMER_ID, ROUND(SUM(I.PRICE+I.FREIGHT_VALUE)::NUMERIC, 2) AS TOTAL_REVENUE
FROM OLIST_ORDERS AS O
JOIN ORDER_ITEMS AS I ON O.ORDER_ID = I.ORDER_ID 
GROUP BY 1)

SELECT CUSTOMER_ID, TOTAL_REVENUE, DENSE_RANK() OVER (ORDER BY TOTAL_REVENUE DESC) AS RNK
FROM CTE 
ORDER BY RNK;


 
-- ------------------------------------------------------------
-- Q7. Which Brazilian states have the highest average
--     spend per customer?
-- ------------------------------------------------------------
WITH CTE AS(SELECT STATE, CUSTOMER_ID, AVG_SPENT, 
	DENSE_RANK() OVER (PARTITION BY STATE ORDER BY AVG_SPENT DESC) AS RNK
FROM (SELECT C.CUSTOMER_STATE AS STATE, C.CUSTOMER_ID, ROUND(AVG(I.PRICE+I.FREIGHT_VALUE)::NUMERIC,2) AS AVG_SPENT 
		FROM CUSTOMERS C 
		JOIN OLIST_ORDERS O ON C.CUSTOMER_ID = O.CUSTOMER_ID
		JOIN ORDER_ITEMS I ON I.ORDER_ID = O.ORDER_ID 
		GROUP BY 1, 2) T)

SELECT STATE, CUSTOMER_ID, AVG_SPENT, RNK FROM CTE
WHERE RNK = 1;



-- ------------------------------------------------------------
-- Q8. Customer segmentation by Recency and Monetary value
--     Note: Frequencey excluded — 96.9% of customers have
--     only 1 order, making F dimension statistically weak.
-- ------------------------------------------------------------
--RFM ANALYSIS 
-- RECENCY 
WITH RECENCY AS(SELECT C.CUSTOMER_ID, DATE '2018-10-17' - MAX(ORDER_PURCHASE_TIMESTAMP)::DATE AS RECENCY_DAYS 
		FROM CUSTOMERS C 
		JOIN OLIST_ORDERS O ON C.CUSTOMER_ID = O.CUSTOMER_ID
		GROUP BY 1), 
	MONETORY AS(SELECT C.CUSTOMER_ID, ROUND(SUM(I.PRICE+I.FREIGHT_VALUE)::NUMERIC,2) AS TOTAL_SPENT 
		FROM CUSTOMERS C 
		JOIN OLIST_ORDERS O ON C.CUSTOMER_ID = O.CUSTOMER_ID
		JOIN ORDER_ITEMS I ON I.ORDER_ID = O.ORDER_ID 
		GROUP BY 1)

SELECT R.CUSTOMER_ID, R.RECENCY_DAYS, M.TOTAL_SPENT, 
	NTILE(5) OVER (ORDER BY RECENCY_DAYS DESC) AS RECENCY_SCORE, 
	NTILE(5) OVER (ORDER BY TOTAL_SPENT ASC) AS MONETORY_SCORE
FROM RECENCY AS R 
LEFT JOIN MONETORY AS M ON R.CUSTOMER_ID = M.CUSTOMER_ID;

 
-- ============================================================
-- SECTION 3 : DELIVERY & OPERATIONS
-- ============================================================
 
-- ------------------------------------------------------------
-- Q9. What is the average delivery time (in days) by state?
-- ------------------------------------------------------------
SELECT C.CUSTOMER_STATE, ROUND(AVG(O.DELIVERY_DAYS),2)
FROM CUSTOMERS C 
JOIN OLIST_ORDERS O ON C.CUSTOMER_ID = O.CUSTOMER_ID 
GROUP BY 1
ORDER BY 2 DESC;




 
-- ------------------------------------------------------------
-- Q10. What percentage of orders were delivered late
--      vs on time?
-- ------------------------------------------------------------
SELECT ROUND(COUNT(*) FILTER (WHERE LATE_DELIVERY = 'Yes')
	/COUNT(*)::NUMERIC*100,2) AS LATE_PERCENTAGE, 
	ROUND((COUNT(*) FILTER (WHERE LATE_DELIVERY = 'No')
	/COUNT(*)::NUMERIC)*100,2) AS ON_TIME_PERCENTAGE 
FROM OLIST_ORDERS 




-- ------------------------------------------------------------
-- Q11. ASSING LOW IF REVIEW RATING IS LEES THAN 2, MEDIUM IF RATING IS 3
-- AND HIGH IF RATING IS GREATER THAN 5 
-- ------------------------------------------------------------
ALTER TABLE REVIEWS 
ADD COLUMN RATING_CATEGORY VARCHAR (10);


UPDATE REVIEWS 
SET RATING_CATEGORY = CASE WHEN REVIEW_SCORE <= 2 THEN 'Low'
		WHEN REVIEW_SCORE = 3 THEN 'Medium'
		ELSE 'High' END 
WHERE REVIEW_SCORE IS NOT NULL;


-- ------------------------------------------------------------
-- Q12. Is there a correlation between late delivery
--      and low review scores?
-- ------------------------------------------------------------
SELECT R.RATING_CATEGORY, O.LATE_DELIVERY, COUNT(R.REVIEW_ID) AS TOTAL_REVIEWS, 
		ROUND(COUNT(*)*100/SUM(COUNT(*)) OVER (PARTITION BY LATE_DELIVERY), 2) AS PERCENTAGE
FROM REVIEWS AS R 
JOIN OLIST_ORDERS AS O ON O.ORDER_ID = R.ORDER_ID
GROUP BY 1, 2;


 
-- ============================================================
-- SECTION 4 : SELLER & PRODUCT PERFORMANCE
-- ============================================================
 
-- ------------------------------------------------------------
-- Q13. Which sellers have the worst average review score
--      among high-volume sellers?
-- ------------------------------------------------------------








-- ------------------------------------------------------------
-- Q14. Which product categories have the most
--      low review scores? (1 and 2 star reviews)
-- ------------------------------------------------------------
SELECT OP.PRODUCT_CATEGORY, COUNT(R.RATING_CATEGORY) AS TOTAL_LOW_REVIEWS
FROM REVIEWS AS R 
JOIN ORDER_ITEMS AS O ON O.ORDER_ID = R.ORDER_ID 
JOIN OLIST_PRODUCTS AS OP ON OP.PRODUCT_ID = O.PRODUCT_ID
WHERE RATING_CATEGORY = 'Low'
Group BY 1
ORDER BY 2 DESC;


 
 
-- ============================================================
-- SECTION 5 : PAYMENTS
-- ============================================================
 
-- ------------------------------------------------------------
-- Q15. What payment methods are most used and does it
--      vary by order size?
-- ------------------------------------------------------------
SELECT PAYMENT_TYPE, SUM(PAYMENT_INSTALLMENTS) AS TOTAL_PAYMENT_COUNT, 
		ROUND(SUM(PAYMENT_VALUE)::NUMERIC,2) AS TOTAL_PAYMENT
FROM PAYMENTS
GROUP BY 1;

 
 
-- ------------------------------------------------------------
-- Q16. What is the average number of installments
--      by product category?
-- ------------------------------------------------------------
SELECT OP.PRODUCT_CATEGORY, ROUND(AVG(PAYMENT_INSTALLMENTS),2) AS AVG_INSTALLMENTS
FROM PAYMENTS AS P 
JOIN ORDER_ITEMS AS O ON O.ORDER_ID = P.ORDER_ID 
JOIN OLIST_PRODUCTS AS OP ON OP.PRODUCT_ID = O.PRODUCT_ID
GROUP BY 1;




 
-- ============================================================
-- SECTION 6 : ADDITIONAL INSIGHTS
-- ============================================================
 
-- ------------------------------------------------------------
-- Q17. Which product categories have the highest
--      freight cost as a percentage of product price?
--      Note: Avg freight = 32.1% of price across all orders.
--            4,124 orders exist where freight > product price.
-- ------------------------------------------------------------
SELECT OP.PRODUCT_CATEGORY, ROUND(SUM(O.FREIGHT_VALUE::NUMERIC)/SUM(O.PRICE::NUMERIC) *100, 2) AS FREIGHT_PERCENTAGE
FROM ORDER_ITEMS AS O 
JOIN OLIST_PRODUCTS AS OP ON OP.PRODUCT_ID = O.PRODUCT_ID
GROUP BY 1
ORDER BY 2 DESC;



 
-- ------------------------------------------------------------
-- Q18. Year-over-year order and revenue growth
--      (2017 vs 2018)
--      Note: 2017 = 45,101 orders | 2018 = 54,011 orders
-- ------------------------------------------------------------
WITH CTE AS(SELECT EXTRACT(YEAR FROM SHIPPING_LIMIT_DATE) AS YEAR, ROUND(SUM(PRICE+FREIGHT_VALUE)::NUMERIC,2) AS ANNUAL_REVENUE
FROM ORDER_ITEMS 
GROUP BY 1)

SELECT YEAR, ANNUAL_REVENUE, ANNUAL_REVENUE-LAG(ANNUAL_REVENUE) OVER (ORDER BY YEAR ASC) AS ANNUAL_GROWTH,
	ROUND((ANNUAL_REVENUE-LAG(ANNUAL_REVENUE) OVER (ORDER BY YEAR ASC))/
	LAG(ANNUAL_REVENUE) OVER (ORDER BY YEAR ASC)*100, 2) AS GROWTH_RATE
FROM CTE; 

-- ============================================================
-- END OF FILE
-- ============================================================