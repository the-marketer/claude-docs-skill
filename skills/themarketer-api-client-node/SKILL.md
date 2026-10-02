---
name: themarketer-api-client-node
description: Use whenever the user is integrating, calling, debugging, or writing Node.js/TypeScript code that uses `@themarketer/api-client` — The Marketer's official Node/TS API client (Node 18+, native fetch). Trigger on mentions of TheMarketer, The Marketer API, the `Client` constructed with `customerId`/`restKey`/`trackingKey`, its module accessors (`orders()`, `subscribers()`, `campaigns()`, `products()`, `events()`, `transactionals()`, `reports()`, `coupons()`, `loyalty()`, `reviews()`, `mobilePush()`), its exceptions (`ValidationException`, `UnauthorizedException`, `CustomerNotFoundException`, `ApiException`), the NestJS `TheMarketerModule`, or the Nodemailer transport (`createTheMarketerTransport`). Use this EVEN when the user does not name the package — e.g. "sync orders to my marketing platform from Node", "send a tracking event from NestJS", or "push subscribers in bulk from TypeScript".
---

# The Marketer API Client (Node.js / TypeScript)

Node/TypeScript client for The Marketer marketing platform. Wraps REST and tracking APIs behind a single `Client` with module accessors.

**Official docs:** https://the-marketer.github.io/api-client-node/docs/intro
**API reference (HTTP-level):** https://developers.themarketer.com/reference
**Source:** https://github.com/the-marketer/api-client-node
**Package:** `@themarketer/api-client` on npm.

## Mental model — internalize this before writing any code

Every interaction follows the same five-step shape. If you find yourself doing something different, you are probably wrong:

1. **Construct one `Client`** with a single config object (NOT positional arguments). At minimum: `customerId` + `restKey`. Add `trackingKey` only if you will hit tracking endpoints.
2. **Get a module** via a method call: `client.orders()`, `client.events()`, etc. Modules are lazy-built; calling them is cheap.
3. **Call a method on the module** with a payload object (or a small number of scalar arguments — depends on the method, see references).
4. **The library validates input locally first.** Zod-based validation raises `ValidationException` (code `400`) BEFORE any HTTP request when fields are missing/invalid.
5. **HTTP errors are mapped to typed exceptions.** Every method is `async`. Successful calls resolve to decoded JSON (`Record<string, unknown> | unknown[]`) — except `reviews().getProductReviews()` and `getReferralLink()`, which resolve to `string`, and `checkApiCredentials()`/`checkCredentials()` on `Client`, which resolve to `boolean`.

## Requirements

- Node.js `>=18` (uses native `fetch` — no extra HTTP dependency)
- npm (or any compatible package manager)

Install: `npm install @the-marketer/api-client`

## Initialization — single canonical snippet

```ts
import { Client } from '@themarketer/api-client';

const client = new Client({
  customerId: 'YOUR_CUSTOMER_ID',   // required for REST → sent as ?u=
  restKey: 'YOUR_REST_KEY',         // required for REST → sent as ?k=
  trackingKey: 'YOUR_TRACKING_KEY', // required only for tracking-gateway events
  restUrl: 'https://t.themarketer.com',     // optional, default shown
  trackingUrl: 'https://t.themarketer.com', // optional, default shown
  maxRetryAttempts: 1,                       // optional, default 1
});

// Smoke-test credentials before doing anything else
if (!(await client.checkApiCredentials())) {
  throw new Error('Invalid The Marketer REST credentials');
}
```

