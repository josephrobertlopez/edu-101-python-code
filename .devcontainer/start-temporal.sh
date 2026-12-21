#!/usr/bin/env bash
# Start the Temporal dev server in the BACKGROUND and wait until it is healthy.
#
# Why this exists: the original devcontainer ran `temporal server start-dev`
# in the foreground at the end of postCreateCommand. That command never
# returns, so the Codespace sat "stuck" on it, and when the earlier pip
# install failed the server never started at all and the forwarded UI port
# answered HTTP 502. Here the server is detached (setsid + nohup), the script
# polls until the gRPC port AND the UI both answer, and it exits non-zero with
# the log tail if they do not, so a failure is loud instead of a hung spinner.
#
# Idempotent: safe to run on every start; does nothing if already healthy.
# Overridable for testing: TEMPORAL_PORT, TEMPORAL_UI_PORT, TEMPORAL_DB, TEMPORAL_LOG.
set -u

PORT="${TEMPORAL_PORT:-7233}"
UI_PORT="${TEMPORAL_UI_PORT:-8080}"
DB="${TEMPORAL_DB:-$HOME/.temporal-dev.db}"
LOG="${TEMPORAL_LOG:-/tmp/temporal-dev.log}"
WAIT_SECONDS="${TEMPORAL_WAIT_SECONDS:-60}"

healthy() {
  temporal operator cluster health --address "localhost:${PORT}" >/dev/null 2>&1 &&
    curl -fsS -o /dev/null "http://localhost:${UI_PORT}/" 2>/dev/null
}

if healthy; then
  echo "Temporal already running (gRPC ${PORT}, UI ${UI_PORT})."
  exit 0
fi

export TEMPORAL_NOTIFY_ON_NEW_VERSION=false
setsid nohup temporal server start-dev \
  --ip 0.0.0.0 --port "${PORT}" --ui-port "${UI_PORT}" --db-filename "${DB}" \
  >"${LOG}" 2>&1 &
echo "Started Temporal (pid $!), log: ${LOG}"

for _ in $(seq 1 "${WAIT_SECONDS}"); do
  if healthy; then
    echo "Temporal is healthy: gRPC localhost:${PORT}, Web UI http://localhost:${UI_PORT}"
    exit 0
  fi
  sleep 1
done

echo "ERROR: Temporal not healthy after ${WAIT_SECONDS}s. Last log lines:" >&2
tail -n 20 "${LOG}" >&2
exit 1
