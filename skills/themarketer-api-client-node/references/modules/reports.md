# Reports module

Retrieve performance data for email, SMS, push, forms, and audience. Uses the **REST gateway**. All methods are `async` and take a **query object** validated by the matching schema. Dates use `YYYY-MM-DD`.

```ts
const reportsApi = client.reports();
```

## Shared query shape

Every method takes:

| Field            | Type     | Required | Notes                                   |
| ---------------- | -------- | -------- | --------------------------------------- |
| `type`           | `string` | yes      | enum value from the matching report set |
| `start`          | `string` | yes      | date `YYYY-MM-DD`                        |
| `end`            | `string` | yes      | date `YYYY-MM-DD`                        |
| `previous_start` | `string` | no       | date                                    |
| `previous_end`   | `string` | no       | date                                    |

The `type` enums are exported from the package for compile-time safety: `EmailReportType`, `SmsPushReportType`, `FormsReportType`, `AudienceReportType` (plus `*Values` arrays for runtime checks).

```ts
import { EmailReportType } from '@themarketer/api-client';
```

---

## Audience — `getAudience(query)`

Uses the **audience** `type` set (`AudienceReportType`):

`total-subscribed-emails`, `total-subscribed-sms`, `total-subscribed-push`, `total-subscribed-loyalty`, `total-unsubscribed-emails`, `total-unsubscribed-sms`, `total-unsubscribed-push`, `total-unsubscribed-loyalty`, `total-active-emails`, `total-inactive-emails`, `total-cleaned-emails`, `total-bounced-emails`, `subscribed-emails`, `subscribed-sms`, `subscribed-push`, `subscribed-loyalty`.

```ts
await reportsApi.getAudience({ type: 'total-subscribed-emails', start: '2026-01-01', end: '2026-01-31' });
```

---

## Email — `getEmailCampaigns(query)`, `getEmailAutomation(query)`

Both share the **email** `type` set (`EmailReportType`):

`sent`, `open-rate`, `unique-open-rate`, `click-rate`, `unique-click-rate`, `opens`, `unique-opens`, `clicks`, `unique-clicks`, `transactions`, `revenue`, `conversion-rate`, `average-order-value`, `unsubscribed`, `complaints`, `bounced`, `bounce-rate`, `complaint-rate`, `unsubscribe-rate`.

```ts
await reportsApi.getEmailCampaigns({ type: 'sent', start: '2026-01-01', end: '2026-01-31' });
await reportsApi.getEmailAutomation({ type: 'open-rate', start: '2026-01-01', end: '2026-01-31' });
```

---

## Push — `getPushCampaigns(query)`, `getPushAutomation(query)`

And SMS — `getSmsCampaigns(query)`, `getSmsAutomation(query)`

All four share the **SMS/push** `type` set (`SmsPushReportType`):

`sent`, `click-rate`, `unique-click-rate`, `clicks`, `unique-clicks`, `transactions`, `revenue`, `conversion-rate`, `average-order-value`, `unsubscribed`, `unsubscribed-rate`.

```ts
await reportsApi.getPushCampaigns({ type: 'sent', start: '2026-01-01', end: '2026-01-31' });
await reportsApi.getSmsCampaigns({ type: 'sent', start: '2026-01-01', end: '2026-01-31' });
```

---

## Forms — `getFormsPopups(query)`, `getFormsEmbedded(query)`

Both share the **forms** `type` set (`FormsReportType`):

`total-impressions`, `total-subscribed-users`, `total-subscribe-rate`, `impressions`, `subscribed-users`, `subscribe-rate`.

```ts
await reportsApi.getFormsPopups({ type: 'impressions', start: '2026-01-01', end: '2026-01-31' });
await reportsApi.getFormsEmbedded({ type: 'impressions', start: '2026-01-01', end: '2026-01-31' });
```

---

## Common pitfalls in this module

- The four `type` sets are **not** interchangeable. An email `type` on `getPushCampaigns` (or vice-versa) fails validation. Use the matching enum.
- `Campaigns` and `Automation` variants of the same channel share the same `type` set — only the endpoint differs.
- `getSmsCampaigns`/`getSmsAutomation` use the **same** `type` values as push (`SmsPushReportType`).
- Dates are `YYYY-MM-DD`; `previous_start`/`previous_end` are optional and only meaningful together (period-over-period comparison).
