# Errors and Troubleshooting

## Exception map

| HTTP status / situation                       | Exception class                                              |
| --------------------------------------------- | ------------------------------------------------------------ |
| Local payload or config validation failure    | `TheMarketer\ApiClient\Exception\ValidationException`        |
| `401` Unauthorized                            | `TheMarketer\ApiClient\Exception\UnauthorizedException`      |
| `404` Customer not found                      | `TheMarketer\ApiClient\Exception\CustomerNotFoundException`  |
| `405` Method not allowed                      | `TheMarketer\ApiClient\Exception\MethodNotAllowedException`  |
| Any other API error                           | `TheMarketer\ApiClient\Exception\ApiException`               |
| Response body could not be JSON-decoded       | `TheMarketer\ApiClient\Exception\JsonException`              |
| Transport (network/DNS/TLS/timeout)           | `GuzzleHttp\Exception\GuzzleException`                       |

## Pre-flight checks the gateways do BEFORE any HTTP request

- **`ApiGateway` (REST)**: `customerId` and `restKey` must be non-empty. Otherwise → `ValidationException`.
- **`TrackingGateway`**: `trackingKey` must be non-empty for any tracking endpoint. Otherwise → `ValidationException`.

This means you may see `ValidationException` even though "the request never went out" — the library is refusing to construct an unauthenticated request.

## Per-exception triage

### `ValidationException`

Raised before the HTTP request. Most common cause across all modules.

Typical causes:
- Missing required field in payload
- Wrong type (e.g. `price` as `string` where the schema requires `float`)
- Invalid email format on a field marked email-validated
- Invalid enum value (e.g. `type` outside the allowed set on `reports()` or `campaigns()->create`)
- Invalid date format
- Empty `trackingKey` while calling tracking-only flows
- `saveOrder` with an empty `products` list

Action: open the relevant `references/modules/<module>.md` and compare payload field-by-field. Don't retry — retrying with the same payload will fail identically.

### `UnauthorizedException` (401)

Typical causes:
- Wrong `customerId` / `restKey`
- Expired or revoked credentials
- `restKey` swapped with `trackingKey` (they are NOT interchangeable)

Action: run `$client->checkApiCredentials()`. If it returns `false`, the credentials are wrong.

### `CustomerNotFoundException` (404)

Typical causes:
- Invalid customer/account context (the `customerId` doesn't resolve to an account)
- Endpoint expects a `customerId` that doesn't exist for the given environment

### `MethodNotAllowedException` (405)

Typical causes:
- Endpoint/method mismatch — usually means the library was used in a way the API doesn't accept, or the URL was overridden incorrectly.

### `ApiException`

Generic mapped error for non-2xx responses that aren't 401/404/405.

Typical causes:
- Server-side business validation (e.g. an order number that already exists in a non-idempotent flow)
- Temporary upstream issues
- Rate limiting (read the response body for hints)

Action: log the message; consider a bounded retry only if the cause is transient. The library already retries `maxRetryAttempts` times at the HTTP layer.

### `JsonException`

The response body wasn't valid JSON. Usually transient (HTML error page from a load balancer, etc.). Retry once; if it persists, check the URL/credentials.

### `GuzzleHttp\Exception\GuzzleException`

Transport layer. Timeouts, DNS, TLS, connection refused. The retry logic in the gateways already covers some of these via `maxRetryAttempts`. Past that, treat as a real network outage.

## Catch order

Always catch specific exceptions BEFORE generic ones:

```php
try {
    $client->orders()->saveOrder($payload);
} catch (ValidationException $e) {
    // local — fix the payload
} catch (UnauthorizedException $e) {
    // 401
} catch (CustomerNotFoundException $e) {
    // 404
} catch (MethodNotAllowedException $e) {
    // 405
} catch (ApiException $e) {
    // any other API error
} catch (JsonException $e) {
    // body wasn't JSON
} catch (GuzzleException $e) {
    // network
}
```

Putting `ApiException` first would swallow nothing (it doesn't match the others), but the convention reads better when most-specific is on top.

## Fast troubleshooting checklist

1. Run `$client->checkApiCredentials()` — must return `true` before any business call.
2. For tracking flows, set `trackingKey` and call `$client->checkCredentials($trackingKey)`.
3. Reproduce with a minimal payload — strip optional fields, keep only required.
4. Compare payload against the module reference; pay attention to types and enum values.
5. Log `$e->getMessage()` and HTTP status from `ApiException` chain.
6. If the bug is "works for `sendCustomApi` but fails for `viewProduct`" → it's a missing `trackingKey`.

## Retry policy

`maxRetryAttempts` (default `1`) controls retries inside the gateway HTTP layer for transient failures. Setting it higher does NOT help with `ValidationException`, `UnauthorizedException`, `CustomerNotFoundException`, `MethodNotAllowedException`, or business `ApiException` — those are deterministic responses, not transient.
