# Events module

Send standard and custom behavioral events. **This module is split across BOTH gateways** — read this section before writing code.

```php
$eventsApi = $client->events();
```

## Gateway split

| Method            | Gateway   | Requires `trackingKey`? |
| ----------------- | --------- | ----------------------- |
| `sendCustomApi`   | REST      | No                      |
| `sendCustom`      | Tracking  | **Yes**                 |
| `viewHomepage`    | Tracking  | **Yes**                 |
| `setEmail`        | Tracking  | **Yes**                 |
| `viewProduct`     | Tracking  | **Yes**                 |
| `addToCart`       | Tracking  | **Yes**                 |
| `removeFromCart`  | Tracking  | **Yes**                 |
| `addToWishlist`   | Tracking  | **Yes**                 |
| `removeFromWishlist` | Tracking | **Yes**                 |
| `initiateCheckout` | Tracking | **Yes**                 |
| `search`          | Tracking  | **Yes**                 |
| `serveJavascript` | Tracking  | (uses passed-in key)    |

If `trackingKey` is missing in the `Client` config, every tracking method raises `ValidationException` BEFORE the HTTP request. This is the single most common bug for users of this module. If `sendCustomApi` works but `viewProduct` fails, the cause is missing `trackingKey`.

## Shared tracking-event payload base

Most tracking-gateway methods require these fields:

| Field             | Type      | Required | Notes                          |
| ----------------- | --------- | -------- | ------------------------------ |
| `did`             | `string`  | yes      | Device/session ID (per visitor) |
| `event`           | `string`  | yes      | Event name (often the same as the method, e.g. `view_product`) |
| `url`             | `string`  | yes      | Page URL where event occurred  |
| `http_user_agent` | `string`  | yes      | Browser UA                     |
| `remote_addr`     | `string`  | yes      | Visitor IP                     |
| `source`          | `?string` | no       | Optional source/channel tag    |

Each method below adds extra fields on top of this base. `did`, `http_user_agent`, and `remote_addr` should be captured at request time from the visitor — don't reuse the same `did` across users.

---

## `sendCustomApi(array $payload): array` — REST

Custom event sent through REST. Lighter payload than `sendCustom`.

| Field   | Type     | Required | Notes        |
| ------- | -------- | -------- | ------------ |
| `email` | `string` | yes      | Valid email  |
| `event` | `string` | yes      |              |

```php
$eventsApi->sendCustomApi([
    'email' => 'user@example.com',
    'event' => 'newsletter_click',
]);
```

---

## `sendCustom(array $payload): array` — Tracking

Custom event sent through tracking.

Base fields + `email` (required, valid email).

```php
$eventsApi->sendCustom([
    'did'             => 'device-abc',
    'email'           => 'user@example.com',
    'event'           => 'product_viewed',
    'url'             => 'https://shop.example.com/p/1',
    'http_user_agent' => 'Mozilla/5.0',
    'remote_addr'     => '203.0.113.10',
]);
```

---

## `viewHomepage(array $payload): array` — Tracking

Page view event (`ViewHomepageEvent`). Just the base fields.

```php
$eventsApi->viewHomepage([
    'did'             => 'device-abc',
    'event'           => 'view_homepage',
    'url'             => 'https://shop.example.com/',
    'http_user_agent' => 'Mozilla/5.0',
    'remote_addr'     => '203.0.113.10',
]);
```

---

## `setEmail(array $payload): array` — Tracking

Associate an email with a tracking session. Full identity payload.

| Field             | Type      | Required | Notes        |
| ----------------- | --------- | -------- | ------------ |
| `did`             | `string`  | yes      |              |
| `event`           | `string`  | yes      |              |
| `email_address`   | `string`  | yes      | Valid email — note `email_address`, not `email` |
| `firstname`       | `string`  | yes      |              |
| `lastname`        | `string`  | yes      |              |
| `phone`           | `string`  | yes      |              |
| `url`             | `string`  | yes      | Valid URL    |
| `http_user_agent` | `string`  | yes      |              |
| `remote_addr`     | `string`  | yes      |              |
| `source`          | `?string` | no       |              |

This is the only event that uses `email_address` (matching the convention used in `orders()`).

---

## `viewProduct(array $payload): array` — Tracking

