# Laravel integration

The package ships with first-class Laravel support: auto-discovered service provider, env-driven config, a facade, a custom mail transport, and on boot a merged `themarketer` entry under `config('mail.mailers')` so the mailer is ready without hand-editing `config/mail.php` (overridable there if you need custom keys).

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

For the bundled `themarketer` mailer defaults (sender / reply-to fallbacks), Laravel’s usual vars apply: `MAIL_FROM_ADDRESS` and `MAIL_REPLY_TO_ADDRESS` (see **Mail transport** below).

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

The provider wires mail in two steps:

1. **Transport driver** — when Laravel resolves `mail.manager`, the provider extends it with a transport named `themarketer`, implemented by `TheMarketerTransport`. Sending goes through `transactionals()` in this package.

2. **Mailer config** — on boot, the provider merges a `themarketer` entry into `config('mail.mailers')` (see `ApiClientServiceProvider::registerTheMarketerMailerConfig()` in the package). Defaults:

   - `transport` => `themarketer`
   - `from` => `['address' => env('MAIL_FROM_ADDRESS')]` — used only when the outgoing message does not set a sender
   - `reply_to` => `['address' => env('MAIL_REPLY_TO_ADDRESS')]` — same for reply-to

If you already define `mail.mailers.themarketer` in `config/mail.php`, the package merges **defaults first, then your array**, so **your keys override** the package defaults for overlapping keys.

You normally **do not** need to duplicate the mailer block in `config/mail.php`; add or edit it only when you want different options than those defaults.

Make it the default mailer in `.env`:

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

If the outgoing message does not set `from` or `replyTo`, the transport reads them from the resolved mailer config (including the defaults merged into `mail.mailers.themarketer` above):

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

- The mail transport and mailer key are named `themarketer` (lowercase). Don't confuse that with the facade class `TheMarketer` (PascalCase).
- The transport always uses `transactionals()` — for behavioral events from a Laravel app, use `TheMarketer::events()` directly. The mail transport is NOT a tracking channel.
- The singleton is built once per request lifecycle. If you change env vars at runtime (which you shouldn't), you'll need to rebind the container or re-resolve manually.
- For Laravel queueing, prefer `transactionals()->sendEmailAsync()` over Laravel's queue + `sendEmail` — it's already the queue endpoint server-side.
