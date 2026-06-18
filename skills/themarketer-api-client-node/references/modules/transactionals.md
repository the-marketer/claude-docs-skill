# Transactionals module

Send transactional email and SMS (and queued / bulk email). Uses the **REST gateway**. All methods are `async`.

```ts
const transactionalsApi = client.transactionals();
```

---

## `sendEmail(payload): Promise<object>` — payload object

Sends a transactional email (immediate).

| Field         | Type     | Required | Notes                       |
| ------------- | -------- | -------- | --------------------------- |
| `to`          | `string` | yes      | Valid email                 |
| `subject`     | `string` | yes      |                             |
| `body`        | `string` | yes      | HTML or text                |
| `from`        | `string` | no       |                             |
| `reply_to`    | `string` | no       | Valid email when present    |
| `attachments` | `array`  | no       |                             |

```ts
await transactionalsApi.sendEmail({
  to: 'john@doe.com',
  subject: 'Order confirmation',
  body: '<p>Your order was received.</p>',
  from: 'no-reply@shop.example',
  reply_to: 'support@shop.example',
});
```

---

## `sendEmailAsync(payload): Promise<object>` — payload object

Same payload shape as `sendEmail`, but uses the **queue** endpoint (`/transactional/queue-send-email`). Prefer this over wiring your own queue around `sendEmail`.

```ts
await transactionalsApi.sendEmailAsync({ to: 'john@doe.com', subject: 'Queued', body: '<p>Later</p>' });
```

---

## `sendEmailsBulk(payload): Promise<object>` — payload object

Sends multiple emails in one request.

- `emails` (`object[]`, required, non-empty) — each item is a valid `sendEmail` payload.

```ts
await transactionalsApi.sendEmailsBulk({
  emails: [
    { to: 'a@example.com', subject: 'S1', body: 'B1' },
    { to: 'b@example.com', subject: 'S2', body: 'B2' },
  ],
});
```

---

## `sendSms(to, content): Promise<object>` — positional

Sends a transactional SMS.

- `to` (`string`, required)
- `content` (`string`, required)

```ts
await transactionalsApi.sendSms('+40123456789', 'Your order has been shipped.');
```

---

## Common pitfalls in this module

- Email body field is `body` (not `html`/`text`). The Nodemailer transport maps `html`/`text` → `body` for you (see `references/integrations.md`); calling `sendEmail` directly, you must use `body`.
- `sendEmailsBulk` wraps the list in `{ emails: [...] }` — it is NOT a bare array (contrast with `subscribers().addSubscriberBulk`, which takes a bare array).
- `sendSms` is **positional** (`to`, `content`), not a payload object.
- `to` and `reply_to` are email-validated; bad addresses fail before the request.