Product view event.

Base fields + `product_id` (`string`, required).

```php
$eventsApi->viewProduct([
    'did'             => 'device-abc',
    'event'           => 'view_product',
    'product_id'      => '42',
    'url'             => 'https://shop.example.com/p/42',
    'http_user_agent' => 'Mozilla/5.0',
    'remote_addr'     => '203.0.113.10',
]);
```

---

## `addToCart(array $payload): array` — Tracking

Adds a product line to cart.

| Field             | Type     | Required | Notes                                         |
| ----------------- | -------- | -------- | --------------------------------------------- |
| `did`             | `string` | yes      |                                               |
| `event`           | `string` | yes      | e.g. `add_to_cart`                            |
| `product_id`      | `int`    | yes      | Positive. May be sent as numeric string; normalized internally. |
| `quantity`        | `int`    | yes      | Positive                                      |
| `variation`       | `array`  | yes      | `['id' => string, 'sku' => string]`           |
| `http_user_agent` | `string` | yes      |                                               |
| `url`             | `string` | yes      | Valid URL                                     |
| `remote_addr`     | `string` | yes      |                                               |
| `source`          | `?string`| no       |                                               |

```php
$line = [
    'did'             => 'device-abc',
    'event'           => 'add_to_cart',
    'product_id'      => 100,
    'quantity'        => 1,
    'variation'       => ['id' => 'var-1', 'sku' => 'SKU-1'],
    'http_user_agent' => 'Mozilla/5.0',
    'url'             => 'https://shop.example.com/p/100',
    'remote_addr'     => '203.0.113.10',
];

$eventsApi->addToCart($line);
```

---

## `removeFromCart`, `addToWishlist`, `removeFromWishlist` — Tracking

Same payload schema as `addToCart` (`ProductLineEvent`). Only the `event` value changes:

```php
$eventsApi->removeFromCart([...$line, 'event' => 'remove_from_cart']);
$eventsApi->addToWishlist([...$line, 'event' => 'add_to_wishlist']);
$eventsApi->removeFromWishlist([...$line, 'event' => 'remove_from_wishlist']);
```

---

## `initiateCheckout(array $payload): array` — Tracking

Same field set as `viewHomepage`. Just the base fields.

```php
$eventsApi->initiateCheckout([
    'did'             => 'device-abc',
    'event'           => 'initiate_checkout',
    'url'             => 'https://shop.example.com/checkout',
    'http_user_agent' => 'Mozilla/5.0',
    'remote_addr'     => '203.0.113.10',
]);
```

---

## `search(array $payload): array` — Tracking

Site search event.

Base fields + `search_term` (`string`, required).

```php
$eventsApi->search([
    'did'             => 'device-abc',
    'event'           => 'search',
    'search_term'     => 'running shoes',
    'url'             => 'https://shop.example.com/search?q=running',
    'http_user_agent' => 'Mozilla/5.0',
    'remote_addr'     => '203.0.113.10',
]);
```

---

## `serveJavascript(string $trackingKey): array` — Tracking

Loads the tracking JavaScript resource for a given key.

- `$trackingKey` — `string`, 6–20 characters, required.

```php
$eventsApi->serveJavascript('abcdef123456');
```

---

## Common pitfalls

1. **Missing `trackingKey` in `Client` config** → every tracking event fails with `ValidationException`. `sendCustomApi` (REST) works, others don't. Fix by setting `trackingKey`.
2. **`setEmail` uses `email_address`**, while `sendCustom` uses `email`. They are different DTOs.
3. **`product_id` is `int` in cart/wishlist events** but `string` in `viewProduct`. Don't unify them.
4. **`variation` is required** on `addToCart`/`removeFromCart`/`addToWishlist`/`removeFromWishlist`. Both `id` and `sku` inside it are required.
5. **Reuse of `did` across visitors** breaks analytics — generate a per-visitor identifier (cookie or session-based) and pass it consistently within that visit.
6. **`url` is URL-validated** — must be a valid absolute URL. Empty strings or paths-only fail.
7. **Don't rename event values to match method names**. The library generally uses the `event` value you pass; it doesn't auto-fill it. Use the conventional names (`view_product`, `add_to_cart`, etc.) unless the integration documents otherwise.
