# Events module

Send standard and custom behavioral events. **This module is split across BOTH gateways** — read this section before writing code. All methods are `async` and take a **payload object** (except `serveJavascript`, which is positional).

```ts
const eventsApi = client.events();
```

## Gateway split

| Method               | Gateway   | Requires `trackingKey`? |
| -------------------- | --------- | ----------------------- |
| `sendCustomApi`      | REST      | No                      |
| `sendCustom`         | Tracking  | **Yes**                 |
| `viewHomepage`       | Tracking  | **Yes**                 |
| `setEmail`           | Tracking  | **Yes**                 |
| `viewProduct`        | Tracking  | **Yes**                 |
| `addToCart`          | Tracking  | **Yes**                 |
| `removeFromCart`     | Tracking  | **Yes**                 |
| `addToWishlist`      | Tracking  | **Yes**                 |
| `removeFromWishlist` | Tracking  | **Yes**                 |
| `initiateCheckout`   | Tracking  | **Yes**                 |
| `search`             | Tracking  | **Yes**                 |
| `serveJavascript`    | Tracking  | (uses passed-in key)    |

If `trackingKey` is missing in the `Client` config, every tracking method raises `ValidationException` BEFORE the HTTP request. This is the single most common bug for users of this module. If `sendCustomApi` works but `viewProduct` fails, the cause is a missing `trackingKey`.

## Shared tracking-event payload base

Most tracking-gateway methods require these fields:

| Field             | Type      | Required | Notes                            |
| ----------------- | --------- | -------- | -------------------------------- |
| `did`             | `string`  | yes      | Device/session ID (per visitor)  |
| `event`           | `string`  | yes      | Event name (e.g. `view_product`) |
| `url`             | `string`  | yes      | Page URL where event occurred (URL-validated) |
| `http_user_agent` | `string`  | yes      | Browser UA                       |
| `remote_addr`     | `string`  | yes      | Visitor IP                       |
| `source`          | `string`  | no       | Optional source/channel tag      |

Capture `did`, `http_user_agent`, and `remote_addr` per visitor at request time — don't reuse the same `did` across users.

---

## `sendCustomApi(payload): Promise<object>` — REST

Custom event sent through REST. Lighter payload than `sendCustom`.

| Field   | Type     | Required | Notes       |
| ------- | -------- | -------- | ----------- |
| `email` | `string` | yes      | Valid email |
| `event` | `string` | yes      |             |

```ts
await eventsApi.sendCustomApi({ email: 'user@example.com', event: 'newsletter_click' });
```

---

## `sendCustom(payload): Promise<object>` — Tracking

Base fields + `email` (required, valid email).

```ts
await eventsApi.sendCustom({
  did: 'device-abc',
  email: 'user@example.com',
  event: 'product_viewed',
  url: 'https://shop.example.com/p/1',
  http_user_agent: 'Mozilla/5.0',
  remote_addr: '203.0.113.10',
});
```

---

## `viewHomepage(payload): Promise<object>` — Tracking

Page view event. Just the base fields.

```ts
await eventsApi.viewHomepage({
  did: 'device-abc',
  event: 'view_homepage',
  url: 'https://shop.example.com/',
  http_user_agent: 'Mozilla/5.0',
  remote_addr: '203.0.113.10',
});
```

---

## `setEmail(payload): Promise<object>` — Tracking

Associate an email with a tracking session. Full identity payload.

| Field             | Type     | Required | Notes                                   |
| ----------------- | -------- | -------- | --------------------------------------- |
| `did`             | `string` | yes      |                                         |
| `event`           | `string` | yes      |                                         |
| `email_address`   | `string` | yes      | Valid email — note `email_address`, not `email` |
| `firstname`       | `string` | yes      |                                         |
| `lastname`        | `string` | yes      |                                         |
| `phone`           | `string` | yes      |                                         |
| `url`             | `string` | yes      | URL-validated                           |
| `http_user_agent` | `string` | yes      |                                         |
| `remote_addr`     | `string` | yes      |                                         |
| `source`          | `string` | no       |                                         |

