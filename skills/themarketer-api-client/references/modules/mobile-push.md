# Mobile push module

Manage mobile push notification tokens. Uses the **REST gateway**.

```php
$mobilePushApi = $client->mobilePush();
```

---

## `setToken(string $email, string $token, string $type): array`

Registers a mobile push token for a user.

| Param    | Type     | Required | Notes                       |
| -------- | -------- | -------- | --------------------------- |
| `$email` | `string` | yes      | Valid email                 |
| `$token` | `string` | yes      | Device push token (FCM/APNS) |
| `$type`  | `string` | yes      | `ios` or `android`          |

```php
$mobilePushApi->setToken('john@doe.com', 'DEVICE_TOKEN', 'android');
```

---

## `removeToken(string $email, string $type): array`

Removes a mobile push token for a user/platform.

| Param    | Type     | Required | Notes              |
| -------- | -------- | -------- | ------------------ |
| `$email` | `string` | yes      | Valid email        |
| `$type`  | `string` | yes      | `ios` or `android` |

```php
$mobilePushApi->removeToken('john@doe.com', 'android');
```

---

## Common pitfalls

- `$type` accepts ONLY `ios` or `android`. Other values (`apns`, `fcm`, `huawei`, etc.) are rejected.
- The method name on the client is `mobilePush()` (camelCase) — not `mobile_push()` or `appPush()`. The docs page is sometimes referred to as "app-push" but the client method is `mobilePush()`.
- The library does not expose a "list tokens" or "send push" call here. Sending pushes is done via campaigns/automations on the platform, not through this module.
