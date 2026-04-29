# Coupons module

Fetch available coupons and save coupon-related payloads. Uses the **REST gateway**.

```php
$couponsApi = $client->coupons();
```

---

## `getAvailableCoupons(string $email): array`

Returns coupons available for an email.

```php
$couponsApi->getAvailableCoupons('john@doe.com');
```

---

## `save(array $payload): array`

Saves a coupon.

| Field             | Type      | Required | Notes                                |
| ----------------- | --------- | -------- | ------------------------------------ |
| `code`            | `string`  | yes      | Coupon code                          |
| `type`            | `string`  | yes      | Coupon type (e.g. `fixed`, `percent` — depends on backend config) |
| `value`           | `string`  | yes      | Yes, **string** — even for numeric values |
| `expiration_date` | `string`  | yes      | Date format                          |
| `email`           | `?string` | no       | Tie coupon to a specific subscriber  |

```php
$couponsApi->save([
    'code'            => 'WELCOME10',
    'type'            => 'fixed',
    'value'           => '10',
    'expiration_date' => '2026-12-31',
    'email'           => 'john@doe.com',
]);
```

---

## Common pitfalls

- `value` is `string`, not `float`/`int`. Use `'10'` not `10` or `10.0`.
- `expiration_date` is required and must be a valid date.
- Allowed `type` values are backend-configured — if `'fixed'` doesn't work in your environment, check the platform admin for supported types.