This is the only event that uses `email_address` (matching the convention in `orders()`).

---

## `viewProduct(payload): Promise<object>` — Tracking

Base fields + `product_id` (`string`, required).

```ts
await eventsApi.viewProduct({
  did: 'device-abc',
  event: 'view_product',
  product_id: '42',
  url: 'https://shop.example.com/p/42',
  http_user_agent: 'Mozilla/5.0',
  remote_addr: '203.0.113.10',
});
```

---

## `addToCart(payload): Promise<object>` — Tracking

Adds a product line to cart.

| Field             | Type     | Required | Notes                                            |
| ----------------- | -------- | -------- | ------------------------------------------------ |
| `did`             | `string` | yes      |                                                  |
| `event`           | `string` | yes      | e.g. `add_to_cart`                               |
| `product_id`      | `number` | yes      | Positive. May be sent as numeric string; normalized internally. |
| `quantity`        | `number` | yes      | Positive                                         |
| `variation`       | `object` | yes      | `{ id: string, sku: string }`                    |
| `http_user_agent` | `string` | yes      |                                                  |
| `url`             | `string` | yes      | URL-validated                                    |
| `remote_addr`     | `string` | yes      |                                                  |
| `source`          | `string` | no       |                                                  |

```ts
const line = {
  did: 'device-abc',
  event: 'add_to_cart',
  product_id: 100,
  quantity: 1,
  variation: { id: 'var-1', sku: 'SKU-1' },
  http_user_agent: 'Mozilla/5.0',
  url: 'https://shop.example.com/p/100',
  remote_addr: '203.0.113.10',
};

await eventsApi.addToCart(line);
```

---

## `removeFromCart`, `addToWishlist`, `removeFromWishlist` — Tracking

Same payload schema as `addToCart` (`ProductLineEvent`). Only the `event` value changes:

```ts
await eventsApi.removeFromCart({ ...line, event: 'remove_from_cart' });
await eventsApi.addToWishlist({ ...line, event: 'add_to_wishlist' });
await eventsApi.removeFromWishlist({ ...line, event: 'remove_from_wishlist' });
```

---

## `initiateCheckout(payload): Promise<object>` — Tracking

Same field set as `viewHomepage`. Just the base fields.

```ts
await eventsApi.initiateCheckout({
  did: 'device-abc',
  event: 'initiate_checkout',
  url: 'https://shop.example.com/checkout',
  http_user_agent: 'Mozilla/5.0',
  remote_addr: '203.0.113.10',
});
```

---

## `search(payload): Promise<object>` — Tracking

Base fields + `search_term` (`string`, required).

```ts
await eventsApi.search({
  did: 'device-abc',
  event: 'search',
  search_term: 'running shoes',
  url: 'https://shop.example.com/search?q=running',
  http_user_agent: 'Mozilla/5.0',
  remote_addr: '203.0.113.10',
});
```

---

## `serveJavascript(trackingKey): Promise<object>` — Tracking, positional

Loads the tracking JavaScript resource for a given key.

- `trackingKey` (`string`, required) — 6–20 characters

```ts
await eventsApi.serveJavascript('abcdef123456');
```

---

## Common pitfalls

1. **Missing `trackingKey` in `Client` config** → every tracking event fails with `ValidationException`. `sendCustomApi` (REST) works, others don't. Fix by setting `trackingKey`.
2. **`setEmail` uses `email_address`**, while `sendCustom` uses `email`. They are different schemas.
3. **`product_id` is `number` in cart/wishlist events** but `string` in `viewProduct`. Don't unify them.
4. **`variation` is required** on `addToCart`/`removeFromCart`/`addToWishlist`/`removeFromWishlist`. Both `id` and `sku` inside it are required.
5. **Reuse of `did` across visitors** breaks analytics — generate a per-visitor identifier (cookie/session) and pass it consistently within that visit.
6. **`url` is URL-validated** — must be a valid absolute URL. Empty strings or path-only values fail.
7. **Don't rename event values to match method names.** Pass the conventional names (`view_product`, `add_to_cart`, etc.); the library uses the `event` value you provide.
