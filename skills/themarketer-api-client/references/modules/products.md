# Products module

Synchronize products, categories, and brands. Uses the **REST gateway**.

```php
$productsApi = $client->products();
```

---

## `createProduct(array $payload): array`

Creates a product.

| Field                   | Type                       | Required | Notes                                   |
| ----------------------- | -------------------------- | -------- | --------------------------------------- |
| `id`                    | `string`                   | yes      | Internal product ID                     |
| `sku`                   | `string`                   | yes      |                                         |
| `name`                  | `string`                   | yes      |                                         |
| `description`           | `string`                   | yes      |                                         |
| `url`                   | `string`                   | yes      | Product page URL                        |
| `main_image`            | `string`                   | yes      | Image URL                               |
| `category`              | `string`                   | yes      |                                         |
| `brand`                 | `string`                   | yes      |                                         |
| `acquisition_price`     | `float`                    | yes      |                                         |
| `price`                 | `float`                    | yes      |                                         |
| `sale_price`            | `string`                   | yes      | Yes, **string** here (not float)        |
| `availability`          | `int`                      | yes      |                                         |
| `stock`                 | `int`                      | yes      |                                         |
| `media_gallery`         | `array` of exactly 2 strings | yes    | **Exactly 2 image URLs**                |
| `created_at`            | `string`                   | yes      |                                         |
| `extra_attributes`      | `?array<string, string>`   | no       |                                         |
| `sale_price_start_date` | `?string`                  | no       |                                         |
| `sale_price_end_date`   | `?string`                  | no       |                                         |

```php
$productsApi->createProduct([
    'id'                => 'SKU-123',
    'sku'               => 'SKU-123',
    'name'              => 'Product name',
    'description'       => 'Product description',
    'url'               => 'https://shop.example.com/products/sku-123',
    'main_image'        => 'https://shop.example.com/images/sku-123.jpg',
    'category'          => 'Category',
    'brand'             => 'Brand',
    'acquisition_price' => 50.0,
    'price'             => 99.99,
    'sale_price'        => '89.99',
    'availability'      => 1,
    'stock'             => 10,
    'media_gallery'     => [
        'https://shop.example.com/images/sku-123.jpg',
        'https://shop.example.com/images/sku-123-2.jpg',
    ],
    'created_at'        => '2026-01-01T10:00:00Z',
]);
```

---

## `syncBrands(array $payload): array`

Creates or updates a brand.

| Field       | Type     | Required |
| ----------- | -------- | -------- |
| `id`        | `string` | yes      |
| `name`      | `string` | yes      |
| `url`       | `string` | yes      |
| `image_url` | `string` | yes      |

```php
$productsApi->syncBrands([
    'id'        => 'brand-10',
    'name'      => 'Brand',
    'url'       => 'https://shop.example.com/brands/brand-10',
    'image_url' => 'https://shop.example.com/images/brands/brand-10.jpg',
]);
```

---

## `syncCategories(array $payload): array`

Creates or updates a category.

| Field       | Type     | Required | Notes                              |
| ----------- | -------- | -------- | ---------------------------------- |
| `id`        | `string` | yes      |                                    |
| `name`      | `string` | yes      |                                    |
| `hierarchy` | `string` | yes      | e.g. `Root > Subcategory > Leaf`   |
| `url`       | `string` | yes      |                                    |
| `image_url` | `string` | yes      |                                    |

```php
$productsApi->syncCategories([
    'id'        => 'cat-10',
    'name'      => 'Category',
    'hierarchy' => 'Root > Category',
    'url'       => 'https://shop.example.com/category/cat-10',
    'image_url' => 'https://shop.example.com/images/categories/cat-10.jpg',
]);
```

---

## `updateProduct(array $payload): array`

Updates an existing product. Same fields as `createProduct`, but only `id` and `sku` are required; everything else is optional. **Difference**: `media_gallery` here allows up to 2 items (not exactly 2).

| Field                   | Type                       | Required |
| ----------------------- | -------------------------- | -------- |
| `id`                    | `string`                   | yes      |
| `sku`                   | `string`                   | yes      |
| `name`                  | `?string`                  | no       |
| `description`           | `?string`                  | no       |
| `url`                   | `?string`                  | no       |
| `main_image`            | `?string`                  | no       |
| `category`              | `?string`                  | no       |
| `brand`                 | `?string`                  | no       |
| `acquisition_price`     | `?float`                   | no       |
| `price`                 | `?float`                   | no       |
| `sale_price`            | `?string`                  | no       |
| `availability`          | `?int`                     | no       |
| `stock`                 | `?int`                     | no       |
| `media_gallery`         | `?array` (max 2 strings)   | no       |
| `created_at`            | `?string`                  | no       |
| `extra_attributes`      | `?array<string, string>`   | no       |
| `sale_price_start_date` | `?string`                  | no       |
| `sale_price_end_date`   | `?string`                  | no       |

```php
$productsApi->updateProduct([
    'id'    => 'SKU-123',
    'sku'   => 'SKU-123',
    'price' => 89.99,
    'stock' => 7,
]);
```

---

## Common pitfalls

- `media_gallery` for `createProduct` requires **exactly 2** strings — not 1, not 3. `updateProduct` allows **up to 2**.
- `sale_price` is `string`, while `price` and `acquisition_price` are `float`. This asymmetry is real and intentional.
- `availability` and `stock` are `int`. `'1'` (string) will fail validation.
- `extra_attributes` is `array<string, string>` — values must be strings, not mixed types.
- `id` and `sku` can be the same value; many catalogs use SKU as the canonical ID.
