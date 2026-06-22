# Credentials and Utilities

Methods exposed **directly on `Client`** (not through a sub-module). They delegate to `CredentialsClient` (`src/Api/CredentialsClient.php`) internally. Uses the **REST gateway**.

## Return type note

- On `Client`, `checkApiCredentials()` and `checkCredentials($trackingKey)` return **`bool`** — `true` only when the API responds with a body that decodes to an empty array `[]`.
- `getReferralLink()` returns **`string`** (raw body), not `array`.
- All other methods return `array` (decoded JSON).
- If you need the raw decoded JSON from the check endpoints (not just bool), use `CredentialsClient` directly with a configured `ApiContext`. See package tests for patterns.

---

## `checkApiCredentials(): bool`

Verifies REST credentials.

```php
$ok = $client->checkApiCredentials();
```

---

## `checkCredentials(string $trackingKey): bool`

Verifies a tracking key (sent in the JSON body).

```php
$ok = $client->checkCredentials('YOUR_TRACKING_KEY');
```

---

## `getCosts(): array`

Returns cost information. No input.

```php
$client->getCosts();
```

---

## `getDeliveryLogs(array $payload): array`

Returns delivery logs.

| Field      | Type      | Required | Notes                          |
| ---------- | --------- | -------- | ------------------------------ |
| `email`    | `string`  | yes      | Valid email                    |
| `per_page` | `?int`    | no       | Between 1 and 100              |
| `page`     | `?int`    | no       | Positive                       |
| `start`    | `?string` | no       | Date `YYYY-MM-DD`              |
| `end`      | `?string` | no       | Date `YYYY-MM-DD`              |

```php
$client->getDeliveryLogs([
    'email'    => 'john@doe.com',
    'per_page' => 20,
    'page'     => 1,
]);
```

---

## `getEnteredAutomation(array $payload): array`

Returns entered-automation data for a date.

| Field     | Type      | Required | Notes                          |
| --------- | --------- | -------- | ------------------------------ |
| `date`    | `string`  | yes      | Format `Y-m-d`                 |
| `page`    | `?int`    | no       | Positive                       |
| `perPage` | `?int`    | no       | Between 1 and 100              |

```php
$client->getEnteredAutomation([
    'date'    => '2026-01-31',
    'page'    => 1,
    'perPage' => 20,
]);
```

Note: this method uses `perPage` (camelCase), unlike `getDeliveryLogs` which uses `per_page` (snake_case). Real inconsistency in the library — don't normalize.

---

## `getRealtimeVisitors(): array`

Returns realtime visitors data. No input.

```php
$client->getRealtimeVisitors();
```

---

## `getReferralLink(?string $email = null): string`

Returns referral link content. **Returns `string`** (raw body), not `array`.

```php
$body = $client->getReferralLink('john@doe.com');
$body = $client->getReferralLink(); // no email argument
```

---

## `getSmsCredit(): array`

Returns SMS credit information. No input.

```php
$client->getSmsCredit();
```

---

## `config(): Config`

Returns the immutable `Config` object built from the constructor array. Useful for inspecting the live configuration.

```php
$customerId = $client->config()->customerId();
$restBase   = $client->config()->baseRestUrl(); // {restUrl}/api/{apiVersion}/
```

---

## Common pitfalls

- `getDeliveryLogs` uses `per_page` (snake_case); `getEnteredAutomation` uses `perPage` (camelCase). Don't assume one convention applies across both.
- `checkApiCredentials` returning `false` does not mean the credentials are wrong in 100% of cases — it means the API didn't return an empty array. If you need the actual decoded JSON for diagnostics, drop down to `CredentialsClient`.
- `getReferralLink` returns a `string`. Don't `json_decode` without inspecting the body first.
- `config()` is read-only. To change configuration, build a new `Client`.
