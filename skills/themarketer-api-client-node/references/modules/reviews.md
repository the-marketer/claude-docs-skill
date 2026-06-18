# Reviews module

Manage product and merchant reviews, plus Merchant Pro feed settings. Uses the **REST gateway**. All methods are `async` and take a **payload object**.

```ts
const reviewsApi = client.reviews();
```

---

## `createReview(payload): Promise<object>`

Creates a review (customer-facing flow).

| Field            | Type     | Required |
| ---------------- | -------- | -------- |
| `order_id`       | `string` | yes      |
| `review_date`    | `string` | yes      |
| `order_rating`   | `string` | no       |
| `order_review`   | `string` | no       |
| `product_rating` | `array`  | no       |
| `product_review` | `array`  | no       |
| `media_files`    | `array`  | no       |

```ts
await reviewsApi.createReview({
  order_id: '1001',
  review_date: '2026-01-01',
  order_rating: '5',
  order_review: 'Fast delivery',
});
```

---

## `getProductReviews(query?): Promise<string>` — resolves to `string`

Returns the product reviews feed content as a **raw `string`** (NOT auto-decoded JSON). All query fields optional:

| Field     | Type     | Notes    |
| --------- | -------- | -------- |
| `t`       | `number` | positive |
| `page`    | `number` | positive |
| `perPage` | `number` | positive |

```ts
const feed = await reviewsApi.getProductReviews({ page: 1, perPage: 20 });
// `feed` is a string — do not JSON.parse blindly.
```

---

## `merchantAddReview(payload): Promise<object>`

Adds a merchant review.

| Field          | Type               | Required | Notes              |
| -------------- | ------------------ | -------- | ------------------ |
| `email`        | `string`           | yes      | Valid email        |
| `product_id`   | `string \| number` | yes      |                    |
| `name`         | `string`           | no       |                    |
| `date_created` | `string`           | no       |                    |
| `rating`       | `number`           | no       | positive or zero   |
| `content`      | `string`           | no       |                    |

```ts
await reviewsApi.merchantAddReview({
  email: 'john@doe.com',
  product_id: 123,
  rating: 5,
  content: 'Great product',
});
```

---

## `merchantProSetting(payload?): Promise<object>`

Updates Merchant Pro settings. All fields optional:

| Field                | Type     |
| -------------------- | -------- |
| `product_feed_url`   | `string` |
| `inventory_feed_url` | `string` |
| `order_feed_url`     | `string` |
| `api_key`            | `string` |
| `api_password`       | `string` |

```ts
await reviewsApi.merchantProSetting({
  product_feed_url: 'https://shop.example.com/products.xml',
  inventory_feed_url: 'https://shop.example.com/inventory.xml',
  order_feed_url: 'https://shop.example.com/orders.xml',
});
```

---

## Common pitfalls in this module

- `getProductReviews` resolves to a **`string`**, not an object. Don't `JSON.parse` it unless you know the feed format.
- Method to create a customer review is `createReview`; to add a merchant review it's `merchantAddReview` — different schemas.
- `merchantAddReview.product_id` accepts a string OR number; most other modules are stricter.
- `merchantProSetting` accepts an empty/partial object — only the keys you pass are updated.
