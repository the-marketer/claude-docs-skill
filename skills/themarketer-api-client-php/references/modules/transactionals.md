# Transactionals module

Send transactional emails (immediate or queued, single or bulk) and SMS. Uses the **REST gateway**.

```php
$transactionalsApi = $client->transactionals();
```

---

## `sendEmail(array $payload): array`

Sends a transactional email immediately.

| Field         | Type      | Required | Notes               |
| ------------- | --------- | -------- | ------------------- |
| `to`          | `string`  | yes      | Valid email         |
| `subject`     | `string`  | yes      |                     |
| `body`        | `string`  | yes      | HTML or plain text  |
| `from`        | `?string` | no       |                     |
| `reply_to`    | `?string` | no       | Valid email when set |
| `attachments` | `?array`  | no       | See below           |

```php
$transactionalsApi->sendEmail([
    'to'       => 'john@doe.com',
    'subject'  => 'Order confirmation',
    'body'     => '<p>Your order was received.</p>',
    'from'     => 'no-reply@shop.example',
    'reply_to' => 'support@shop.example',
]);
```

### Attachments

The Laravel mail transport (see `references/laravel.md`) maps each attachment to:

```php
['name' => '<filename>', 'content' => '<base64>']
```

When calling `sendEmail` directly, pass attachments in the same shape unless your environment documents otherwise.

---

## `sendEmailAsync(array $payload): array`

Same payload as `sendEmail`, but goes through the **queue** endpoint (`/transactional/queue-send-email`). Use when latency matters and immediate delivery isn't required.

```php
$transactionalsApi->sendEmailAsync([
    'to'      => 'john@doe.com',
    'subject' => 'Queued',
    'body'    => '<p>Later</p>',
]);
```

---

## `sendEmailsBulk(array $payload): array`

Sends multiple emails in one request.

| Field    | Type                       | Required | Notes                                       |
| -------- | -------------------------- | -------- | ------------------------------------------- |
| `emails` | `list<array>` (non-empty)  | yes      | Each item is a valid `sendEmail` payload    |

```php
$transactionalsApi->sendEmailsBulk([
    'emails' => [
        ['to' => 'a@example.com', 'subject' => 'S1', 'body' => 'B1'],
        ['to' => 'b@example.com', 'subject' => 'S2', 'body' => 'B2'],
    ],
]);
```

---

## `sendSms(string $to, string $content): array`

Sends a transactional SMS.

```php
$transactionalsApi->sendSms('+40123456789', 'Your order has been shipped.');
```

---

## Common pitfalls

- `sendEmailsBulk` requires the wrapping `'emails' => [...]` key — passing a bare list of email payloads at the top level fails validation.
- `sendEmail` allows HTML in `body`; the mail transport detects HTML automatically. For plain-text only, send plain text — the API does not expect a separate `text_body` field.
- For Laravel apps, prefer the bundled `themarketer` mail transport (see `references/laravel.md`) — it routes Symfony `Email` messages through `sendEmail` (single recipient) or `sendEmailsBulk` (multiple recipients) automatically.
