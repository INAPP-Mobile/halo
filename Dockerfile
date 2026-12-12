# Halo — Railway wrapper
#
# Upstream: halo-dev/halo v2.27.4 (GPL-3.0), 40k+ stars. Open-source
# CMS / blog / website builder with a Vue console, themes and plugins.
# The template ships two services from this repo: the Halo app and a
# PostgreSQL 16 companion (see postgres/Dockerfile) — upstream's
# production shape, instead of the embedded H2 file database the
# setup page itself warns against.
#
# Pin: manifest-list digest for the 2.27.4 tag (amd64 image
# sha256:9ffd3850fc827ad06d1414b7bc2b82ed054148cba2da32880446a6899f940a49,
# arm64 sha256:44d70431973a13f5243292d8e958003bffcc31c75fe1f4b74506539cb0ea8142).
# Digest-only FROM (no tag): Railpack fails to detect a Dockerfile whose
# FROM carries both a tag and a digest, so the digest-only form is
# required for redeploys to keep building (proven 2026-11-05, TimeTagger).
#
# PORT: Halo defaults to 8090 (application.yaml server.port). The
# entrypoint passes --server.port=$PORT on every boot, so Railway's
# injected PORT is honored and never hardcoded.
#
# Public URL: --halo.external-url is derived from the live
# RAILWAY_PUBLIC_DOMAIN in the entrypoint on every boot (the
# Spliit/Grist lesson — the first boot may run before any domain
# attaches, and deriving every boot picks it up later). Halo uses the
# external URL for permalinks and password-reset links.
#
# Database: DB_HOST / DB_PASS arrive as single-ref companion variables
# (${{postgres.RAILWAY_PRIVATE_DOMAIN}} /
# ${{postgres.POSTGRES_PASSWORD}}); the entrypoint composes the R2DBC
# URL in shell with the baked user/db — never several ${{...}} refs
# inside one variable value (Spliit/Huginn pattern;
# ${{postgres.DATABASE_URL}} resolves EMPTY for image-wrapped
# companions, proven 2026-11-21, Huginn).
#
# Admin seeding: ADMIN_PASSWORD comes from the generated deploy-form
# field (${{secret(16)}}). On first boot the entrypoint polls the
# CSRF-exempt POST /system/setup endpoint and creates the super admin
# "admin" with that password, so the instance is never left sitting on
# a public setup wizard anyone can claim. Seeding is a no-op once
# setup is complete (the endpoint redirects to /console).
#
# Persistence: uploads, themes, plugins and backups live in
# /root/.halo2 (HALO_WORK_DIR, the upstream default); content lives in
# PostgreSQL. The image runs as root, so Railway's root-owned volume
# is writable as-is.
#
# Healthcheck is "/actuator/health" — anonymous-accessible upstream
# (role-template-anonymous) and 200 before and after setup, unlike "/"
# which redirects to the setup page / theme. No Docker HEALTHCHECK:
# Railway's external healthcheckPath is the probe.
#
# curl is added for the entrypoint's admin seeder (the Temurin JRE
# base ships no HTTP client). TZ is reset to UTC — upstream bakes
# Asia/Shanghai into the image.

# Halo v2.27.4
FROM docker.io/halohub/halo@sha256:63b78f87b8cd4a4354f0a0bccd0f2e893b3f5a1adafb6ddcb8fb0528bd39d20c

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/halo"

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

ENV TZ=UTC \
    HALO_WORK_DIR=/root/.halo2 \
    SPRING_R2DBC_USERNAME=halo \
    SPRING_SQL_INIT_PLATFORM=postgresql \
    JVM_OPTS="-Xms256m -Xmx768m"

COPY entrypoint.sh /railway-entrypoint.sh
RUN chmod +x /railway-entrypoint.sh

EXPOSE 8090

ENTRYPOINT ["/railway-entrypoint.sh"]
