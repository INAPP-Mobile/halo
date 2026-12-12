# Halo

Halo is the open-source CMS and website builder (40k+ GitHub stars) for blogs, documentation sites, portfolios, and company websites — a modern Vue console, a theme and plugin ecosystem, Markdown editing, comments, and full data export, all on your own server.

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/halo-3?utm_campaign=halo)

![Halo console](assets/halo-screenshot.png)

*Screenshot: upstream Halo project (halo.run), copied with credit.*

## Deploy and Host

One click deploys two services from this repo:

- **Halo** — the official upstream image (`halohub/halo` v2.27.4), pinned by digest, with a volume at `/root/.halo2` for uploads, themes, plugins, and backups
- **PostgreSQL 16** — companion service with its own volume; all content lives here (upstream's production shape, not the embedded H2 file database)

The deploy form has **one generated field**: `ADMIN_PASSWORD`. On first boot the entrypoint seeds the super admin (username `admin`) through Halo's own setup endpoint, so the instance never sits on a public setup wizard. Open the public URL for your site, and `/console` to sign in as `admin` with the generated password.

Railway's injected `$PORT` is honored on every boot (never hardcoded), and the external URL Halo uses for permalinks and password-reset links is derived from `RAILWAY_PUBLIC_DOMAIN` on every boot, so attaching a custom domain later just works after a redeploy.

## Why Deploy

- **A real CMS, not a static toy** — posts, pages, categories, tags, menus, comments, attachments, and a plugin/theme market, with a polished console.
- **Production storage** — PostgreSQL for content plus a persistent volume for uploads and plugins; no H2 file database.
- **Pinned and verified** — digest-pinned image, generated admin password seeded on first boot (no public setup wizard to race), e2e-tested on the real one-click install path.
- **Your data, GPL-3.0** — export everything from the console; no vendor lock-in.

## Common Use Cases

- **Personal blog or portfolio** — write in Markdown, pick a theme, publish.
- **Documentation or knowledge base** — pages, search, and menus out of the box.
- **Company website** — landing pages and announcements your team edits in the console.
- **Community site** — multi-author roles, comments, and plugins for extra features.

## Configuration

| Variable | Value | Notes |
| --- | --- | --- |
| `ADMIN_PASSWORD` | `${{secret(16)}}` | Password for the super admin `admin` at `/console`. Generated once — keep it safe. |
| `DB_HOST` / `DB_PASS` | `${{postgres.*}}` | Auto-wired from the PostgreSQL companion over the private network. |
| `SITE_TITLE` | `Halo` | Optional. Site title used when the admin is seeded on first boot; change it later in the console. |
| `JVM_OPTS` | `-Xms256m -Xmx768m` | Baked heap cap. Raise it as a service variable on larger plans. |
| `TZ` | `UTC` | Baked (upstream image defaults to Asia/Shanghai). |

Baked internals: database/user `halo`, R2DBC URL composed at boot from the companion refs, `--server.port=$PORT` and `--halo.external-url` derived every boot, healthcheck `GET /actuator/health`.

Upstream also supports SMTP, object-storage attachments, and more from the console settings (Settings → System) — no extra variables needed.

### Deployment Dependencies

- Runtime: Java 21 (Temurin JRE) + PostgreSQL 16; two services, two volumes
- Plan: Hobby or above recommended (JVM heap capped at 768 MB)
- Upstream: `halo-dev/halo` v2.27.4, GPL-3.0 — https://www.halo.run
