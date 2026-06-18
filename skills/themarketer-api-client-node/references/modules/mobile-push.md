# Mobile push module

Manage mobile push notification tokens. Uses the **REST gateway**. Accessed via `client.mobilePush()`. All methods are `async` and **positional**.

```ts
const mobilePushApi = client.mobilePush();
```

---

## `setToken(email, token, type): Promise<object>` — positional

Sets a mobile push token.

| Arg     | Type     | Required | Notes              |
| ------- | -------- | -------- | ------------------ |
| `email` | `string` | yes      | Valid email        |
| `token` | `string` | yes      | Device push token  |
| `type`  | `string` | yes      | `ios` or `android` |

```ts
await mobilePushApi.setToken('john@doe.com', 'DEVICE_TOKEN', 'android');
```

---

## `removeToken(email, type): Promise<object>` — positional

Removes a mobile push token.

| Arg     | Type     | Required | Notes              |
| ------- | -------- | -------- | ------------------ |
| `email` | `string` | yes      | Valid email        |
| `type`  | `string` | yes      | `ios` or `android` |

```ts
await mobilePushApi.removeToken('john@doe.com', 'android');
```

---

## Common pitfalls in this module

- The accessor is `mobilePush()` (camelCase); the reports/docs sometimes call this area "app push" — same thing.
- `type` must be exactly `ios` or `android`.
- Both methods are positional; there is no payload-object form.
- `setToken` argument order is `(email, token, type)` — the token sits in the middle.
