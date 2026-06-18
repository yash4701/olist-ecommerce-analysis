-- ===========================================================
-- *** GEOLOCATION ***
-- ===========================================================
-- DELETED ALL DUPLICATED ZIP CODES AND ONLY KEPT UNIQUE ONES. 
DELETE FROM GEOLOCATION 
WHERE CTID  NOT IN(
	SELECT MIN(CTID)
	FROM GEOLOCATION 
	GROUP BY GEOLOCATION_ZIP_CODE_PREFIX);


-- CLEANING CITIES 
CREATE EXTENSION IF NOT EXISTS unaccent;

UPDATE GEOLOCATION 
SET GEOLOCATION_CITY = LOWER(UNACCENT(GEOLOCATION_CITY));



-- ===========================================================
-- *** CUSTOMERS ***
-- ===========================================================
-- CLEANING CITIES USING CLEANED CITIES FROM GEOLOCATION AND ZIP CODES 
UPDATE CUSTOMERS C 
SET CUSTOMER_CITY = G.GEOLOCATION_CITY 
FROM GEOLOCATION G 
WHERE C.CUSTOMER_ZIP_CODE_PREFIX = G.GEOLOCATION_ZIP_CODE_PREFIX;



-- ===========================================================
-- *** OLIST_SELLERS ***
-- ===========================================================
-- CLEANING CITIES USING CLEANED CITIES FROM GEOLOCATION AND ZIP CODES 
UPDATE OLIST_SELLERS S 
SET SELLER_CITY = G.GEOLOCATION_CITY
FROM GEOLOCATION G
WHERE S.SELLER_ZIP_CODE_PREFIX = G.GEOLOCATION_ZIP_CODE_PREFIX;



-- ===========================================================
-- *** OLIST_ORDERS *** 
-- ===========================================================
-- order_approved_at NULL = order was cancelled
-- order_delivered_carrier_date NULL = not shipped yet
-- order_delivered_customer_date NULL = not delivered yet
-- adding delivery days 
ALTER TABLE OLIST_ORDERS 
ADD COLUMN DELIVERY_DAYS INT; 

UPDATE olist_orders
SET delivery_days = EXTRACT(DAY FROM (order_delivered_customer_date - order_purchase_timestamp))
WHERE order_delivered_customer_date IS NOT NULL;

-- adding late deliveries boolean
ALTER TABLE OLIST_ORDERS 
ADD COLUMN LATE_DELIVERY VARCHAR(5); 

UPDATE OLIST_ORDERS
SET LATE_DELIVERY = 
	CASE WHEN ORDER_ESTIMATED_DELIVERY_DATE < ORDER_DELIVERED_CUSTOMER_DATE THEN 'Yes'
	ELSE 'No' END
WHERE ORDER_ESTIMATED_DELIVERY_DATE IS NOT NULL;

--dropping irrelavant column 
ALTER TABLE OLIST_ORDERS 
DROP COLUMN ORDER_DELIVERED_CARRIER_DATE;




-- ===========================================================
-- *** OLIST_PRODUCTS ***
-- ===========================================================
SELECT * FROM OLIST_PRODUCTS;

-- DROPPPING ALL UNNECCESSARY COLUMNS FOR ANALYSIS 
ALTER TABLE olist_products
DROP COLUMN product_name_lenght,
DROP COLUMN product_description_lenght,
DROP COLUMN product_photos_qty,
DROP COLUMN product_length_cm,
DROP COLUMN product_height_cm,
DROP COLUMN product_width_cm;

-- FILLING OUT NULL VALUES 
-- Category name (610 nulls)
UPDATE olist_products
SET product_category_name = 'unknown'
WHERE product_category_name IS NULL;

UPDATE olist_products
SET product_weight_g = 0
WHERE product_weight_g IS NULL;

-- changing product category names to english using product category table 
ALTER TABLE OLIST_PRODUCTS 
ADD COLUMN PRODUCT_CATEGORY VARCHAR(100);

UPDATE OLIST_PRODUCTS OP 
SET PRODUCT_CATEGORY = PG.PRODUCT_CATEGORY_NAME_ENGLISH
FROM PRODUCT_CATEGORY PG 
WHERE PG.PRODUCT_CATEGORY_NAME = OP.PRODUCT_CATEGORY_NAME; 

-- FOUND TWO CATEGORIES WHICH WERE NOT LISTED IN PRODUCT CATEGORY LIST.
SELECT DISTINCT PRODUCT_CATEGORY_NAME, PRODUCT_CATEGORY FROM OLIST_PRODUCTS 
WHERE PRODUCT_CATEGORY IS NULL;
-- KEEPING THEM AS IT IS IN ENGLISH TABLE AND FILLING NULL VALUES WITH UNKNOWN 
UPDATE OLIST_PRODUCTS 
SET PRODUCT_CATEGORY = 'portateis_cozinha_e_preparadores_de_alimentos'
WHERE PRODUCT_CATEGORY_NAME = 'portateis_cozinha_e_preparadores_de_alimentos';

UPDATE OLIST_PRODUCTS 
SET PRODUCT_CATEGORY = 'pc_gamer'
WHERE PRODUCT_CATEGORY_NAME = 'pc_gamer';

UPDATE OLIST_PRODUCTS 
SET PRODUCT_CATEGORY = 'Unknown'
WHERE PRODUCT_CATEGORY IS NULL;

--DROPPING EXTRA COLUMN 
ALTER TABLE OLIST_PRODUCTS
DROP COLUMN PRODUCT_CATEGORY_NAME;




-- ===========================================================
-- *** REVIEWS ***
-- ===========================================================
SELECT * FROM REVIEWS LIMIT 50;

-- DROPPING ALL UNNECCESSARY COLUMNS FOR DATA ANALYSIS 
ALTER TABLE reviews
DROP COLUMN review_comment_message,
DROP COLUMN review_answer_timestamp;

-- UPDATING NULL COMMENT TITLES 
UPDATE reviews
SET review_comment_title = 'No comment'
WHERE review_comment_title IS NULL;


SELECT * FROM CUSTOMERS LIMIT 50; 
SELECT * FROM OLIST_ORDERS LIMIT 50;
SELECT * FROM OLIST_PRODUCTS LIMIT 50;
SELECT * FROM OLIST_SELLERS LIMIT 50; 
SELECT * FROM ORDER_ITEMS LIMIT 50; 
SELECT * FROM PRODUCT_CATEGORY LIMIT 50; 

