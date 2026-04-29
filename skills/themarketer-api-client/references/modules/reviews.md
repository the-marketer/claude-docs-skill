# Reviews module

Manage product and merchant reviews. Uses the **REST gateway**.

```php
$reviewsApi = $client->reviews();
```

Note: `getProductReviews` returns `string` (raw body), not `array`. All others return `array`.

---

## `createReview(array $payload): array`

Creates a review payload (customer-facing flow).

| Field            | Type      | Required | Notes |
| ---------------- | --------- | -------- | ----- |
| `order_id`       | `string`  | yes      |       |
| `review_date`    | `string`  | yes      |       |
| `order_rating`   | `?string` | no       | e.g. `'5'` |
| `order_review`   | `?string` | no       | Free-text review |
| `product_rating` | `?array`  | no       | Per-product ratings |
| `product_review` | `?array`  | no       | Per-product reviews |
| `media_files`    | `?array`  | no       | Attached media |

```php
$reviewsApi->createReview([
    'order_id'      => '1001',
    'review_date'   => '2026-01-01',
    'order_rating'  => '5',
    'order_review'  => 'Fast delivery',
]);
```

---

## `getProductReviews(array $query = []): string`

Returns product reviews feed content. **Returns `string`** (raw response body, not auto-decoded JSON) — don't `json_decode` it without checking the format.

| Field     | Type   | Required | Notes              |
| --------- | ------ | -------- | ------------------ |
| `t`       | `?int` | no       | Positive int       |
| `page`    | `?int` | no       | Positive int       |
| `perPage` | `?int` | no       | Positive int       |

```php
$body = $reviewsApi->getProductReviews([
    'page'    => 1,
    'perPage' => 20,
]);
```

---

## `merchantAddReview(array $payload): array`

Adds a merchant review.

| Field          | Type           | Required | Notes                       |
| -------------- | -------------- | -------- | --------------------------- |
| `email`        | `string`       | yes      | Valid email                 |
| `product_id`   | `string\|int`  | yes      | Either type accepted        |
| `name`         | `?string`      | no       | Reviewer name               |
| `date_created` | `?string`      | no       |                             |
| `rating`       | `?int`         | no       | Positive or zero            |
| `content`      | `?string`      | no       | Review text                 |

```php
$reviewsApi->merchantAddReview([
    'email'      => 'john@doe.com',
    'product_id' => 123,
    'rating'     => 5,
    'content'    => 'Great product',
]);
```

---

## `merchantProSetting(array $payload): array`

Updates Merchant Pro settings (feed URLs and credentials).

| Field                | Type      | Required |
| -------------------- | --------- | -------- |
| `product_feed_url`   | `?string` | no       |
| `inventory_feed_url` | `?string` | no       |
| `order_feed_url`     | `?string` | no       |
| `api_key`            | `?string` | no       |
| `api_password`       | `?string` | no       |

All fields optional, but you typically call this with several at once.

```php
$reviewsApi->merchantProSetting([
    'product_feed_url'   => 'https://shop.example.com/products.xml',
    'inventory_feed_url' => 'https://shop.example.com/inventory.xml',
    'order_feed_url'     => 'https://shop.example.com/orders.xml',
]);
```

---

## Common pitfalls

- `getProductReviews` returns `string`, not `array`. Inspect the body before parsing.
- `merchantAddReview` accepts `product_id` as `string|int` (one of the few flexible fields in the library).
- `rating` allows zero (`0`) — useful for neutral reviews — but not negatives.
- `merchantProSetting` accepts arbitrary subsets — pass only the keys you want to update.
