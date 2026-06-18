# Credentials and utilities

These methods are exposed directly on `Client` and delegate internally to `CredentialsClient` (`src/api/credentialsClient.ts`). All are `async`. They use the **REST gateway**.

## Return types on `Client` vs raw API

- On **`Client`**, `checkApiCredentials()` and `checkCredentials()` resolve to **`boolean`**: `true` when the underlying response decodes to an **empty array** `[]` (treated as success), `false` otherwise.
- `getReferralLink()` resolves to a **`string`** (raw body, not JSON-decoded).
- Other helpers resolve to **`object`**.
- If you need the **decoded JSON** from the check endpoints (not a boolean), call the same methods on `CredentialsClient` with a configured `ApiContext` (see package tests for patterns).

---

## `checkApiCredentials(): Promise<boolean>`

Verifies REST API credentials. No input.

```ts
const ok = await client.checkApiCredentials();
```

---

## `checkCredentials(trackingKey): Promise<boolean>` — positional

Verifies credentials using a **tracking** key (sent in the JSON body).

- `trackingKey` (`string`, required)

```ts
const ok = await client.checkCredentials('YOUR_TRACKING_KEY');
```

---

## `getCosts(): Promise<object>`

Returns cost information. No input.

```ts
const result = await client.getCosts();
```

---

## `getDeliveryLogs(payload): Promise<object>` — payload object

Returns delivery logs.

| Field      | Type     | Required | Notes               |
| ---------- | -------- | -------- | ------------------- |
| `email`    | `string` | yes      | Valid email         |
| `per_page` | `number` | no       | between 1 and 100   |
| `page`     | `number` | no       | positive            |
| `start`    | `string` | no       | date                |
| `end`      | `string` | no       | date                |

```ts
const result = await client.getDeliveryLogs({ email: 'john@doe.com', per_page: 20, page: 1 });
```

---

## `getEnteredAutomation(payload): Promise<object>` — payload object

Returns entered automation data.

| Field     | Type     | Required | Notes             |
| --------- | -------- | -------- | ----------------- |
| `date`    | `string` | yes      | format `Y-m-d`    |
| `page`    | `number` | no       | positive          |
| `perPage` | `number` | no       | between 1 and 100 |

```ts
const result = await client.getEnteredAutomation({ date: '2026-01-31', page: 1, perPage: 20 });
```

---

## `getRealtimeVisitors(): Promise<object>`

Returns realtime visitors data. No input.

```ts
const result = await client.getRealtimeVisitors();
```

---

## `getReferralLink(email?): Promise<string>` — positional, resolves to `string`

Returns referral link content (raw body, not JSON-decoded).

- `email` (`string`, optional, valid email)

```ts
const result = await client.getReferralLink('john@doe.com');
```

---

## `getSmsCredit(): Promise<object>`

Returns SMS credit information. No input.

```ts
const result = await client.getSmsCredit();
```

---

## `config(): Config`

Returns the immutable `Config` (customer id, rest key, URLs, `baseRestUrl()`, tracking key, etc.). Synchronous.

```ts
const customerId = client.config().customerId;
const restBase = client.config().baseRestUrl();
```

---

## Common pitfalls

- `checkApiCredentials`/`checkCredentials` resolve to **`boolean`** on `Client`, not the raw body. For the body, drop to `CredentialsClient`.
- `getReferralLink` resolves to a **`string`** — don't `JSON.parse` it.
- `getEnteredAutomation` uses `perPage` (camelCase) while `getDeliveryLogs` uses `per_page` (snake_case). Match each method exactly.
- `config()` is synchronous (no `await`); every other method here is `async`.
