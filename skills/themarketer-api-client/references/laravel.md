# Laravel integration

The package ships with first-class Laravel support: auto-discovered service provider, env-driven config, a facade, and a custom mail transport.

## Service provider

`TheMarketer\ApiClient\Laravel\ApiClientServiceProvider` is auto-discovered via Composer's `extra.laravel.providers`. Standard Laravel projects don't need manual registration.

For non-standard setups, register it manually in your providers list:

```php
TheMarketer\ApiClient\Laravel\ApiClientServiceProvider::class,
```

## Environment variables

Set these in `.env`:

```dotenv
THEMARKETER_CUSTOMER_ID=YOUR_CUSTOMER_ID
THEMARKETER_REST_KEY=YOUR_REST_KEY
THEMARKETER_TRACKING_KEY=YOUR_TRACKING_KEY

# Optional
THEMARKETER_REST_URL=https://t.themarketer.com
THEMARKETER_TRACKING_URL=https://t.themarketer.com
THEMARKETER_MAX_RETRY_ATTEMPTS=1
```

## Publishing the package config (optional)

```bash
php artisan vendor:publish --tag=themarketer-api-client-config
```

This creates `config/themarketer-api-client.php` for project-level overrides.

## Resolving the client

The provider registers `TheMarketer\ApiClient\Client` as a **singleton**. Two equivalent ways to get the instance:

```php
use TheMarketer\ApiClient\Client;

$client = app(Client::class);
$ordersApi = $client->orders();
```

Or via the registered alias:

```php
$client = app('themarketer.api-client');
```

## Facade

```php
use TheMarketer\ApiClient\Laravel\Facades\TheMarketer;

$ordersApi = TheMarketer::orders();
$config    = TheMarketer::config();
```

## Mail transport

The provider registers a custom mail transport named `themarketer`, backed by `TheMarketerTransport`. It sends emails through `transactionals()` from this package.

Add a mailer entry in `config/mail.php`:

```php
'mailers' => [
    // ...
    'themarketer' => [
        'transport' => 'themarketer',
        'from'      => ['address' => env('MAIL_FROM_ADDRESS')],
        'reply_to'  => ['address' => env('MAIL_REPLY_TO_ADDRESS')],
    ],
],
```

Make it the default mailer:

```dotenv
MAIL_MAILER=themarketer
```

Or use it explicitly:

```php
use Illuminate\Support\Facades\Mail;

Mail::mailer('themarketer')->raw('Hello from Laravel', function ($message) {
    $message->to('user@example.com')->subject('Welcome');
});
```

### Transport behavior

- Supports Symfony/Laravel `Email` messages.
- Collects recipients from `to`, `cc`, and `bcc` (deduplicated).
- One recipient → routed to `sendEmail(...)`.
- Multiple recipients → routed to `sendEmailsBulk(['emails' => ...])`.
- HTML body is preferred when available; falls back to text body otherwise.
- Attachments are mapped to The Marketer format: `['name' => '<filename>', 'content' => '<base64>']`.

### Sender / reply-to fallback

If the outgoing message does not set `from` or `replyTo`, the transport uses values from the mailer config:

- `from` may be a string email or `['address' => '...']`.
- `reply_to` may be a string email or `['address' => '...']`.

## Constructor config shape (Laravel)

The Laravel config is passed directly to `new Client([...])` and supports the same keys as the standalone client:

| Key                | Type     | Default                    |
| ------------------ | -------- | -------------------------- |
| `customerId`       | `string` | required                   |
| `restKey`          | `string` | required                   |
| `trackingKey`      | `string` | optional, default empty    |
| `restUrl`          | `string` | `https://t.themarketer.com`|
| `trackingUrl`      | `string` | `https://t.themarketer.com`|
| `maxRetryAttempts` | `int`    | `1`                        |

## Common pitfalls

- The mail transport is named `themarketer` (lowercase). Don't confuse it with the facade alias `TheMarketer` (PascalCase).
- The transport always uses `transactionals()` — for behavioral events from a Laravel app, use `TheMarketer::events()` directly. The mail transport is NOT a tracking channel.
- The singleton is built once per request lifecycle. If you change env vars at runtime (which you shouldn't), you'll need to rebind the container or re-resolve manually.
- For Laravel queueing, prefer `transactionals()->sendEmailAsync()` over Laravel's queue + `sendEmail` — it's already the queue endpoint server-side.
