---
name: themarketer-api-client
description: Use whenever the user is integrating, calling, debugging, or writing PHP code that uses `themarketer/api-client` — The Marketer's official PHP API client (PHP 8.1+, Composer). Trigger on mentions of TheMarketer, The Marketer API, the `Client` with `customerId`/`restKey`/`trackingKey`, its module accessors (`orders()`, `subscribers()`, `campaigns()`, `products()`, `events()`, `transactionals()`, `reports()`, `coupons()`, `loyalty()`, `reviews()`, `mobilePush()`), its exceptions (`ValidationException`, `UnauthorizedException`, `CustomerNotFoundException`, `ApiException`), the Laravel `TheMarketer` facade, or the `themarketer` mail transport (`MAIL_MAILER=themarketer`). Use this EVEN when the user does not name the package — e.g. "sync orders to my marketing platform from PHP", "send a tracking event from Laravel", or "push subscribers in bulk". Use whenever the user is integrating, calling, debugging, or writing PHP code that uses `themarketer/api-client` — The Marketer's official PHP API client (PHP 8.1+, Composer). Trigger on mentions of TheMarketer, The Marketer API, the `Client` with `customerId`/`restKey`/`trackingKey`, its module accessors (`orders()`, `subscribers()`, `campaigns()`, `products()`, `events()`, `transactionals()`, `reports()`, `coupons()`, `loyalty()`, `reviews()`, `mobilePush()`), its exceptions (`ValidationException`, `UnauthorizedException`, `CustomerNotFoundException`, `ApiException`), the Laravel `TheMarketer` facade, or the `themarketer` mail transport (`MAIL_MAILER=themarketer`). Use this EVEN when the user does not name the package — e.g. "sync orders to my marketing platform from PHP", "send a tracking event from Laravel", or "push subscribers in bulk".
---

# The Marketer API Client (PHP)

PHP client for The Marketer marketing platform. Wraps REST and tracking APIs behind a single `Client` with module accessors.

**Official docs:** https://the-marketer.github.io/api-client/docs/intro
**API reference (HTTP-level):** https://developers.themarketer.com/reference
**Source:** https://github.com/the-marketer/api-client
**Package:** `themarketer/api-client` on Packagist.

## Mental model — internalize this before writing any code

Every interaction follows the same five-step shape. If you find yourself doing something different, you are probably wrong:

1. **Construct one `Client`** with a single associative array (NOT positional arguments). At minimum: `customerId` + `restKey`. Add `trackingKey` only if you will hit tracking endpoints.
2. **Get a module** via a method call: `$client->orders()`, `$client->events()`, etc. Modules are lazy-built; calling them is cheap.
3. **Call a method on the module** with an array payload (or a small number of scalar arguments — depends on the method, see references).
4. **The library validates the payload locally first.** Missing/invalid fields raise `TheMarketer\ApiClient\Exception\ValidationException` BEFORE any HTTP request.
5. **HTTP errors are mapped to typed exceptions.** Successful calls return `array` (decoded JSON) — except `getProductReviews` and `getReferralLink`, which return `string`, and `checkApiCredentials`/`checkCredentials` on `Client`, which return `bool`.

## Requirements

- PHP `^8.1`
- Composer
- `ext-mbstring`

Install: `composer require themarketer/api-client`

## Initialization — single canonical snippet

```php
use TheMarketer\ApiClient\Client;

$client = new Client([
    'customerId'       => 'YOUR_CUSTOMER_ID',  // required for REST → sent as ?u=
    'restKey'          => 'YOUR_REST_KEY',     // required for REST → sent as ?k=
    'trackingKey'      => 'YOUR_TRACKING_KEY', // required only for tracking-gateway events
    'restUrl'          => 'https://t.themarketer.com', // optional, default shown
    'trackingUrl'      => 'https://t.themarketer.com', // optional, default shown
    'maxRetryAttempts' => 1,                            // optional, default 1
]);

// Smoke-test credentials before doing anything else
if (!$client->checkApiCredentials()) {
    throw new RuntimeException('Invalid The Marketer REST credentials');
}
```

