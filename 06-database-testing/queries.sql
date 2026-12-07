-- Urban Grocers · UG-1 · Database testing (Sprint 6)
-- Final query for each test case, run on a SQLite dump of the server
-- (GET /api/db/resources/dump/sqlite) downloaded right after the request.
--
-- grocery_bundle_model     -> the bundle: productsList (JSON text) and productsCount
-- grocery_bundle_products  -> one row per product in the bundle (productId, quantity)
--
-- LEFT JOIN keeps the bundle in the result even when it has no rows in
-- grocery_bundle_products. For the 30-product limit, COUNT(DISTINCT productId)
-- counts distinct products and SUM(quantity) counts units.

-- UG-1-TC-01 · Add one existing product to an empty bundle
SELECT gb.id, gb.productsList, gb.productsCount, gbp.productId, gbp.quantity
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1926;

-- UG-1-TC-02 · Bundle with 29 products
SELECT gb.id, gb.productsList, gb.productsCount, COUNT(DISTINCT gbp.productId) AS productos_distintos, SUM(gbp.quantity) AS unidades
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1926
GROUP BY gb.id;

-- UG-1-TC-03 · Bundle with 30 products (upper limit)
SELECT gb.id, gb.productsList, gb.productsCount, COUNT(DISTINCT gbp.productId) AS productos_distintos, SUM(gbp.quantity) AS unidades
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1926
GROUP BY gb.id;

-- UG-1-TC-04 · Product 31 is rejected: still 30 distinct products and 30 units
SELECT gb.id, gb.productsList, gb.productsCount, COUNT(DISTINCT gbp.productId) AS productos_distintos, SUM(gbp.quantity) AS unidades
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1926
GROUP BY gb.id;

-- UG-1-TC-05 · Empty productId (UG-1-BUG-01)
SELECT gb.id, gb.productsList, gb.productsCount, gbp.productId, gbp.quantity
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1941;

-- UG-1-TC-06 · Empty quantity (UG-1-BUG-02)
SELECT gb.id, gb.productsList, gb.productsCount, gbp.productId, gbp.quantity
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1943;

-- UG-1-TC-07 · productId with special characters (UG-1-BUG-04)
SELECT gb.id, gb.productsList, gb.productsCount, gbp.productId, gbp.quantity
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1944;

-- UG-1-TC-08 · productId with letters (UG-1-BUG-05)
SELECT gb.id, gb.productsList, gb.productsCount, gbp.productId, gbp.quantity
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1945;

-- UG-1-TC-09 · productsList sent as an object (UG-1-BUG-06)
SELECT gb.id, gb.productsList, gb.productsCount, gbp.productId, gbp.quantity
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1946;

-- UG-1-TC-10 · Valid request after a productId string (UG-1-BUG-07)
SELECT gb.id, gb.productsList, gb.productsCount, gbp.productId, gbp.quantity
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1948;

-- UG-1-TC-11 · productId that does not exist (UG-1-BUG-08)
-- Precondition: the product does not exist (expected 0)
SELECT COUNT(*)
FROM product_model
WHERE id = 999999;

SELECT gb.id, gb.productsList, gb.productsCount, gbp.productId, gbp.quantity
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1950;

-- UG-1-TC-12 · Bundle that does not exist: replace {id} with an id that is
-- not in grocery_bundle_model (expected: no rows before or after the request)
SELECT gb.id, gb.productsList, gb.productsCount, gbp.productId, gbp.quantity
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = {id};

-- UG-1-TC-13 · Repeated product adds up its quantity (runs after TC-04, same bundle)
SELECT gb.id, gb.productsList, gb.productsCount, COUNT(DISTINCT gbp.productId) AS productos_distintos, SUM(gbp.quantity) AS unidades
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1926
GROUP BY gb.id;
