# Campaigns module

List campaigns, create new campaigns, fetch email reports, and load the latest campaign. All calls use the **REST gateway**. All methods are `async`.

```ts
const campaignsApi = client.campaigns();
```

---

## `list(payload?): Promise<object>` — payload object (optional)

Lists campaigns with optional filters. `POST /campaigns/list`. All keys optional strings; empty values are omitted from the body.

| Field        | Type     | Notes |
| ------------ | -------- | ----- |
| `filters`    | `string` | optional |
| `search`     | `string` | optional |
| `type`       | `string` | optional |
| `start_date` | `string` | optional |
| `page`       | `string` | optional |
| `limit`      | `string` | optional |

```ts
await campaignsApi.list();
await campaignsApi.list({ search: 'spring', type: 'email', page: '1', limit: '20' });
```

---

## `create(payload): Promise<object>` — payload object

Creates a campaign. Validated by nested schemas, then `POST /campaigns/create`.

Top-level fields (all required):

| Field        | Type     | Notes                                        |
| ------------ | -------- | -------------------------------------------- |
| `type`       | `string` | one of `sms`, `email`, `push`                |
| `mode`       | `string` | one of `ecommerce`, `regular`, `plaintext`   |
| `sender`     | `object` | see below                                    |
| `audience`   | `object` | see below                                    |
| `subject`    | `object` | see below                                    |
| `content`    | `object` | see below                                    |
| `scheduling` | `object` | see below                                    |
| `tracking`   | `object` | see below                                    |

- `sender`: `name` (`string`), `sender` (`string`, email), `reply_to` (`string`, email)
- `audience`: `audience_type` (`string`, currently `all`), `smart_sending` (`boolean`)
- `subject`: `name` (`string`), `subject_line` (`string`), `preview_text` (`string`)
- `content`: `html` (`string`, max length enforced)
- `scheduling`: `send_at` (`string`, datetime `Y-m-d H:i`), `use_optimal_time` (`number`, `0` or `1`), `optimize_for` (`string`, `opening` or `buying`)
- `tracking`: `utm_campaign` (`string`), `utm_medium` (`string`), `utm_source` (`string`)

```ts
await campaignsApi.create({
  type: 'email',
  mode: 'regular',
  sender: { name: 'Shop', sender: 'shop@example.com', reply_to: 'support@example.com' },
  audience: { audience_type: 'all', smart_sending: false },
  subject: { name: 'Spring', subject_line: 'Hello', preview_text: 'Preview' },
  content: { html: '<p>Hi</p>' },
  scheduling: { send_at: '2026-06-01 12:00', use_optimal_time: 0, optimize_for: 'opening' },
  tracking: { utm_campaign: 'spring-2026', utm_medium: 'email', utm_source: 'newsletter' },
});
```

---

## `getEmailReport(id): Promise<object>` — positional

Returns the email report for a campaign. `GET /campaigns/{id}/email/get-report`.

- `id` (`string`, required) — campaign identifier (embedded in the URL path)

```ts
await campaignsApi.getEmailReport('99');
```

---

## `getLatestCampaign(limit?): Promise<object>` — positional

Returns the latest campaign data. `GET /get-latest-campaign`.

- `limit` (`number`, optional) — when set, must be **positive**; sent as query param `limit`

```ts
await campaignsApi.getLatestCampaign();
await campaignsApi.getLatestCampaign(5);
```

---

## Common pitfalls in this module

- `create` requires all eight top-level objects; each nested object has its own required fields. A `ValidationException` usually means one nested field is missing.
- `scheduling.send_at` is datetime `Y-m-d H:i` (space, minutes, **no seconds**) — different from the `YYYY-MM-DD` dates elsewhere.
- `audience.smart_sending` is a `boolean`; `scheduling.use_optimal_time` is a `number` (`0`/`1`). Don't swap the conventions.
- `type` ∈ `sms|email|push`, `mode` ∈ `ecommerce|regular|plaintext`, `optimize_for` ∈ `opening|buying`. Other values fail validation.
- `list` keys are all **strings** (including `page`/`limit`), unlike numeric paginations elsewhere.
