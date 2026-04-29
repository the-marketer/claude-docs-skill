# Reports module

Retrieve performance data for email, SMS, push, forms, and audience segments. Uses the **REST gateway**.

```php
$reportsApi = $client->reports();
```

All methods accept a `query` array. Dates use `YYYY-MM-DD`.

Common query fields shared by all reports:

| Field            | Type      | Required | Notes                                  |
| ---------------- | --------- | -------- | -------------------------------------- |
| `type`           | `string`  | yes      | Enum varies per report (see each method) |
| `start`          | `string`  | yes      | Date `YYYY-MM-DD`                      |
| `end`            | `string`  | yes      | Date `YYYY-MM-DD`                      |
| `previous_start` | `?string` | no       | For comparison ranges                  |
| `previous_end`   | `?string` | no       |                                        |

---

## `getAudience(array $query): array`

Allowed `type` values:

- `total-subscribed-emails`, `total-subscribed-sms`, `total-subscribed-push`, `total-subscribed-loyalty`
- `total-unsubscribed-emails`, `total-unsubscribed-sms`, `total-unsubscribed-push`, `total-unsubscribed-loyalty`
- `total-active-emails`, `total-inactive-emails`, `total-cleaned-emails`, `total-bounced-emails`
- `subscribed-emails`, `subscribed-sms`, `subscribed-push`, `subscribed-loyalty`

```php
$reportsApi->getAudience([
    'type'  => 'total-subscribed-emails',
    'start' => '2026-01-01',
    'end'   => '2026-01-31',
]);
```

---

## `getEmailCampaigns(array $query): array`

Allowed `type` values:

- `sent`, `open-rate`, `unique-open-rate`, `click-rate`, `unique-click-rate`
- `opens`, `unique-opens`, `clicks`, `unique-clicks`
- `transactions`, `revenue`, `conversion-rate`, `average-order-value`
- `unsubscribed`, `complaints`, `bounced`, `bounce-rate`, `complaint-rate`, `unsubscribe-rate`

```php
$reportsApi->getEmailCampaigns([
    'type'  => 'sent',
    'start' => '2026-01-01',
    'end'   => '2026-01-31',
]);
```

---

## `getEmailAutomation(array $query): array`

Same `type` enum and shape as `getEmailCampaigns`. Returns metrics scoped to automation flows instead of one-off campaigns.

---

## `getPushCampaigns(array $query): array`

Allowed `type` values:

- `sent`, `click-rate`, `unique-click-rate`, `clicks`, `unique-clicks`
- `transactions`, `revenue`, `conversion-rate`, `average-order-value`
- `unsubscribed`, `unsubscribed-rate`

```php
$reportsApi->getPushCampaigns([
    'type'  => 'sent',
    'start' => '2026-01-01',
    'end'   => '2026-01-31',
]);
```

---

## `getPushAutomation(array $query): array`

Same `type` enum and shape as `getPushCampaigns`.

---

## `getSmsCampaigns(array $query): array`

Same `type` enum as `getPushCampaigns` (SMS and push reports share enum values).

---

## `getSmsAutomation(array $query): array`

Same `type` enum and shape as `getSmsCampaigns` / `getPushCampaigns`.

---

## `getFormsPopups(array $query): array`

Allowed `type` values:

- `total-impressions`, `total-subscribed-users`, `total-subscribe-rate`
- `impressions`, `subscribed-users`, `subscribe-rate`

```php
$reportsApi->getFormsPopups([
    'type'  => 'impressions',
    'start' => '2026-01-01',
    'end'   => '2026-01-31',
]);
```

---

## `getFormsEmbedded(array $query): array`

Same `type` enum and shape as `getFormsPopups`.

---

## Common pitfalls

- `start` and `end` are required on every report method. Don't pass just `type`.
- Push and SMS reports share enum values; email reports use a different and slightly larger enum.
- Forms reports use a separate enum focused on impression/subscribe metrics — don't reuse email enum values there.
- `previous_start` / `previous_end` are optional and used by the API to provide period-over-period comparisons.
- All values in `type` are kebab-case. Snake_case (`total_subscribed_emails`) will fail validation.
