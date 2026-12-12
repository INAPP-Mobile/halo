# Deploy and Host

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/halo-3?utm_campaign=halo)

![Halo console](https://raw.githubusercontent.com/INAPP-Mobile/halo/main/assets/halo-screenshot.png)

Halo is the open-source CMS and website builder (40k+ GitHub stars) for blogs, documentation sites, portfolios, and company websites — a modern Vue console, themes, plugins, and Markdown editing. One click deploys it with PostgreSQL storage and a generated admin password.

## About Hosting

This template wraps the official upstream image (`halohub/halo` v2.27.4), pinned by digest, with a PostgreSQL 16 companion — upstream's production shape, instead of the embedded H2 file database the setup page itself warns against.

What gets deployed:

- **Halo** — the app service, image pinned by digest, volume at `/root/.halo2` for uploads, themes, plugins, and backups
- **PostgreSQL 16** — companion service with its own volume (all site content)
- **One generated form field** — the admin password (`ADMIN_PASSWORD`); database wiring is automatic
- **Seeded super admin** — on first boot the entrypoint creates the `admin` account through Halo's own setup endpoint, so the instance never sits on a public setup wizard anyone can claim
- **Boot-derived wiring** — Railway's injected `$PORT` is honored and the external URL is derived from `RAILWAY_PUBLIC_DOMAIN` on every boot, so permalinks and password-reset links match your domain

Open the public URL for your site; sign in at `/console` as `admin` with the generated password.

## Why Deploy

- **A real CMS** — posts, pages, categories, tags, menus, comments, attachments, and a theme/plugin ecosystem with a polished console.
- **Production storage** — PostgreSQL plus a persistent volume; no H2 file database.
- **Pinned and verified** — digest-pinned image, generated admin password, e2e-tested on the real one-click install path.
- **Your data, GPL-3.0** — full export from the console, no vendor lock-in.

## Common Use Cases

- **Personal blog or portfolio** — Markdown writing, themes, publishing.
- **Documentation or knowledge base** — pages, search, and menus out of the box.
- **Company website** — landing pages and announcements edited in the console.
- **Community site** — multi-author roles, comments, and plugins.

## Dependencies for

| Setting | Value |
| --- | --- |
| Runtime | Java 21 (Temurin JRE) + PostgreSQL 16 |
| Plan | Hobby or above; two services, two volumes, JVM heap capped at 768 MB |
| Port | Railway's injected `$PORT`, honored on every boot |
| Persistence | PostgreSQL volume (content) + app volume `/root/.halo2` (uploads/themes/plugins) |
| Healthcheck | Upstream's own `GET /actuator/health` (unauthenticated) |
| Upstream | `halo-dev/halo` v2.27.4, GPL-3.0 |

| Variable | Value | Notes |
| --- | --- | --- |
| `ADMIN_PASSWORD` | `${{secret(16)}}` | Password for the super admin `admin` at `/console`. Generated once — keep it safe. |
| `DB_HOST` / `DB_PASS` | `${{postgres.*}}` | Auto-wired from the companion over the private network. |
| `SITE_TITLE` | `Halo` | Optional; used when seeding on first boot, changeable in the console. |
| `JVM_OPTS` | `-Xms256m -Xmx768m` | Baked heap cap; raise on larger plans. |

Baked internals: database/user `halo`, R2DBC URL composed at boot, external URL derived from `RAILWAY_PUBLIC_DOMAIN`, timezone UTC.

### Deployment Dependencies

- Halo source code and v2.27.4 release notes (halo-dev/halo)
- Official container image and self-hosting documentation (halo.run)
- Railway volumes for PostgreSQL data and Halo uploads/themes/plugins
