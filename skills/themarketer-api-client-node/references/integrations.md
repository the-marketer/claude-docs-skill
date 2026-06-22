# Framework integrations

The package ships two optional integrations as subpath exports. Both are optional **peer dependencies** — install them only if you use them.

| Integration | Subpath import                       | Optional peer dependency        |
| ----------- | ------------------------------------ | ------------------------------- |
| NestJS      | `@themarketer/api-client/nestjs`     | `@nestjs/common`                |
| Nodemailer  | `@themarketer/api-client/nodemailer` | `nodemailer`                    |

---

## NestJS — `@themarketer/api-client/nestjs`

Registers a single shared `Client` as a **global** provider, injectable anywhere in the app. One shared `Client` singleton. `@nestjs/common` is already present in a NestJS app.

### Register the module (sync)

```ts
import { Module } from '@nestjs/common';
import { TheMarketerModule } from '@themarketer/api-client/nestjs';

@Module({
  imports: [
    TheMarketerModule.forRoot({
      customerId: process.env.THEMARKETER_CUSTOMER_ID!,
      restKey: process.env.THEMARKETER_REST_KEY!,
      trackingKey: process.env.THEMARKETER_TRACKING_KEY,
    }),
  ],
})
export class AppModule {}
```

The `forRoot` argument is the same `ClientConfig` object passed to `new Client(...)`.

### Async configuration (from `ConfigService`)

```ts
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TheMarketerModule } from '@themarketer/api-client/nestjs';

TheMarketerModule.forRootAsync({
  imports: [ConfigModule],
  inject: [ConfigService],
  useFactory: (config: ConfigService) => ({
    customerId: config.getOrThrow('THEMARKETER_CUSTOMER_ID'),
    restKey: config.getOrThrow('THEMARKETER_REST_KEY'),
  }),
});
```

### Inject the client

By class, or via the exported `THE_MARKETER_CLIENT` token:

```ts
import { Injectable, Inject } from '@nestjs/common';
import { Client } from '@themarketer/api-client';
import { THE_MARKETER_CLIENT } from '@themarketer/api-client/nestjs';

@Injectable()
export class NewsletterService {
  constructor(private readonly marketer: Client) {}
  // or: constructor(@Inject(THE_MARKETER_CLIENT) private readonly marketer: Client) {}

  subscribe(email: string) {
    return this.marketer.subscribers().addSubscriber({ email });
  }
}
```

---

## Nodemailer transport — `@themarketer/api-client/nodemailer`

Delivers mail through the transactional email API, so any Nodemailer-based code (including the NestJS Mailer module) can send via The Marketer. `nodemailer` is an optional peer dependency.

### Usage

```ts
import nodemailer from 'nodemailer';
import { Client } from '@themarketer/api-client';
import { createTheMarketerTransport } from '@themarketer/api-client/nodemailer';

const client = new Client({ customerId, restKey });
const transporter = nodemailer.createTransport(createTheMarketerTransport(client));

await transporter.sendMail({
  to: 'john@doe.com',
  from: 'shop@example.com',
  replyTo: 'help@example.com',
  subject: 'Welcome',
  html: '<h1>Hello!</h1>',
  attachments: [{ filename: 'guide.pdf', content: pdfBuffer }],
});
```

### Mapping

The transport maps a Nodemailer message onto `transactionals().sendEmail()`:

| Nodemailer field | API payload      | Notes                                          |
| ---------------- | ---------------- | ---------------------------------------------- |
| `to`             | `to`             | first address; `Name <email>` is unwrapped     |
| `subject`        | `subject`        |                                                |
| `html` / `text`  | `body`           | **HTML preferred** over plaintext              |
| `from`           | `from`           | omitted if absent                              |
| `replyTo`        | `reply_to`       | omitted if absent                              |
| `attachments[]`  | `attachments[]`  | content **base64-encoded**, with `content_type`|

### Behavior

- HTML body is preferred when available; falls back to text body otherwise.
- Attachments are base64-encoded before sending.
- A message with no recipient is rejected with an error.
- Delivery goes through `transactionals().sendEmail()` — this is the transactional channel, **not** a tracking channel. For behavioral events from a Node/NestJS app, use `client.events()` directly.

## Common pitfalls

- The transport always uses `transactionals()`. Behavioral tracking is separate (`events()`), and it needs `trackingKey`.
- NestJS module is **global** — register `forRoot`/`forRootAsync` once (typically in `AppModule`); don't re-register per feature module.
- Both integrations are optional peer deps. If you import a subpath without installing its peer (`@nestjs/common` or `nodemailer`), resolution fails — install the peer.
- The core package never reads the environment; in NestJS prefer `forRootAsync` + `ConfigService` over reading `process.env` inline.
