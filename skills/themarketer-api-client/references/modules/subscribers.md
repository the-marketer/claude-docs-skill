# Subscribers module

Manage subscriber lifecycle and audience data. Uses the **REST gateway**.

```php
$subscribersApi = $client->subscribers();
```

Note: this module uses `email` (not `email_address` like in `orders()`). Field names differ between modules — be careful.

---

## `addSubscriber(array $payload): array`

Adds or updates a subscriber via the **synchronous** endpoint (`/add_subscriber_sync`).

| Field        | Type      | Required | Notes |
| ------------ | --------- | -------- | ----- |
| `email`      | `string`  | yes      |       |
| `add_tags`   | `?string` | no       |       |
| `firstname`  | `?string` | no       |       |
| `lastname`   | `?string` | no       |       |
| `phone`      | `?string` | no       |       |
| `city`       | `?string` | no       |       |
| `country`    | `?string` | no       |       |
| `birthday`   | `?string` | no       |       |
| `channels`   | `?string` | no       |       |
| `attributes` | `?array`  | no       |       |

```php
$subscribersApi->addSubscriber([
    'email'     => 'john@doe.com',
    'firstname' => 'John',
    'lastname'  => 'Doe',
]);
```

---

## `addSubscriberAsync(array $payload): array`

Same payload shape as `addSubscriber`, but uses the **async** endpoint (`/add_subscriber`). Use when you don't need to block on the response.

```php
$subscribersApi->addSubscriberAsync(['email' => 'john@doe.com']);
```

---

## `addSubscriberBulk(array $subscribers): array`

Adds subscribers in bulk.

- `$subscribers` — `list<array>` where each item uses the `addSubscriber` field set.

```php
$subscribersApi->addSubscriberBulk([
    ['email' => 'john@doe.com'],
    ['email' => 'jane@doe.com', 'firstname' => 'Jane'],
]);
```

---

## `addSubscriberByPhone(string $phone, ?string $firstname = null, ?string $lastname = null): array`

Adds a subscriber by phone (no email).

```php
$subscribersApi->addSubscriberByPhone('+40123456789', 'John', 'Doe');
```

---

## `anonymizeEmail(string $email): array`

Anonymizes a subscriber email (GDPR-style erasure of PII while keeping aggregate data).

```php
$subscribersApi->anonymizeEmail('john@doe.com');
```

---

## `deleteSubscriber(array $payload): array`

Deletes a subscriber by `email` and/or `phone`. Must include at least one.

| Field   | Type      | Notes                        |
| ------- | --------- | ---------------------------- |
| `email` | `?string` | Valid email when present     |
| `phone` | `?string` |                              |

```php
$subscribersApi->deleteSubscriber(['email' => 'john@doe.com']);
```

---

## `listSubscribed(?string $dateFrom = null, ?string $dateTo = null): array`

Lists subscribed emails, optionally filtered by date range. The arguments are sent as `date_from` / `date_to` query params.

```php
$subscribersApi->listSubscribed('2026-01-01', '2026-01-31');
```

---

## `listUnsubscribed(?string $dateFrom = null, ?string $dateTo = null): array`

Lists unsubscribed emails. Same shape as `listSubscribed`.

```php
$subscribersApi->listUnsubscribed('2026-01-01', '2026-01-31');
```

---

## `removeSubscriber(string $email, ?string $channels = null): array`

Removes a subscriber, optionally restricted to specific channels.

```php
$subscribersApi->removeSubscriber('john@doe.com', 'email');
```

---

## `statusSubscriber(string $email): array`

Returns the subscription status for an email.

```php
$subscribersApi->statusSubscriber('john@doe.com');
```

---

## `subscribersEvolution(): array`

Returns subscribers evolution stats over time. No input.

```php
$subscribersApi->subscribersEvolution();
```

---

## `unsubscribedEmails(string $dateFrom, string $dateTo): array`

Returns unsubscribed emails in a **required** date range. Format: `YYYY-MM-DD`. Sent as `date_from` / `date_to`.

```php
$subscribersApi->unsubscribedEmails('2026-01-01', '2026-01-31');
```

Different from `listUnsubscribed` in that BOTH dates are required here.

---

## `updateTags(string $email, array $addTags = [], array $removeTags = [], ?int $overwriteExisting = null): array`

Updates subscriber tags.

- `$addTags` — `list<string|int>`, sent as `add_tags`
- `$removeTags` — `list<string|int>`, sent as `remove_tags`
- `$overwriteExisting` — `?int`, sent as `overwrite_existing`. Pass `1` to overwrite, leave `null`/omit otherwise.

```php
$subscribersApi->updateTags(
    'john@doe.com',
    [10, 12],     // add
    [5],          // remove
    1,            // overwrite existing
);
```

---

## Common pitfalls

- This module uses `email`, not `email_address`. Don't copy field names from `orders()`.
- `deleteSubscriber` requires at least one of `email` or `phone` — passing an empty payload triggers `ValidationException`.
- `listSubscribed` / `listUnsubscribed` accept optional dates; `unsubscribedEmails` requires both. Different methods, different rules.
- Tags are sent as `list<string|int>` — mixing `null` or other types in the array fails validation.
