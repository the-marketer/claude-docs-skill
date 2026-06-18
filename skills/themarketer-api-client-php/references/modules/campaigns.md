# Campaigns module

List campaigns, create new campaigns, fetch email reports, get latest campaign snapshot. Uses the **REST gateway**.

```php
$campaignsApi = $client->campaigns();
```

---

## `list(array $payload = []): array`

Lists campaigns with optional filters. Internally **POST** to `/campaigns/list` with a JSON body. All fields optional; empty values are omitted.

| Field        | Type      |
| ------------ | --------- |
| `filters`    | `?string` |
| `search`     | `?string` |
| `type`       | `?string` |
| `start_date` | `?string` |
| `page`       | `?string` |
| `limit`      | `?string` |

```php
$campaignsApi->list();

$campaignsApi->list([
    'search' => 'spring',
    'type'   => 'email',
    'page'   => '1',
    'limit'  => '20',
]);
```

Note: `page` and `limit` are typed `?string` here (despite being numeric concepts) — pass them as strings.

---

## `create(array $payload): array`

Creates a campaign. Validated by `CreateCampaign` and nested DTOs, then sent as JSON to `/campaigns/create`.

**Top-level fields** (all required):

| Field        | Type     | Notes                                       |
| ------------ | -------- | ------------------------------------------- |
| `type`       | `string` | one of `sms`, `email`, `push`               |
| `mode`       | `string` | one of `ecommerce`, `regular`, `plaintext`  |
| `sender`     | `array`  | see below                                   |
| `audience`   | `array`  | see below                                   |
| `subject`    | `array`  | see below                                   |
| `content`    | `array`  | see below                                   |
| `scheduling` | `array`  | see below                                   |
| `tracking`   | `array`  | see below                                   |

### `sender` (all required)

| Field      | Type     |
| ---------- | -------- |
| `name`     | `string` |
| `sender`   | `string` (email) |
| `reply_to` | `string` (email) |

### `audience` (all required)

| Field           | Type     | Notes                  |
| --------------- | -------- | ---------------------- |
| `audience_type` | `string` | currently `all`        |
| `smart_sending` | `bool`   |                        |

### `subject` (all required)

| Field          | Type     |
| -------------- | -------- |
| `name`         | `string` |
| `subject_line` | `string` |
| `preview_text` | `string` |

### `content` (all required)

| Field  | Type     | Notes                     |
| ------ | -------- | ------------------------- |
| `html` | `string` | HTML body (max length enforced in DTO) |

### `scheduling` (all required)

| Field              | Type     | Notes                                |
| ------------------ | -------- | ------------------------------------ |
| `send_at`          | `string` | datetime, format `Y-m-d H:i` (no seconds) |
| `use_optimal_time` | `int`    | `0` or `1`                           |
| `optimize_for`     | `string` | `opening` or `buying`                |

### `tracking` (all required)

| Field          | Type     |
| -------------- | -------- |
| `utm_campaign` | `string` |
| `utm_medium`   | `string` |
| `utm_source`   | `string` |

```php
$campaignsApi->create([
    'type' => 'email',
    'mode' => 'regular',
    'sender' => [
        'name'     => 'Shop',
        'sender'   => 'shop@example.com',
        'reply_to' => 'support@example.com',
    ],
    'audience' => [
        'audience_type' => 'all',
        'smart_sending' => false,
    ],
    'subject' => [
        'name'         => 'Spring',
        'subject_line' => 'Hello',
        'preview_text' => 'Preview',
    ],
    'content' => [
        'html' => '<p>Hi</p>',
    ],
    'scheduling' => [
        'send_at'          => '2026-06-01 12:00',
        'use_optimal_time' => 0,
        'optimize_for'     => 'opening',
    ],
    'tracking' => [
        'utm_campaign' => 'spring-2026',
        'utm_medium'   => 'email',
        'utm_source'   => 'newsletter',
    ],
]);
```

---

## `getEmailReport(string $id): array`

Returns the email report for a campaign. Internally **GET** `/campaigns/{id}/email/get-report` with REST auth query params.

- `$id` — campaign identifier (embedded in the URL path; ensure it's URL-safe).

```php
$campaignsApi->getEmailReport('99');
```

---

## `getLatestCampaign(?int $limit = null): array`

Returns the latest campaign data. Internally **GET** `/get-latest-campaign`.

- `$limit` — optional positive int, sent as `?limit=`.

```php
$campaignsApi->getLatestCampaign();
$campaignsApi->getLatestCampaign(5);
```

---

## Common pitfalls

- `send_at` is `Y-m-d H:i` — minutes precision, no seconds, NO `T` separator. `'2026-06-01 12:00'` works; `'2026-06-01T12:00:00'` does not.
- `use_optimal_time` must be `0` or `1` (int), not `false`/`true`.
- `optimize_for` accepts only `opening` or `buying`. Anything else → `ValidationException`.
- `type` accepts only `sms`, `email`, `push`. `mode` accepts only `ecommerce`, `regular`, `plaintext`.
- All 7 top-level objects (`sender`, `audience`, `subject`, `content`, `scheduling`, `tracking`) are required for `create` — the API does not allow drafts via this method.
