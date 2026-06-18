# Authentication

## Two gateways, two signing schemes

The library wraps two different APIs. They use different keys.

### REST (`ApiGateway`)

Every REST request gets two query parameters appended automatically:

- `u` = `customerId`
- `k` = `restKey`

Used by almost every module method (`orders()`, `subscribers()`, `campaigns()`, `products()`, `transactionals()`, `reports()`, `coupons()`, `loyalty()`, `reviews()`, `mobilePush()`, plus `events()->sendCustomApi()`).

### Tracking (`TrackingGateway`)

Tracking requests use:

- `k` = `trackingKey`
- `api_key` = `restKey`

Used by `events()` methods that represent on-site behavior: `sendCustom`, `viewHomepage`, `setEmail`, `viewProduct`, `addToCart`, `removeFromCart`, `addToWishlist`, `removeFromWishlist`, `initiateCheckout`, `search`, `serveJavascript`.

If `trackingKey` is empty when a tracking-gateway method is called, the request is rejected locally with `ValidationException` BEFORE any HTTP traffic.

## `Client` constructor — array config

The `Client` constructor takes ONE associative array. Not positional arguments. Not multiple arguments. ONE array.

| Key                | Type     | Default                    | Notes                                                    |
| ------------------ | -------- | -------------------------- | -------------------------------------------------------- |
| `customerId`       | `string` | `''`                       | Required for REST. Sent as `?u=`.                        |
| `restKey`          | `string` | `''`                       | Required for REST. Sent as `?k=` (REST) or `?api_key=` (tracking). |
| `trackingKey`      | `string` | `''`                       | Required only for tracking-gateway events.               |
| `restUrl`          | `string` | `https://t.themarketer.com`| REST base URL.                                           |
| `trackingUrl`      | `string` | `https://t.themarketer.com`| Tracking base URL.                                       |
| `maxRetryAttempts` | `int`    | `1`                        | HTTP retries in gateways for transient failures.         |

Base URL for REST is built as `{restUrl}/api/{apiVersion}/` (default `apiVersion` is `v1`). See `Config::baseRestUrl()` in `src/Common/Config.php`.

## Canonical initialization

```php
use TheMarketer\ApiClient\Client;

$client = new Client([
    'customerId'       => getenv('THEMARKETER_CUSTOMER_ID'),
    'restKey'          => getenv('THEMARKETER_REST_KEY'),
    'trackingKey'      => getenv('THEMARKETER_TRACKING_KEY'), // only if you use tracking events
    'maxRetryAttempts' => 1,
]);
```

## Validating credentials at startup

Two `bool` helpers on `Client`:

```php
$apiOk = $client->checkApiCredentials();          // REST
$trackingOk = $client->checkCredentials('YOUR_TRACKING_KEY'); // tracking
```

Both return `true` when the API responds with a body that decodes to an empty array `[]`. Anything else → `false`.

If you need the raw decoded JSON instead of a boolean, use `CredentialsClient` directly with a configured `ApiContext` (see package tests for patterns) — `Client` is a thin facade that flattens the response to bool.

## Security best practices

- Never hardcode credentials in source.
- Read from environment variables (`getenv`, `$_ENV`, `.env` via Dotenv).
- Never commit keys to Git.
- Don't log full `restKey`/`trackingKey` values; redact when logging request/response metadata.
- Rotate keys if they may have leaked; old keys yield `UnauthorizedException`.

## Common mistakes

- **Passing positional args** — `new Client('id', 'key')` will fail. The constructor accepts only an array.
- **Swapping `restKey` and `trackingKey`** — they are different secrets. Calls will fail with `UnauthorizedException` (REST) or `ValidationException` (tracking endpoints).
- **Hitting tracking endpoints with no `trackingKey`** — local validation rejects the request before it goes out.
- **Overriding `restUrl` / `trackingUrl` to a custom domain** — only do this if you have a documented staging/private host. The default `https://t.themarketer.com` covers both REST and tracking.
