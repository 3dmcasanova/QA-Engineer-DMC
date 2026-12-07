[English](README.md) | **Español**

# Urban Grocers · Pruebas de base de datos

Sprint 6. Volví a la historia de usuario UG-1 de Urban Grocers, agregar productos a un paquete, y revisé cada petición en dos lugares: la respuesta HTTP en Postman y lo que realmente quedó guardado en la base de datos. Después de cada petición descargué un dump SQLite del servidor (`GET /api/db/resources/dump/sqlite`) y lo consulté con SQL.

Todo el trabajo está en una sola hoja de cálculo: [ver la hoja completa](https://docs.google.com/spreadsheets/d/1Y1R15sklB_SQ0EOm_rhuBvbdPRjCx5ZqnBHN-_XHxwA/edit).

## Resultados

| | API | Base de datos |
|---|---|---|
| Casos de prueba | 13 | 13 |
| Aprobados | 6 | 7 |
| Fallidos | 7 | 6 |

Bugs documentados: **7** (4 de gravedad crítica, 2 alta y 1 baja).

[Casos de prueba](https://docs.google.com/spreadsheets/d/1Y1R15sklB_SQ0EOm_rhuBvbdPRjCx5ZqnBHN-_XHxwA/edit#gid=205736648) · [Consultas SQL](https://docs.google.com/spreadsheets/d/1Y1R15sklB_SQ0EOm_rhuBvbdPRjCx5ZqnBHN-_XHxwA/edit#gid=1242555978) · [Bug reports](https://docs.google.com/spreadsheets/d/1Y1R15sklB_SQ0EOm_rhuBvbdPRjCx5ZqnBHN-_XHxwA/edit#gid=2068035003)

## Qué revisé en la base de datos

Un paquete se guarda en dos lugares, y consulté los dos:

| Tabla | Qué contiene |
|---|---|
| `grocery_bundle_model` | El paquete, con `productsList` (una columna de texto JSON) y `productsCount` |
| `grocery_bundle_products` | Una fila por producto del paquete, con `productId` y `quantity` |
| `product_model` | El catálogo de productos, para confirmar si un `productId` existe |

Cada consulta trae `id`, `productsList` y `productsCount` del paquete y une `grocery_bundle_products` con un `LEFT JOIN`, para que el paquete aparezca aunque no tenga filas de productos. Para el límite de 30 productos cuento los productos distintos con `COUNT(DISTINCT productId)` y las unidades con un `SUM(quantity)` aparte:

```sql
SELECT gb.id, gb.productsList, gb.productsCount,
       COUNT(DISTINCT gbp.productId) AS productos_distintos,
       SUM(gbp.quantity) AS unidades
FROM grocery_bundle_model gb
LEFT JOIN grocery_bundle_products gbp ON gbp.groceryBundleId = gb.id
WHERE gb.id = 1926
GROUP BY gb.id
```

La consulta de cada caso está en [queries.sql](queries.sql).

## Casos de prueba

| ID | Escenario | API | Base de datos | Bug |
|---|---|---|---|---|
| UG-1-TC-01 | Agregar un producto existente a un paquete vacío | ✅ | ✅ | |
| UG-1-TC-02 | Paquete con 29 productos | ✅ | ✅ | |
| UG-1-TC-03 | Paquete con 30 productos (límite superior) | ✅ | ✅ | |
| UG-1-TC-04 | Un producto 31 se rechaza con `400` | ✅ | ✅ | |
| UG-1-TC-05 | `productId` vacío | ❌ | ❌ | UG-1-BUG-01 |
| UG-1-TC-06 | `quantity` vacío | ❌ | ❌ | UG-1-BUG-02 |
| UG-1-TC-07 | `productId` con caracteres especiales | ❌ | ❌ | UG-1-BUG-04 |
| UG-1-TC-08 | `productId` con letras | ❌ | ❌ | UG-1-BUG-05 |
| UG-1-TC-09 | `productsList` enviado como objeto | ❌ | ✅ | UG-1-BUG-06 |
| UG-1-TC-10 | Petición válida después de un `productId` de texto | ❌ | ❌ | UG-1-BUG-07 |
| UG-1-TC-11 | `productId` que no existe | ❌ | ❌ | UG-1-BUG-08 |
| UG-1-TC-12 | Paquete que no existe (`404`) | ✅ | ✅ | |
| UG-1-TC-13 | Un producto repetido acumula su cantidad | ✅ | ✅ | |

## Bugs

| ID | Bug | Gravedad | Evidencia |
|---|---|---|---|
| UG-1-BUG-01 | `"productId": ""` responde `500` (`invalid input syntax for type integer`), pero el valor vacío se guarda en `productsList` | Crítica | [captura](https://drive.google.com/file/d/19-Rq8XeAYZImA_7P6AU8GxryhA0F5qIB/view?usp=sharing) |
| UG-1-BUG-02 | `"quantity": ""` responde `200` y guarda la cantidad vacía en `productsList` | Alta | [captura](https://drive.google.com/file/d/128XhAIGAycZNiB353bWTXUfZsNV0otjo/view?usp=sharing) |
| UG-1-BUG-04 | `"productId": "@!?"` responde `500`, pero el valor se guarda en `productsList` | Crítica | [captura](https://drive.google.com/file/d/1mI4vPGc8Sie4nj3axcMvTQ5lR7HzYyzv/view?usp=sharing) |
| UG-1-BUG-05 | `"productId": "uno"` responde `500`, pero el valor se guarda en `productsList` | Crítica | [captura](https://drive.google.com/file/d/1mzesNACeC7dFhAXarnmJ5-mnaVIvhqpW/view?usp=sharing) |
| UG-1-BUG-06 | `productsList` enviado como objeto responde `500` (`productsList.map is not a function`) en lugar de `400`. La base de datos no cambia | Baja | [captura](https://drive.google.com/file/d/12EFonp2ZGCYbEWZ0avt29-SqdoTmuIhF/view?usp=sharing) |
| UG-1-BUG-07 | `"productId": "Twelve"` responde `500` pero se guarda. Una petición válida posterior (`"productId": 44`) también responde `500`, y aun así el producto 44 se agrega | Crítica | [captura](https://drive.google.com/file/d/1KJPLx0StFLJ4wbdi0IS-AjF2xFeJftdC/view?usp=sharing) |
| UG-1-BUG-08 | Un `productId` que no existe (999999) responde `200` y se guarda en `productsList` con `productsCount` 1, sin fila en `grocery_bundle_products` | Alta | [captura](https://drive.google.com/file/d/1U8HyKAYtLSzzcJXB33gqZ7ru0tVesNKS/view?usp=sharing) |

La base de datos muestra lo que el código de estado oculta: la API escribe `productsList` antes de validar los productos. Los valores inválidos nunca llegan a `grocery_bundle_products`, así que después de una petición fallida las dos tablas no coinciden, y un `500` no significa que no se haya guardado nada.

## Cómo ejecuté cada prueba

- Cada caso negativo corrió en un paquete nuevo, para que un paquete dañado no afectara la siguiente prueba. TC-01 a TC-04 y TC-13 comparten un paquete a propósito, porque cada uno parte del resultado del anterior.
- Antes de cada caso negativo revisé el estado inicial del paquete (`GET /api/v1/grocery-bundles/{id}`). Después de cada petición descargué un dump nuevo y ejecuté la consulta.
- Cada caso tiene resultado esperado y real por separado para la API y para la base de datos, así que puede aprobar en una capa y fallar en la otra (TC-09).

## Qué muestra este proyecto

- Reviso los datos guardados, no solo el código de estado: 4 de los 7 bugs responden `500` y aun así escriben en la base de datos.
- Escribo SQL con `JOIN`, `LEFT JOIN`, `GROUP BY`, `COUNT(DISTINCT)` y `SUM` para comprobar valores límite e integridad de los datos.
- Comparo dos fuentes del mismo dato, una columna JSON y una tabla relacional, y reporto dónde no coinciden.
- Cada caso fallido tiene su bug report con pasos para reproducir, resultado esperado y real, gravedad y una captura de Postman y del resultado de la consulta.
