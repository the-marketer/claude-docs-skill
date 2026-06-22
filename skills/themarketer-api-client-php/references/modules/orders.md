# Orders module

Manages order syncing, retail orders, feed URL setup, and ecommerce stats. Uses the **REST gateway**.

```php
$ordersApi = $client->orders();
```

---

## `getEcommerceStats(): array`

Returns ecommerce statistics. No input.

```php
$stats = $ordersApi->getEcommerceStats();
```

---

## `saveOrder(array $payload): array`

Creates or syncs an order using the standard payload format.

**Required fields** (all required unless noted):

| Field            | Type                          | Notes                                |
| ---------------- | ----------------------------- | ------------------------------------ |
| `number`         | `int`                         | Order identifier                     |
| `email_address`  | `string`                      | Customer email                       |
| `phone`          | `string`                      |                                      |
| `firstname`      | `string`                      |                                      |
| `lastname`       | `string`                      |                                      |
| `city`           | `string`                      |                                      |
| `county`         | `string`                      |                                      |
| `address`        | `string`                      |                                      |
| `discount_value` | `float`                       | Use `0.0` if none                    |
| `discount_code`  | `string`                      | Use `'-'` if none                    |
| `shipping`       | `float`                       |                                      |
| `tax`            | `float`                       |                                      |
| `total_value`    | `float`                       |                                      |
| `products`       | `list<array>` (min 1 item)    | Product lines, see below             |

Each item in `products` must contain:

| Field           | Type     | Notes                       |
| --------------- | -------- | --------------------------- |
| `product_id`    | `int`    |                             |
| `price`         | `float`  | Unit price                  |
| `quantity`      | `int`    |                             |
| `variation_sku` | `string` | SKU for the specific variant |

Note the field name: it's `email_address` here (the orders module). Subscribers and several event modules use `email` instead. Don't mix them.

```php
$result = $ordersApi->saveOrder([
    'number'         => 1001,
    'email_address'  => 'john@doe.com',
    'phone'          => '+40123456789',
    'firstname'      => 'John',
    'lastname'       => 'Doe',
    'city'           => 'Bucharest',
    'county'         => 'Bucharest',
    'address'        => 'Street 1, no 2',
    'discount_value' => 0.0,
    'discount_code'  => '-',
    'shipping'       => 0.0,
    'tax'            => 0.0,
    'total_value'    => 99.99,
    'products'       => [
        [
            'product_id'    => 123,
            'price'         => 99.99,
            'quantity'      => 1,
            'variation_sku' => 'SKU-123',
        ],
    ],
]);
```

---

## `saveOrderRetail(array $payload): array`

Same as `saveOrder` but for retail orders. **Adds 4 required fields** on top of the `saveOrder` payload:

| Field           | Type     | Notes              |
| --------------- | -------- | ------------------ |
| `store_id`      | `int`    | Retail store ID    |
| `store_name`    | `string` |                    |
| `store_city`    | `string` |                    |
| `store_country` | `string` | Country code, e.g. `RO` |

```php
$result = $ordersApi->saveOrderRetail([
    // ...all fields from saveOrder...
    'store_id'      => 10,
    'store_name'    => 'Store name',
    'store_city'    => 'Bucharest',
    'store_country' => 'RO',
]);
```

---

## `updateFeedUrl(string $url, ?string $type = null): array`

Sets or updates the product/category/brand feed URL.

- `$url` — feed URL (required)
- `$type` — optional, one of `product`, `category`, `brand`

```php
$ordersApi->updateFeedUrl('https://shop.example.com/feed.xml', 'product');
```

---

## `updateOrderFeedUrl(string $url, ?string $type = null): array`

Sets or updates the order feed URL.

- `$url` — order feed URL
- `$type` — optional feed type

```php
$ordersApi->updateOrderFeedUrl('https://shop.example.com/orders-feed.xml');
```

---

## `updateOrderStatus(string $orderNumber, string $status): array`

Updates the status of an existing order.

```php
$ordersApi->updateOrderStatus('1001', 'shipped');
```

---

## Common pitfalls in this module

- `products` cannot be empty. Even one product is required.
- `email_address` (with underscore) — not `email`.
- `number` is `int`, not string. Same for `quantity` and `product_id`.
- `total_value`, `price`, `shipping`, `tax`, `discount_value` are `float`. Sending strings will trigger `ValidationException`.
- Retail orders use `saveOrderRetail`, NOT `saveOrder` with extra fields. The two have different DTOs.
