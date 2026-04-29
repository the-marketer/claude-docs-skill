# Loyalty module

Read loyalty info and add/remove points. Uses the **REST gateway**.

```php
$loyaltyApi = $client->loyalty();
```

---

## `getInfo(string $email): array`

Returns loyalty info for a subscriber by email.

```php
$loyaltyApi->getInfo('john@doe.com');
```

---

## `managePoints(string $email, string $action, int $points): array`

Increases or decreases loyalty points.

| Param     | Type     | Required | Notes                       |
| --------- | -------- | -------- | --------------------------- |
| `$email`  | `string` | yes      | Valid email                 |
| `$action` | `string` | yes      | `increase` or `decrease`    |
| `$points` | `int`    | yes      | Positive integer            |

```php
$loyaltyApi->managePoints('john@doe.com', 'increase', 100);
$loyaltyApi->managePoints('john@doe.com', 'decrease', 25);
```

---

## Common pitfalls

- `$action` accepts ONLY `increase` or `decrease`. Anything else (`add`, `subtract`, `+`, `-`) fails validation.
- `$points` must be a positive int. To "subtract", call with `decrease` and a positive number — don't pass a negative.
- The library does not expose a "set to absolute value" operation. Use `getInfo` first to compute the delta, then call `managePoints`.
