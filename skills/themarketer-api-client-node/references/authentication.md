# Authentication

## Two gateways, two signing schemes

The library wraps two different APIs. They use different keys.

### REST (`ApiGateway`)

Every REST request gets two query parameters appended automatically:

- `u` = `customerId`
- `k` = `restKey`

Used by almost every module method (`orders()`, `subscribers()`, `campaigns()`, `products()`, `transactionals()`, `reports()`, `coupons()`, `loyalty()`, `reviews()`, `mobilePush()`, plus `events().sendCustomApi()`).

### Tracking (`TrackingGateway`)

Tracking requests use:

- `k` = `trackingKey`
- `api_key` = `restKey`

Used by `events()` methods that represent on-site behavior: `sendCustom`, `viewHomepage`, `setEmail`, `viewProduct`, `addToCart`, `removeFromCart`, `addToWishlist`, `removeFromWishlist`, `initiateCheckout`, `search`, `serveJavascript`.

If `trackingKey` is empty when a tracking-gateway method is called, the request is rejected locally with `ValidationException` BEFORE any HTTP traffic.

## `Client` constructor — config object

The `Client` constructor takes ONE config object (`ClientConfig`). Not positional arguments. Not multiple arguments. ONE object.

| Key                | Type     | Default                     | Notes                                                    |
| ------------------ | -------- | --------------------------- | -------------------------------------------------------- |
| `customerId`       | `string` | `''`                        | Required for REST. Sent as `?u=`.                        |
| `restKey`          | `string` | `''`                        | Required for REST. Sent as `?k=` (REST) or `?api_key=` (tracking). |
| `trackingKey`      | `string` | `''`                        | Required only for tracking-gateway events.               |
| `restUrl`          | `string` | `https://t.themarketer.com` | REST base URL.                                           |
| `trackingUrl`      | `string` | `https://t.themarketer.com` | Tracking base URL.                                       |
| `maxRetryAttempts` | `number` | `1`                         | HTTP retries in gateways for transient failures.         |

Base URL for REST is built as `{restUrl}/api/{apiVersion}/` (default `apiVersion` is `v1`). See `Config.baseRestUrl()` in `src/common/config.ts`.

`ClientConfig` is an exported type — import it for typed config objects.

## Canonical initialization

```ts
import { Client } from '@themarketer/api-client';

const client = new Client({
  customerId: process.env.THEMARKETER_CUSTOMER_ID,
  restKey: process.env.THEMARKETER_REST_KEY,
  trackingKey: process.env.THEMARKETER_TRACKING_KEY, // only if you use tracking events
  maxRetryAttempts: 1,
});
```

## From environment variables

The client never reads `process.env` on its own — you read it and pass the values in. Keep credentials out of source by storing them in a `.env` file and loading it with [`dotenv`](https://www.npmjs.com/package/dotenv):

```bash
npm install dotenv
```

```bash
# .env
THEMARKETER_CUSTOMER_ID=your_customer_id
THEMARKETER_REST_KEY=your_rest_key
THEMARKETER_TRACKING_KEY=your_tracking_key
```

```ts
import 'dotenv/config'; // loads .env into process.env (works on any Node version)
import { Client } from '@themarketer/api-client';

const client = new Client({
  customerId: process.env.THEMARKETER_CUSTOMER_ID,
  restKey: process.env.THEMARKETER_REST_KEY,
  trackingKey: process.env.THEMARKETER_TRACKING_KEY,
});
```

`import 'dotenv/config'` must run **before** you read `process.env`. On Node 20.6+ you can use the built-in `node --env-file=.env` instead of `dotenv`. Add `.env` to `.gitignore` so secrets are never committed.

## Validating credentials at startup

Two `boolean` helpers on `Client`:

```ts
const apiOk = await client.checkApiCredentials();              // REST
const trackingOk = await client.checkCredentials('YOUR_TRACKING_KEY'); // tracking
```

Both resolve to `true` when the API responds with a body that decodes to an empty array `[]`. Anything else → `false`.

If you need the raw decoded JSON instead of a boolean, use `CredentialsClient` directly with a configured `ApiContext` (see package tests for patterns) — `Client` is a thin facade that flattens the response to a boolean.

## Security best practices

- Never hardcode credentials in source.
- Read from `process.env`; load a `.env` with `dotenv` (or `--env-file`).
- Never commit keys to Git (add `.env` to `.gitignore`).
- Don't log full `restKey`/`trackingKey` values; redact when logging request/response metadata.
- Rotate keys if they may have leaked; old keys yield `UnauthorizedException`.

## Common mistakes

- **Passing positional args** — `new Client('id', 'key')` will not work. The constructor accepts only a config object.
- **Swapping `restKey` and `trackingKey`** — they are different secrets. Calls will fail with `UnauthorizedException` (REST) or `ValidationException` (tracking endpoints).
- **Hitting tracking endpoints with no `trackingKey`** — local validation rejects the request before it goes out.
- **Overriding `restUrl` / `trackingUrl` to a custom domain** — only do this if you have a documented staging/private host. The default `https://t.themarketer.com` covers both REST and tracking.
