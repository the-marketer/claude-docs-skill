# Products module

Synchronize products, categories, and brands. Uses the **REST gateway**. All methods are `async` and take a **payload object**.

```ts
const productsApi = client.products();
```

---

## `createProduct(payload): Promise<object>`

Creates a product.

| Field                   | Type       | Required | Notes                         |
| ----------------------- | ---------- | -------- | ----------------------------- |
| `id`                    | `string`   | yes      |                               |
| `sku`                   | `string`   | yes      |                               |
| `name`                  | `string`   | yes      |                               |
| `description`           | `string`   | yes      |                               |
| `url`                   | `string`   | yes      |                               |
| `main_image`            | `string`   | yes      |                               |
| `category`              | `string`   | yes      |                               |
| `brand`                 | `string`   | yes      |                               |
| `acquisition_price`     | `number`   | yes      |                               |
| `price`                 | `number`   | yes      |                               |
| `sale_price`            | `string`   | yes      | string, not number            |
| `availability`          | `number`   | yes      |                               |
| `stock`                 | `number`   | yes      |                               |
| `media_gallery`         | `string[]` | yes      | **exactly 2 items**           |
| `created_at`            | `string`   | yes      |                               |
| `extra_attributes`      | `object`   | no       |                               |
| `sale_price_start_date` | `string`   | no       |                               |
| `sale_price_end_date`   | `string`   | no       |                               |

```ts
await productsApi.createProduct({
  id: 'SKU-123',
  sku: 'SKU-123',
  name: 'Product name',
  description: 'Product description',
  url: 'https://shop.example.com/products/sku-123',
  main_image: 'https://shop.example.com/images/sku-123.jpg',
  category: 'Category',
  brand: 'Brand',
  acquisition_price: 50.0,
  price: 99.99,
  sale_price: '89.99',
  availability: 1,
  stock: 10,
  media_gallery: [
    'https://shop.example.com/images/sku-123.jpg',
    'https://shop.example.com/images/sku-123-2.jpg',
  ],
  created_at: '2026-01-01T10:00:00Z',
});
```

---

## `syncBrands(payload): Promise<object>`

Creates or updates a brand.

| Field       | Type     | Required |
| ----------- | -------- | -------- |
| `id`        | `string` | yes      |
| `name`      | `string` | yes      |
| `url`       | `string` | yes      |
| `image_url` | `string` | yes      |

```ts
await productsApi.syncBrands({
  id: 'brand-10',
  name: 'Brand',
  url: 'https://shop.example.com/brands/brand-10',
  image_url: 'https://shop.example.com/images/brands/brand-10.jpg',
});
```

---

## `syncCategories(payload): Promise<object>`

Creates or updates a category.

| Field       | Type     | Required | Notes                      |
| ----------- | -------- | -------- | -------------------------- |
| `id`        | `string` | yes      |                            |
| `name`      | `string` | yes      |                            |
| `hierarchy` | `string` | yes      | e.g. `Root > Category`     |
| `url`       | `string` | yes      |                            |
| `image_url` | `string` | yes      |                            |

```ts
await productsApi.syncCategories({
  id: 'cat-10',
  name: 'Category',
  hierarchy: 'Root > Category',
  url: 'https://shop.example.com/category/cat-10',
  image_url: 'https://shop.example.com/images/categories/cat-10.jpg',
});
```

---

## `updateProduct(payload): Promise<object>`

Updates an existing product. Only `id` and `sku` are required; everything else is optional.

| Field           | Type       | Required | Notes              |
| --------------- | ---------- | -------- | ------------------ |
| `id`            | `string`   | yes      |                    |
| `sku`           | `string`   | yes      |                    |
| `media_gallery` | `string[]` | no       | **max 2 items**    |

All other fields from `createProduct` are accepted as optional (`name`, `description`, `url`, `main_image`, `category`, `brand`, `acquisition_price`, `price`, `sale_price`, `availability`, `stock`, `created_at`, `extra_attributes`, `sale_price_start_date`, `sale_price_end_date`).

```ts
await productsApi.updateProduct({ id: 'SKU-123', sku: 'SKU-123', price: 89.99, stock: 7 });
```

---

## Common pitfalls in this module

- `createProduct` requires **exactly 2** `media_gallery` items. `updateProduct` allows **up to 2**.
- `sale_price` is a **`string`**, while `price` and `acquisition_price` are **`number`**. Don't unify them.
- `id` and `sku` are strings here (products), unlike `product_id` (`number`) in orders/events.
- Method names: brands → `syncBrands`, categories → `syncCategories` (plural). Don't guess singular forms.