**Never hardcode credentials.** The client never reads the environment on its own — read `process.env` yourself and pass the values in. Load a `.env` with [`dotenv`](https://www.npmjs.com/package/dotenv) (`import 'dotenv/config'`) **before** reading `process.env`. See `references/authentication.md`.

## Two gateways — REST vs Tracking

This is the single most common source of bugs. Read carefully.

| Gateway      | Auth query                            | Used by                                                                                                                     |
| ------------ | ------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| **REST**     | `?u={customerId}&k={restKey}`         | Almost everything: `orders()`, `subscribers()`, `campaigns()`, `products()`, `transactionals()`, `reports()`, `coupons()`, `loyalty()`, `reviews()`, `mobilePush()`, plus `events().sendCustomApi()`. |
| **Tracking** | `?k={trackingKey}&api_key={restKey}`  | Most `events()` methods that represent on-site behavior: `sendCustom`, `viewHomepage`, `setEmail`, `viewProduct`, `addToCart`, `removeFromCart`, `addToWishlist`, `removeFromWishlist`, `initiateCheckout`, `search`, `serveJavascript`. |

If `trackingKey` is empty and you call a tracking-gateway method → `ValidationException` BEFORE any HTTP request. The library refuses to send.

## Modules — at a glance

Read the matching reference file before writing code that touches a module. Schemas are exact; do not guess field names or types.

| Module access               | What it does                                                              | Reference                              |
| --------------------------- | ------------------------------------------------------------------------- | -------------------------------------- |
| `client.orders()`           | Sync orders, retail orders, feed URLs, order status, ecommerce stats       | `references/modules/orders.md`         |
| `client.subscribers()`      | Add/remove subscribers (sync/async/bulk), tags, status, lists, evolution   | `references/modules/subscribers.md`    |
| `client.campaigns()`        | List, create, get email report, get latest campaign                       | `references/modules/campaigns.md`      |
| `client.products()`         | Create/update products, sync brands, sync categories                      | `references/modules/products.md`       |
| `client.transactionals()`   | Send email (sync/queued/bulk), send SMS                                   | `references/modules/transactionals.md` |
| `client.reports()`          | Audience, email/SMS/push campaigns + automation, forms reports             | `references/modules/reports.md`        |
| `client.events()`           | Behavioral tracking + custom events (REST or tracking gateway)             | `references/modules/events.md`         |
| `client.coupons()`          | Available coupons, save coupon                                            | `references/modules/coupons.md`        |
| `client.loyalty()`          | Loyalty info, manage points (`increase` / `decrease`)                     | `references/modules/loyalty.md`        |
| `client.reviews()`          | Order/product reviews, merchant reviews, Merchant Pro feed settings        | `references/modules/reviews.md`        |
| `client.mobilePush()`       | Set/remove mobile push token (`ios` / `android`)                          | `references/modules/mobile-push.md`    |

Plus, exposed directly on `Client` (delegate to `CredentialsClient`):

| Method                                  | Purpose                                                                  |
| --------------------------------------- | ------------------------------------------------------------------------ |
| `checkApiCredentials()`                 | Verify REST credentials (resolves to `boolean`)                          |
| `checkCredentials(trackingKey)`         | Verify tracking key (resolves to `boolean`)                              |
| `getCosts()`                            | Cost info                                                                |
| `getDeliveryLogs(payload)`              | Delivery logs by email + optional pagination/date range                  |
| `getEnteredAutomation(payload)`         | Entered automation by date                                               |
| `getRealtimeVisitors()`                 | Realtime visitors                                                        |
| `getReferralLink(email?)`               | Resolves to `string` (raw body), not object                              |
| `getSmsCredit()`                        | SMS credit info                                                          |
| `config()`                              | Returns immutable `Config` (`customerId`, `baseRestUrl()`, ...)          |

Schemas for all of these are in `references/modules/credentials-utilities.md`.

## Error handling — single canonical pattern

```ts
import {
  ValidationException,
  UnauthorizedException,
  CustomerNotFoundException,
  MethodNotAllowedException,
  ApiException,
} from '@themarketer/api-client';

try {
  const response = await client.orders().saveOrder(payload);
} catch (e) {
  if (e instanceof ValidationException) {
    // Local payload/config validation failed (code 400) — fix the payload, retrying won't help
  } else if (e instanceof UnauthorizedException) {
    // 401 — wrong/expired credentials
  } else if (e instanceof CustomerNotFoundException) {
    // 404 — wrong customer/account context
  } else if (e instanceof MethodNotAllowedException) {
    // 405 — endpoint/method mismatch
  } else if (e instanceof ApiException) {
    // Other non-2xx API errors (e.code = HTTP status) — often business validation from the server
  } else {
    // Native errors: SyntaxError (response body wasn't JSON) or a fetch rejection (timeout, DNS, TLS, connection)
    throw e;
  }
}
```

Check specific exceptions BEFORE `ApiException` (the generic mapped-error type — it carries `.code` = HTTP status). All five exception classes are exported from the package. There is no dedicated JSON exception: a non-JSON body throws a native `SyntaxError`, and transport failures reject from `fetch`. Full table in `references/errors.md`.

## Common pitfalls — check these before debugging anything else

1. **Calling a tracking-gateway event without `trackingKey`** → `ValidationException`. Symptom: works for `sendCustomApi` (REST) but blows up on `viewProduct`, `addToCart`, etc. Fix: set `trackingKey` in the `Client` config.
2. **Positional args to `Client`** → the config object is mandatory. The constructor takes ONE config object, never separate parameters.
3. **Forgetting `await`** — every module method is `async` and returns a `Promise`. Without `await`, exceptions surface as unhandled rejections and you read a `Promise` instead of data.
4. **`saveOrder` with empty `products`** → `ValidationException`. The list must have at least one item, and each item needs `product_id`, `price`, `quantity`, `variation_sku`.
5. **Wrong types in payload** — `total_value`, `price`, `shipping`, `tax`, `discount_value` are `number`; `number` (order) and `quantity` are `number`; `variation_sku` is a `string`. The Zod schema rejects mismatched types.
6. **`createProduct` requires exactly 2 items in `media_gallery`.** Not "up to 2", not "at least 2" — exactly 2 strings. `updateProduct` allows up to 2.
7. **Date formats**: most date filters expect `YYYY-MM-DD`. `campaigns().create()` `scheduling.send_at` expects `Y-m-d H:i` (datetime, with space and minutes — no seconds).
8. **`checkApiCredentials()` resolves to `boolean` on `Client`**, not an object. It's `true` only when the API responds with an empty JSON array `[]`. Use `CredentialsClient` directly if you need the raw decoded body.
9. **`getProductReviews()` resolves to a `string`, not an object.** Same for `getReferralLink()`. Don't `JSON.parse` blindly — these are raw bodies.
10. **Don't reuse one `did`/`remote_addr` across users.** Tracking-gateway events expect device-scoped values; reusing them collapses analytics.

## Reading order when the user asks something specific

1. Identify which module(s) the user's task touches (orders? events? subscribers?).
2. Read the relevant `references/modules/<module>.md` IN FULL before writing code.
3. If it's a framework question (NestJS module/DI, Nodemailer transport), read `references/integrations.md`.
4. If it's about errors or troubleshooting, read `references/errors.md`.
5. If a method or parameter the user mentions is NOT in the references, do not invent it — say so and point them to https://the-marketer.github.io/api-client-node/docs/intro or the GitHub source.

## Output discipline

- When writing example code, **use exact field names from the references** — `email_address` (not `email`) in orders, `email` (not `email_address`) in subscribers. They differ between modules and the Zod schema will reject mismatches.
- When the user asks "what's wrong with my payload", compare it field-by-field against the schema in the reference, including types and required/optional. Most bugs are one missing field or one wrong type.
- Prefer TypeScript: the package ships types (`ClientConfig`, `FeedType`, the report-type enums). Import report `type` enums (`EmailReportType`, `SmsPushReportType`, `FormsReportType`, `AudienceReportType`) when you need compile-time safety.
- Never claim the library does something not documented here. If unsure, say so.