**Never hardcode credentials.** Read them from environment variables. In Laravel, use the bundled service provider (see `references/laravel.md`).

## Two gateways — REST vs Tracking

This is the single most common source of bugs. Read carefully.

| Gateway      | Auth query                       | Used by                                                                                                                     |
| ------------ | -------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| **REST**     | `?u={customerId}&k={restKey}`    | Almost everything: `orders()`, `subscribers()`, `campaigns()`, `products()`, `transactionals()`, `reports()`, `coupons()`, `loyalty()`, `reviews()`, `mobilePush()`, plus `events()->sendCustomApi()`. |
| **Tracking** | `?k={trackingKey}&api_key={restKey}` | Most `events()` methods that represent on-site behavior: `sendCustom`, `viewHomepage`, `setEmail`, `viewProduct`, `addToCart`, `removeFromCart`, `addToWishlist`, `removeFromWishlist`, `initiateCheckout`, `search`, `serveJavascript`. |

If `trackingKey` is empty and you call a tracking-gateway method → `ValidationException` BEFORE any HTTP request. The library refuses to send.

## Modules — at a glance

Read the matching reference file before writing code that touches a module. Schemas are exact; do not guess field names or types.

| Module access                | What it does                                                              | Reference                              |
| ---------------------------- | ------------------------------------------------------------------------- | -------------------------------------- |
| `$client->orders()`          | Sync orders, retail orders, feed URLs, order status, ecommerce stats       | `references/modules/orders.md`         |
| `$client->subscribers()`     | Add/remove subscribers (sync/async/bulk), tags, status, lists, evolution   | `references/modules/subscribers.md`    |
| `$client->campaigns()`       | List, create, get email report, get latest campaign                       | `references/modules/campaigns.md`      |
| `$client->products()`        | Create/update products, sync brands, sync categories                      | `references/modules/products.md`       |
| `$client->transactionals()`  | Send email (sync/queued/bulk), send SMS                                   | `references/modules/transactionals.md` |
| `$client->reports()`         | Audience, email/SMS/push campaigns + automation, forms reports             | `references/modules/reports.md`        |
| `$client->events()`          | Behavioral tracking + custom events (REST or tracking gateway)             | `references/modules/events.md`         |
| `$client->coupons()`         | Available coupons, save coupon                                            | `references/modules/coupons.md`        |
| `$client->loyalty()`         | Loyalty info, manage points (`increase` / `decrease`)                     | `references/modules/loyalty.md`        |
| `$client->reviews()`         | Order reviews, merchant reviews, Merchant Pro feed settings                | `references/modules/reviews.md`        |
| `$client->mobilePush()`      | Set/remove mobile push token (`ios` / `android`)                          | `references/modules/mobile-push.md`    |

Plus, exposed directly on `Client` (delegate to `CredentialsClient`):

| Method                                     | Purpose                                                                  |
| ------------------------------------------ | ------------------------------------------------------------------------ |
| `checkApiCredentials()`                    | Verify REST credentials (returns `bool`)                                 |
| `checkCredentials($trackingKey)`           | Verify tracking key (returns `bool`)                                     |
| `getCosts()`                               | Cost info                                                                |
| `getDeliveryLogs($payload)`                | Delivery logs by email + optional pagination/date range                  |
| `getEnteredAutomation($payload)`           | Entered automation by date                                               |
| `getRealtimeVisitors()`                    | Realtime visitors                                                        |
| `getReferralLink($email = null)`           | Returns `string` (raw body), not array                                   |
| `getSmsCredit()`                           | SMS credit info                                                          |
| `config()`                                 | Returns immutable `Config` (`customerId()`, `baseRestUrl()`, ...)        |

Schemas for all of these are in `references/modules/credentials-utilities.md`.

