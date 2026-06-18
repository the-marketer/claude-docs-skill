# The Marketer API Client — Claude Skills

The official Claude skills for The Marketer's API clients. Two skills live in this repo:

- **`themarketer-api-client-php`** — for the PHP package [`themarketer/api-client`](https://github.com/the-marketer/api-client) (Composer, PHP 8.1+, Laravel).
- **`themarketer-api-client-node`** — for the Node.js/TypeScript package [`@themarketer/api-client`](https://github.com/the-marketer/api-client-node) (npm, Node 18+, NestJS + Nodemailer).

Both help Claude write correct, schema-aware code when integrating the package, each triggering automatically based on the language context (PHP vs Node/TypeScript).

## What they do

Teach Claude to:

- Generate correct code for all 11 modules: `orders()`, `subscribers()`, `campaigns()`, `products()`, `transactionals()`, `reports()`, `events()`, `coupons()`, `loyalty()`, `reviews()`, `mobilePush()`.
- Distinguish correctly between the **REST gateway** and **tracking gateway** — the single most common source of bugs in these libraries.
- Apply exact payload schemas: field names, types, required vs optional, enum values.
- Handle framework integration:
  - PHP — Laravel service provider, facade, and the `themarketer` mail transport.
  - Node — the NestJS `TheMarketerModule` and the Nodemailer transport.
- Catch errors with the right exception types in the right order.

When you ask Claude to do something with one of the packages — sync an order, send a tracking event, push subscribers in bulk, configure Laravel or NestJS — the matching skill loads automatically and Claude follows the documented schemas instead of guessing.

## Installation

All paths install the same plugin, which bundles **both** skills. Claude picks the right one per language.

### 1. Claude Code (recommended for developers)

The fastest way. From inside a Claude Code session:

```
/plugin marketplace add the-marketer/claude-docs-skill
/plugin install themarketer-api-client@themarketer-api-client
/reload-plugins
```

Verify it's loaded by asking: *"What skills are available?"* — both `themarketer-api-client-php` and `themarketer-api-client-node` should appear.

> **Note:** Claude loads the relevant skill automatically when it's relevant — you don't need to type a slash command.

### 2. Claude Desktop / Claude.ai web

For chat users who don't use Claude Code.

1. Download the `.skill` file you need from the latest [Release](../../releases):
   - `themarketer-api-client-php.skill` — PHP / Laravel
   - `themarketer-api-client-node.skill` — Node.js / TypeScript
2. In Claude → **Customize → Skills** → **+** → **Create skill**.
3. Upload the `.skill` file. Toggle it on. (You can upload both.)
4. Make sure **Code execution** is enabled in Settings → Capabilities (or, on Team/Enterprise, an org owner has enabled it under Organization settings → Skills).

### 3. Manual install (Claude Code, no plugin system)

If you prefer dropping files into the skills folder yourself:

```bash
# Personal — available across all your projects
mkdir -p ~/.claude/skills
git clone https://github.com/the-marketer/claude-docs-skill /tmp/tm-skill
cp -r /tmp/tm-skill/skills/themarketer-api-client-php ~/.claude/skills/
cp -r /tmp/tm-skill/skills/themarketer-api-client-node ~/.claude/skills/
rm -rf /tmp/tm-skill
```

Copy only the folder you need if you don't want both. For a single project, use `.claude/skills` inside the project instead of `~/.claude/skills`.

You can also unzip a `.skill` file directly:

```bash
mkdir -p ~/.claude/skills
unzip themarketer-api-client-node.skill -d ~/.claude/skills/
```

## Example prompts that trigger a skill

PHP:

- "Help me sync an order with `themarketer/api-client` from PHP."
- "Set up the Laravel mail transport for The Marketer."
- "What's the payload for `campaigns()->create` with type=email?"

Node / TypeScript:

- "Help me sync an order with `@themarketer/api-client` from Node."
- "Wire up the NestJS module for The Marketer."
- "I'm getting a `ValidationException` on `viewProduct` in TypeScript — what's wrong?"
- "Send transactional email through Nodemailer with The Marketer."

You don't need to mention the package name explicitly — the skills trigger on related phrasings too, and the language context selects PHP vs Node.

## Repo structure

```
claude-docs-skill/
├── .claude-plugin/
│   ├── marketplace.json              ← makes this repo a Claude Code marketplace
│   └── plugin.json                   ← plugin manifest (bundles both skills)
├── skills/
│   ├── themarketer-api-client-php/   ← PHP skill
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── authentication.md
│   │       ├── errors.md
│   │       ├── laravel.md
│   │       └── modules/*.md
│   └── themarketer-api-client-node/  ← Node/TypeScript skill
│       ├── SKILL.md
│       └── references/
│           ├── authentication.md
│           ├── errors.md
│           ├── integrations.md       ← NestJS + Nodemailer
│           └── modules/*.md
├── scripts/                          ← validation + packaging
├── justfile                          ← validate / package / build (all skills)
├── README.md
├── LICENSE
└── .github/workflows/
    ├── validate.yml                  ← validates every skill on PR/push
    └── release.yml                   ← auto-builds .skill files on tag
```

Each skill's `references/modules/` contains: `orders.md`, `subscribers.md`, `campaigns.md`, `products.md`, `transactionals.md`, `reports.md`, `events.md`, `coupons.md`, `loyalty.md`, `reviews.md`, `mobile-push.md`, `credentials-utilities.md`.

## Local development

```bash
just deps        # install Python deps for the scripts
just validate    # validate every skill
just package     # build a .skill for every skill into dist/
just build       # validate + package (full pre-release check)
```

Pass a skill name or path to target one: `just validate themarketer-api-client-node`, `just package themarketer-api-client-php`.

## Versioning

This project follows [SemVer](https://semver.org).

## Contributing

PRs are welcome. The skill content lives in `skills/<skill>/`. To suggest a fix:

1. Edit the relevant markdown file (usually under `references/modules/`).
2. Open a PR with a short description of what changed and why.
3. If you're adding a new method or payload field, link to the source of truth (the official docs or the GitHub source for the matching package).

## Related

- [The Marketer API Client (PHP package)](https://github.com/the-marketer/api-client)
- [The Marketer API Client (Node.js package)](https://github.com/the-marketer/api-client-node)
- [PHP client documentation](https://the-marketer.github.io/api-client/docs/intro)
- [Node client documentation](https://the-marketer.github.io/api-client-node/docs/intro)
- [The Marketer API reference (HTTP-level)](https://developers.themarketer.com/reference)
- [Claude Code skills documentation](https://code.claude.com/docs/en/skills)
- [Claude Code plugin marketplaces](https://code.claude.com/docs/en/plugin-marketplaces)

## License

MIT — see [LICENSE](./LICENSE).

These are the official Claude skills maintained by The Marketer for the [`themarketer/api-client`](https://github.com/the-marketer/api-client) (PHP) and [`@themarketer/api-client`](https://github.com/the-marketer/api-client-node) (Node.js) packages.
