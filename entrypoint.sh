#!/bin/sh
# Railway entrypoint for Halo: compose the R2DBC URL from the Postgres
# companion refs, derive the external URL from the live Railway
# domain, seed the super admin on first boot, then exec the upstream
# server exactly as the image's ENTRYPOINT does
# (java ${JVM_OPTS} -XX:SharedArchiveFile=application.jsa -jar application.jar).
set -e

: "${ADMIN_PASSWORD:?ADMIN_PASSWORD must be set (generated deploy-form field)}"
: "${DB_HOST:?DB_HOST (Postgres companion) is not set}"
: "${DB_PASS:?DB_PASS (Postgres companion) is not set}"

PORT="${PORT:-8090}"
export PORT

export SPRING_R2DBC_URL="r2dbc:pool:postgresql://${DB_HOST}:5432/halo"
export SPRING_R2DBC_PASSWORD="${DB_PASS}"

if [ -n "$RAILWAY_PUBLIC_DOMAIN" ]; then
  EXTERNAL_URL="https://${RAILWAY_PUBLIC_DOMAIN}"
else
  EXTERNAL_URL="http://localhost:${PORT}"
fi

mkdir -p /root/.halo2

# First-boot super-admin seeding. POST /system/setup is CSRF-exempt
# upstream and only acts while setup is required; once setup is
# complete it redirects to /console, so this loop is a no-op on every
# later boot. Runs in the background so JVM startup is never blocked.
# Username is "admin"; the password is the generated form field.
(
  i=0
  while [ "$i" -lt 90 ]; do
    i=$((i + 1))
    code=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${PORT}/system/setup" || echo 000)
    if [ "$code" = "200" ]; then
      echo "Halo setup required — seeding super admin 'admin'"
      curl -s -o /tmp/halo-setup.out -w 'setup POST -> %{http_code}\n' \
        -X POST "http://127.0.0.1:${PORT}/system/setup" \
        --data-urlencode "username=admin" \
        --data-urlencode "password=${ADMIN_PASSWORD}" \
        --data-urlencode "email=" \
        --data-urlencode "siteTitle=${SITE_TITLE:-Halo}" \
        --data-urlencode "language=en" \
        --data-urlencode "externalUrl=${EXTERNAL_URL}" || true
      break
    elif [ "$code" = "302" ]; then
      echo "Halo already set up — skipping admin seeding"
      break
    fi
    sleep 2
  done
) &

echo "Halo booting: port=${PORT} domain=${RAILWAY_PUBLIC_DOMAIN:-localhost} db_host=${DB_HOST}"

cd /application
exec java ${JVM_OPTS} -XX:SharedArchiveFile=application.jsa -jar application.jar \
  --server.port="${PORT}" \
  --halo.work-dir=/root/.halo2 \
  --halo.external-url="${EXTERNAL_URL}"
