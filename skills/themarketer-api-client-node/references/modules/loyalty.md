# Loyalty module

Read loyalty info and add/remove points. Uses the **REST gateway**. All methods are `async` and **positional**.

```ts
const loyaltyApi = client.loyalty();
```

---

## `getInfo(email): Promise<object>` — positional

Returns loyalty info for a subscriber.

- `email` (`string`, required, valid email)

```ts
await loyaltyApi.getInfo('john@doe.com');
```

---

## `managePoints(email, action, points): Promise<object>` — positional

Increases or decreases loyalty points.

| Arg      | Type     | Required | Notes                    |
| -------- | -------- | -------- | ------------------------ |
| `email`  | `string` | yes      | Valid email              |
| `action` | `string` | yes      | `increase` or `decrease` |
| `points` | `number` | yes      | Positive                 |

```ts
await loyaltyApi.managePoints('john@doe.com', 'increase', 100);
```

---

## Common pitfalls in this module

- `action` must be exactly `increase` or `decrease` — no other verbs.
- `points` is a positive `number`.
- Both methods are positional; there is no payload-object variant.
