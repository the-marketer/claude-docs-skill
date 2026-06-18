# Subscribers module

Manage subscriber lifecycle and audience data. Uses the **REST gateway**. All methods are `async`.

```ts
const subscribersApi = client.subscribers();
```

## Subscriber payload fields (shared)

`addSubscriber`, `addSubscriberAsync`, and each item of `addSubscriberBulk` share this shape:

| Field        | Type     | Required | Notes                |
| ------------ | -------- | -------- | -------------------- |
| `email`      | `string` | yes      | Valid email          |
| `add_tags`   | `string` | no       |                      |
| `firstname`  | `string` | no       |                      |
| `lastname`   | `string` | no       |                      |
| `phone`      | `string` | no       |                      |
| `city`       | `string` | no       |                      |
| `country`    | `string` | no       |                      |
| `birthday`   | `string` | no       |                      |
| `channels`   | `string` | no       |                      |
| `attributes` | `object` | no       |                      |

Note: this module uses `email` (not `email_address` as in `orders()`).

---

## `addSubscriber(payload): Promise<object>` — payload object

Adds or updates a subscriber via the **synchronous** endpoint (`/add_subscriber_sync`).

```ts
await subscribersApi.addSubscriber({ email: 'john@doe.com', firstname: 'John', lastname: 'Doe' });
```

## `addSubscriberAsync(payload): Promise<object>` — payload object

Same payload shape as `addSubscriber`, but uses the **async** path (`/add_subscriber`).

```ts
await subscribersApi.addSubscriberAsync({ email: 'john@doe.com' });
```

## `addSubscriberBulk(subscribers): Promise<object>` — array argument

Adds subscribers in bulk. The argument is an **array** of subscriber payloads (same fields as above).

```ts
await subscribersApi.addSubscriberBulk([
  { email: 'john@doe.com' },
  { email: 'jane@doe.com' },
]);
```

## `addSubscriberByPhone(phone, firstname?, lastname?): Promise<object>` — positional

| Arg         | Type     | Required |
| ----------- | -------- | -------- |
| `phone`     | `string` | yes      |
| `firstname` | `string` | no       |
| `lastname`  | `string` | no       |

```ts
await subscribersApi.addSubscriberByPhone('+40123456789', 'John', 'Doe');
```

## `anonymizeEmail(email): Promise<object>` — positional

```ts
await subscribersApi.anonymizeEmail('john@doe.com');
```

## `deleteSubscriber(payload): Promise<object>` — payload object

Deletes a subscriber by `email` and/or `phone`. Must include at least one of:

- `email` (`string`, optional, valid email when present)
- `phone` (`string`, optional)

```ts
await subscribersApi.deleteSubscriber({ email: 'john@doe.com' });
```

## `listSubscribed(dateFrom?, dateTo?): Promise<object>` — positional

Lists subscribed emails, optionally filtered by a date range. Args sent as `date_from` / `date_to`.

```ts
await subscribersApi.listSubscribed('2026-01-01', '2026-01-31');
```

## `listUnsubscribed(dateFrom?, dateTo?): Promise<object>` — positional

Lists unsubscribed emails, optionally filtered by a date range. Args sent as `date_from` / `date_to`.

```ts
await subscribersApi.listUnsubscribed('2026-01-01', '2026-01-31');
```

## `removeSubscriber(email, channels?): Promise<object>` — positional

- `email` (`string`, required)
- `channels` (`string`, optional)

```ts
await subscribersApi.removeSubscriber('john@doe.com', 'email');
```

## `statusSubscriber(email): Promise<object>` — positional

Gets subscriber status for an email.

```ts
await subscribersApi.statusSubscriber('john@doe.com');
```

## `subscribersEvolution(): Promise<object>`

Returns subscribers evolution stats. No input.

```ts
await subscribersApi.subscribersEvolution();
```

## `unsubscribedEmails(dateFrom, dateTo): Promise<object>` — positional

Gets unsubscribed emails in a **required** date range (`YYYY-MM-DD`). Args sent as `date_from` / `date_to`.

```ts
await subscribersApi.unsubscribedEmails('2026-01-01', '2026-01-31');
```

## `updateTags(email, addTags?, removeTags?, overwriteExisting?): Promise<object>` — positional

| Arg                 | Type                  | Default | Sent as              |
| ------------------- | --------------------- | ------- | -------------------- |
| `email`             | `string` (required)   | —       | `email`              |
| `addTags`           | `(string\|number)[]`  | `[]`    | `add_tags`           |
| `removeTags`        | `(string\|number)[]`  | `[]`    | `remove_tags`        |
| `overwriteExisting` | `number`              | `null`  | `overwrite_existing` |

```ts
await subscribersApi.updateTags('john@doe.com', [10, 12], [5], 1);
```

---

## Common pitfalls in this module

- Field name is `email`, **not** `email_address` (orders uses `email_address`).
- `addSubscriberBulk` takes a bare **array**, not `{ subscribers: [...] }`.
- `addSubscriber` (sync) and `addSubscriberAsync` (async) hit different endpoints with the same payload — pick based on whether you need an immediate result.
- `updateTags` is positional; tags are arrays of strings or numbers, not a comma-joined string.
- `deleteSubscriber` needs at least one of `email`/`phone`; an empty object fails validation.