## Error handling — single canonical pattern

```php
use TheMarketer\ApiClient\Exception\ValidationException;
use TheMarketer\ApiClient\Exception\UnauthorizedException;
use TheMarketer\ApiClient\Exception\CustomerNotFoundException;
use TheMarketer\ApiClient\Exception\MethodNotAllowedException;
use TheMarketer\ApiClient\Exception\ApiException;
use TheMarketer\ApiClient\Exception\JsonException;
use GuzzleHttp\Exception\GuzzleException;

try {
    $response = $client->orders()->saveOrder($payload);
} catch (ValidationException $e) {
    // Local payload/config validation failed — fix the payload, retrying won't help
} catch (UnauthorizedException $e) {
    // 401 — wrong/expired credentials
} catch (CustomerNotFoundException $e) {
    // 404 — wrong customer/account context
} catch (MethodNotAllowedException $e) {
    // 405 — endpoint/method mismatch
} catch (ApiException $e) {
    // Other non-2xx API errors — often business validation from the server
} catch (JsonException $e) {
    // Response body could not be JSON-decoded
} catch (GuzzleException $e) {
    // Transport-level: timeout, DNS, TLS, connection
}
```

Catch order matters: keep specific exceptions BEFORE `ApiException` (which is the generic mapped-error type). Full table in `references/errors.md`.

## Common pitfalls — check these before debugging anything else

1. **Calling a tracking-gateway event without `trackingKey`** → `ValidationException`. Symptom: works for `sendCustomApi` (REST) but blows up on `viewProduct`, `addToCart`, etc. Fix: set `trackingKey` in the `Client` array.
2. **Positional args to `Client`** → fatal type error. The constructor takes ONE array, never separate parameters.
3. **`saveOrder` with empty `products`** → `ValidationException`. The list must have at least one item, and each item needs `product_id`, `price`, `quantity`, `variation_sku`.
4. **Wrong types in payload** — `total_value` and `price` are floats, `number` and `quantity` are ints, `variation_sku` is a string. Sending them as strings or numerics that PHP doesn't auto-cast triggers validation errors.
5. **`createProduct` requires exactly 2 items in `media_gallery`.** Not "up to 2", not "at least 2" — exactly 2 strings. `updateProduct` allows up to 2.
6. **Date formats**: most date filters expect `YYYY-MM-DD`. `campaigns()->create()` `send_at` expects `Y-m-d H:i` (datetime, with space and minutes — no seconds).
7. **`checkApiCredentials()` returns `bool` on `Client`**, not array. It's `true` only when the API responds with an empty JSON array `[]`. Use `CredentialsClient` directly if you need the raw decoded body.
8. **`getProductReviews()` returns a `string`, not `array`.** Same for `getReferralLink()`. Don't `json_decode` blindly — these are not always JSON.
9. **Don't reuse one `did`/`remote_addr` across users.** Tracking-gateway events expect device-scoped values; reusing them collapses analytics.

## Reading order when the user asks something specific

1. Identify which module(s) the user's task touches (orders? events? subscribers?).
2. Read the relevant `references/modules/<module>.md` IN FULL before writing code.
3. If it's a Laravel-specific question (service provider, facade, mail transport, merged `mail.mailers.themarketer`, env vars), read `references/laravel.md`.
4. If it's about errors or troubleshooting, read `references/errors.md`.
5. If a method or parameter the user mentions is NOT in the references, do not invent it — say so and point them to https://the-marketer.github.io/api-client/docs/intro or the GitHub source.

## Output discipline

- When writing example code, **use exact field names from the references** — `email_address` (not `email`) in orders, `email` (not `email_address`) in subscribers. They differ between modules and the library will reject mismatches.
- When the user asks "what's wrong with my payload", compare it field-by-field against the schema in the reference, including types and required/optional. Most bugs are one missing field or one wrong type.
- Never claim the library does something not documented here. If unsure, say so.
