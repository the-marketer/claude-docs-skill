# Orders module

Manages order syncing, retail orders, feed URL setup, and ecommerce stats. Uses the **REST gateway**. All methods are `async`.

```ts
const ordersApi = client.orders();
```

---

## `getEcommerceStats(): Promise<object>`

Returns ecommerce statistics. No input.

```ts
const stats = await ordersApi.getEcommerceStats();
```

---

## `saveOrder(payload): Promise<object>` — payload object

Creates or syncs an order using the standard payload format.

**Required fields** (all required unless noted):

| Field            | Type             | Notes                                |
| ---------------- | ---------------- | ------------------------------------ |
| `number`         | `number`         | Order identifier                     |
| `email_address`  | `string`         | Customer email                       |
| `phone`          | `string`         |                                      |
| `firstname`      | `string`         |                                      |
| `lastname`       | `string`         |                                      |
| `city`           | `string`         |                                      |
| `county`         | `string`         |                                      |
| `address`        | `string`         |                                      |
| `discount_value` | `number`         | Use `0` if none                      |
| `discount_code`  | `string`         | Use `'-'` if none                    |
| `shipping`       | `number`         |                                      |
| `tax`            | `number`         |                                      |
| `total_value`    | `number`         |                                      |
| `products`       | `object[]` (min 1) | Product lines, see below           |

Each item in `products`:

| Field           | Type     | Notes                        |
| --------------- | -------- | ---------------------------- |
| `product_id`    | `number` |                              |
| `price`         | `number` | Unit price                   |
| `quantity`      | `number` |                              |
| `variation_sku` | `string` | SKU for the specific variant |

Note the field name: it's `email_address` here (the orders module). Subscribers and several event payloads use `email` instead. Don't mix them.

```ts
const result = await ordersApi.saveOrder({
  number: 1001,
  email_address: 'john@doe.com',
  phone: '+40123456789',
  firstname: 'John',
  lastname: 'Doe',
  city: 'Bucharest',
  county: 'Bucharest',
  address: 'Street 1, no 2',
  discount_value: 0,
  discount_code: '-',
  shipping: 0,
  tax: 0,
  total_value: 99.99,
  products: [
    { product_id: 123, price: 99.99, quantity: 1, variation_sku: 'SKU-123' },
  ],
});
```

---

## `saveOrderRetail(payload): Promise<object>` — payload object

Same as `saveOrder` but for retail orders. **Adds 4 required fields** on top of the `saveOrder` payload:

| Field           | Type     | Notes                   |
| --------------- | -------- | ----------------------- |
| `store_id`      | `number` | Retail store ID         |
| `store_name`    | `string` |                         |
| `store_city`    | `string` |                         |
| `store_country` | `string` | Country code, e.g. `RO` |

```ts
const result = await ordersApi.saveOrderRetail({
  // ...all fields from saveOrder...
  store_id: 10,
  store_name: 'Store name',
  store_city: 'Bucharest',
  store_country: 'RO',
});
```

---

## `updateFeedUrl(url, type?): Promise<object>` — positional

Sets or updates the product/category/brand feed URL.

- `url` (`string`, required) — feed URL
- `type` (`string`, optional) — one of `product`, `category`, `brand` (`FeedType`)

```ts
await ordersApi.updateFeedUrl('https://shop.example.com/feed.xml', 'product');
```

---

## `updateOrderFeedUrl(url, type?): Promise<object>` — positional

Sets or updates the order feed URL.

- `url` (`string`) — order feed URL
- `type` (`string`, optional) — optional feed type

```ts
await ordersApi.updateOrderFeedUrl('https://shop.example.com/orders-feed.xml');
```

---

## `updateOrderStatus(orderNumber, orderStatus): Promise<object>` — positional (GET)

Updates the status of an existing order.

- `orderNumber` (`string`) — the order identifier
- `orderStatus` (`string`) — the new status

```ts
await ordersApi.updateOrderStatus('1001', 'shipped');
```

---

## Common pitfalls in this module

- `products` cannot be empty. Even one product is required.
- `email_address` (with underscore) — not `email`.
- `number` is `number`, not string. Same for `quantity` and `product_id`.
- `total_value`, `price`, `shipping`, `tax`, `discount_value` are `number`. Sending strings will trigger `ValidationException`.
- Retail orders use `saveOrderRetail`, NOT `saveOrder` with extra fields. The two have different schemas.
- `updateFeedUrl`/`updateOrderFeedUrl`/`updateOrderStatus` take **positional** arguments, not a payload object.
