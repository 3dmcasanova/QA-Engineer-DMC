**English** | [Español](README.es.md)

# Urban Grocers · Database testing

Sprint 6. I went back to user story UG-1 of Urban Grocers, adding products to a product bundle, and checked every request in two places: the HTTP response in Postman and what was actually saved in the database. After each request I downloaded a SQLite dump of the server (`GET /api/db/resources/dump/sqlite`) and queried it with SQL.

All the work lives in one spreadsheet, in Spanish: [open the full spreadsheet](https://docs.google.com/spreadsheets/d/1Y1R15sklB_SQ0EOm_rhuBvbdPRjCx5ZqnBHN-_XHxwA/edit).

## Results

| | API | Database |
|---|---|---|
| Test cases | 13 | 13 |
| Passed | 6 | 7 |
| Failed | 7 | 6 |

Bugs reported: **7** (4 critical, 2 high, 1 low).

[Test cases](https://docs.google.com/spreadsheets/d/1Y1R15sklB_SQ0EOm_rhuBvbdPRjCx5ZqnBHN-_XHxwA/edit#gid=205736648) · [SQL queries](https://docs.google.com/spreadsheets/d/1Y1R15sklB_SQ0EOm_rhuBvbdPRjCx5ZqnBHN-_XHxwA/edit#gid=1242555978) · [Bug reports](https://docs.google.com/spreadsheets/d/1Y1R15sklB_SQ0EOm_rhuBvbdPRjCx5ZqnBHN-_XHxwA/edit#gid=2068035003)

## What I checked in the database

A bundle is stored in two places, and I queried both:

| Table | What it holds |
|---|---|
| `grocery_bundle_model` | The bundle, with `productsList` (a JSON text column) and `productsCount` |
| `grocery_bundle_products` | One row per product in the bundle, with `productId` and `quantity` |
| `product_model` | The product catalog, to confirm whether a `productId` exists |

Each query returns `id`, `productsList` and `productsCount` from the bundle and joins `grocery_bundle_products` with a `LEFT JOIN`, so the bundle still shows up when it has no product rows. For the 30-product limit I count distinct products with `COUNT(DISTINCT productId)` and units with a separate `SUM(quantity)`:

```sql
SELECT gb.id, gb.productsList, gb.productsCount,
       COUNT(DISTINCT gbp.productId) AS productos_distintos,
       SUM(gbp.quantity) AS unidades
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1926
GROUP BY gb.id
```

The query for every test case is in [queries.sql](queries.sql).

## Test cases

| ID | Scenario | API | Database | Bug |
|---|---|---|---|---|
| UG-1-TC-01 | Add one existing product to an empty bundle | ✅ | ✅ | |
| UG-1-TC-02 | Bundle with 29 products | ✅ | ✅ | |
| UG-1-TC-03 | Bundle with 30 products (upper limit) | ✅ | ✅ | |
| UG-1-TC-04 | A 31st product is rejected with `400` | ✅ | ✅ | |
| UG-1-TC-05 | Empty `productId` | ❌ | ❌ | UG-1-BUG-01 |
| UG-1-TC-06 | Empty `quantity` | ❌ | ❌ | UG-1-BUG-02 |
| UG-1-TC-07 | `productId` with special characters | ❌ | ❌ | UG-1-BUG-04 |
| UG-1-TC-08 | `productId` with letters | ❌ | ❌ | UG-1-BUG-05 |
| UG-1-TC-09 | `productsList` sent as an object | ❌ | ✅ | UG-1-BUG-06 |
| UG-1-TC-10 | Valid request after a `productId` string | ❌ | ❌ | UG-1-BUG-07 |
| UG-1-TC-11 | `productId` that does not exist | ❌ | ❌ | UG-1-BUG-08 |
| UG-1-TC-12 | Bundle that does not exist (`404`) | ✅ | ✅ | |
| UG-1-TC-13 | A repeated product adds up its quantity | ✅ | ✅ | |

## Bugs

| ID | Bug | Severity | Evidence |
|---|---|---|---|
| UG-1-BUG-01 | `"productId": ""` returns `500` (`invalid input syntax for type integer`), but the empty value is saved in `productsList` | Critical | [screenshot](https://drive.google.com/file/d/19-Rq8XeAYZImA_7P6AU8GxryhA0F5qIB/view?usp=sharing) |
| UG-1-BUG-02 | `"quantity": ""` returns `200` and saves the empty quantity in `productsList` | High | [screenshot](https://drive.google.com/file/d/128XhAIGAycZNiB353bWTXUfZsNV0otjo/view?usp=sharing) |
| UG-1-BUG-04 | `"productId": "@!?"` returns `500`, but the value is saved in `productsList` | Critical | [screenshot](https://drive.google.com/file/d/1mI4vPGc8Sie4nj3axcMvTQ5lR7HzYyzv/view?usp=sharing) |
| UG-1-BUG-05 | `"productId": "uno"` returns `500`, but the value is saved in `productsList` | Critical | [screenshot](https://drive.google.com/file/d/1mzesNACeC7dFhAXarnmJ5-mnaVIvhqpW/view?usp=sharing) |
| UG-1-BUG-06 | `productsList` sent as an object returns `500` (`productsList.map is not a function`) instead of `400`. The database does not change | Low | [screenshot](https://drive.google.com/file/d/12EFonp2ZGCYbEWZ0avt29-SqdoTmuIhF/view?usp=sharing) |
| UG-1-BUG-07 | `"productId": "Twelve"` returns `500` but is saved. A later valid request (`"productId": 44`) also returns `500`, yet product 44 is added | Critical | [screenshot](https://drive.google.com/file/d/1KJPLx0StFLJ4wbdi0IS-AjF2xFeJftdC/view?usp=sharing) |
| UG-1-BUG-08 | A `productId` that does not exist (999999) returns `200` and is saved in `productsList` with `productsCount` 1, with no row in `grocery_bundle_products` | High | [screenshot](https://drive.google.com/file/d/1U8HyKAYtLSzzcJXB33gqZ7ru0tVesNKS/view?usp=sharing) |

The database shows what the status code hides: the API writes `productsList` before it validates the products. Invalid values never reach `grocery_bundle_products`, so after a failed request the two tables disagree, and a `500` does not mean that nothing was saved.

## How I ran each test

- Every negative case ran on a new bundle, so one corrupted bundle could not affect the next test. TC-01 to TC-04 and TC-13 share one bundle on purpose, because each one builds on the result of the previous one.
- Before each negative case I checked the starting state of the bundle (`GET /api/v1/grocery-bundles/{id}`). After every request I downloaded a new dump and ran the query.
- Each test case has separate expected and actual results for the API and for the database, so it can pass in one layer and fail in the other (TC-09).

## What this project shows

- I check the stored data, not only the status code: 4 of the 7 bugs return `500` and still write to the database.
- I write SQL with `JOIN`, `LEFT JOIN`, `GROUP BY`, `COUNT(DISTINCT)` and `SUM` to check boundary values and data integrity.
- I compare two sources of the same data, a JSON column and a relational table, and report where they disagree.
- Every failed test case has a bug report with steps to reproduce, expected and actual results, severity and a screenshot of Postman and the query result.
