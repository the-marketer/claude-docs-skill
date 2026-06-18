# Coupons module

Fetch available coupons and save coupon payloads. Uses the **REST gateway**. All methods are `async`.

```ts
const couponsApi = client.coupons();
```

---

## `getAvailableCoupons(email): Promise<object>` — positional

Returns available coupons for an email.

- `email` (`string`, required, valid email)

```ts
await couponsApi.getAvailableCoupons('john@doe.com');
```

---

## `save(payload): Promise<object>` — payload object

Saves a coupon payload.

| Field             | Type     | Required | Notes            |
| ----------------- | -------- | -------- | ---------------- |
| `code`            | `string` | yes      |                  |
| `type`            | `string` | yes      |                  |
| `value`           | `string` | yes      | string, not number |
| `expiration_date` | `string` | yes      | date             |
| `email`           | `string` | no       |                  |

```ts
await couponsApi.save({
  code: 'WELCOME10',
  type: 'fixed',
  value: '10',
  expiration_date: '2026-12-31',
  email: 'john@doe.com',
});
```

---

## Common pitfalls in this module

- `value` is a **`string`**, not a number.
- The method is `save` (not `saveCoupon`).
- `getAvailableCoupons` is positional (an email string); `save` takes a payload object.
