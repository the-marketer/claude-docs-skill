# Errors and Troubleshooting

## Exception map

| HTTP status / situation                       | Exception class                                  |
| --------------------------------------------- | ------------------------------------------------ |
| Local payload or config validation failure    | `ValidationException` (code `400`)               |
| `401` Unauthorized                            | `UnauthorizedException`                           |
| `404` Customer not found                      | `CustomerNotFoundException`                       |
| `405` Method not allowed                      | `MethodNotAllowedException`                       |
| Any other non-2xx API error                   | `ApiException` (`.code` = HTTP status)            |
| Response body could not be JSON-parsed        | native `SyntaxError` (from `JSON.parse`)          |
| Transport (network/DNS/TLS/timeout)           | `fetch` rejection (native `TypeError`/`Error`)    |

All five typed exceptions are exported from the package root:

```ts
import {
  ValidationException,
  UnauthorizedException,
  CustomerNotFoundException,
  MethodNotAllowedException,
  ApiException,
} from '@themarketer/api-client';
```

`ApiException` and `ValidationException` both carry a numeric `.code` (`ValidationException` defaults to `400`; `ApiException` carries the actual HTTP status, e.g. `403`, `422`, `500`).

## Pre-flight checks the gateways do BEFORE any HTTP request

- **`ApiGateway` (REST)**: `customerId` and `restKey` must be non-empty. Otherwise → `ValidationException`.
- **`TrackingGateway`**: `trackingKey` must be non-empty for any tracking endpoint. Otherwise → `ValidationException`.

This means you may see `ValidationException` even though "the request never went out" — the library is refusing to construct an unauthenticated request.

## Per-exception triage

### `ValidationException`

Raised before the HTTP request (payload is validated with Zod). Most common cause across all modules.

Typical causes:
- Missing required field in payload
- Wrong type (e.g. `price` as a `string` where the schema requires `number`)
- Invalid email format on a field marked email-validated
- Invalid enum value (e.g. `type` outside the allowed set on `reports()` or `campaigns().create`)
- Invalid date format
- Empty `trackingKey` while calling tracking-only flows
- `saveOrder` with an empty `products` list

Action: open the relevant `references/modules/<module>.md` and compare payload field-by-field. Don't retry — retrying with the same payload will fail identically.

### `UnauthorizedException` (401)

Typical causes:
- Wrong `customerId` / `restKey`
- Expired or revoked credentials
- `restKey` swapped with `trackingKey` (they are NOT interchangeable)

Action: run `await client.checkApiCredentials()`. If it returns `false`, the credentials are wrong.

### `CustomerNotFoundException` (404)

Typical causes:
- Invalid customer/account context (the `customerId` doesn't resolve to an account)
- Endpoint expects a `customerId` that doesn't exist for the given environment

### `MethodNotAllowedException` (405)

Typical causes:
- Endpoint/method mismatch — usually means the library was used in a way the API doesn't accept, or the URL was overridden incorrectly.

### `ApiException`

Generic mapped error for non-2xx responses that aren't 401/404/405. Read `e.code` for the HTTP status and `e.message` for the server message (extracted from the response body's `message` field when present).

Typical causes:
- Server-side business validation (e.g. an order number that already exists in a non-idempotent flow)
- Temporary upstream issues
- Rate limiting (read the message for hints)

Action: log `e.code` + `e.message`; consider a bounded retry only if the cause is transient. The library already retries `maxRetryAttempts` times at the HTTP layer.

### Native `SyntaxError` (non-JSON body)

The response body wasn't valid JSON and `JSON.parse` threw. Usually transient (an HTML error page from a load balancer, etc.). Retry once; if it persists, check the URL/credentials. This is NOT a typed package exception.

### `fetch` rejection (transport layer)

Timeouts, DNS, TLS, connection refused — the underlying `fetch` promise rejects. The retry logic in the gateways already covers some of these via `maxRetryAttempts`. Past that, treat as a real network outage. These are native rejections, not package exceptions.

## Catch order

`instanceof` checks must test specific exceptions BEFORE the generic `ApiException`:

```ts
try {
  await client.orders().saveOrder(payload);
} catch (e) {
  if (e instanceof ValidationException) {
    // local — fix the payload
  } else if (e instanceof UnauthorizedException) {
    // 401
  } else if (e instanceof CustomerNotFoundException) {
    // 404
  } else if (e instanceof MethodNotAllowedException) {
    // 405
  } else if (e instanceof ApiException) {
    // any other API error (e.code = status)
  } else {
    // native SyntaxError (non-JSON body) or fetch rejection (network)
    throw e;
  }
}
```

`UnauthorizedException`, `CustomerNotFoundException`, and `MethodNotAllowedException` do NOT extend `ApiException`, so order is not strictly load-bearing for them — but keeping most-specific first reads clearly and is required once you add subclasses.

## Fast troubleshooting checklist

1. Run `await client.checkApiCredentials()` — must return `true` before any business call.
2. For tracking flows, set `trackingKey` and call `await client.checkCredentials(trackingKey)`.
3. Confirm every call is `await`-ed — a missing `await` hides both data and errors.
4. Reproduce with a minimal payload — strip optional fields, keep only required.
5. Compare payload against the module reference; pay attention to types and enum values.
6. Log `e.code` and `e.message` from the `ApiException`.
7. If the bug is "works for `sendCustomApi` but fails for `viewProduct`" → it's a missing `trackingKey`.

## Retry policy

`maxRetryAttempts` (default `1`) controls retries inside the gateway HTTP layer for transient failures. Setting it higher does NOT help with `ValidationException`, `UnauthorizedException`, `CustomerNotFoundException`, `MethodNotAllowedException`, or business `ApiException` — those are deterministic responses, not transient.
