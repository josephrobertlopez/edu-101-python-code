#!/usr/bin/env bash
# Executes spec/quickstart.feature. Exit 0 = both scenarios green; any
# failure prints "RED: <step>" and exits non-zero.
#
# Safe to run next to a personal setup: it uses its own compose project name
# and its own host ports, and its cleanup only stops THIS project's containers
# (`docker compose stop`, never `down`, never a global prune). Your workflow
# history volume is left alone.
#
# Env overrides: SMOKE_PROJECT, TEMPORAL_PORT, TEMPORAL_UI_PORT, SERVICE_PORT.
set -u

export COMPOSE_PROJECT_NAME="${SMOKE_PROJECT:-t101-smoke}"
export TEMPORAL_PORT="${TEMPORAL_PORT:-17233}"
export TEMPORAL_UI_PORT="${TEMPORAL_UI_PORT:-18233}"
export SERVICE_PORT="${SERVICE_PORT:-19999}"

red() { echo "RED: $1" >&2; exit 1; }
cleanup() { docker compose stop >/dev/null 2>&1; echo "cleanup: stopped project ${COMPOSE_PROJECT_NAME}"; }
trap cleanup EXIT

# --- Scenario 1: compose up -> SERVING + UI on localhost only ----------------
docker compose config -q || red "compose file missing or invalid"
docker compose up -d --build --wait || red "docker compose up did not become healthy"

health="$(docker compose exec -T temporal temporal operator cluster health 2>&1)"
echo "$health" | grep -q SERVING || red "cluster health is not SERVING: $health"

code="$(curl -s -o /dev/null -w '%{http_code}' "http://localhost:${TEMPORAL_UI_PORT}/")"
[ "$code" = "200" ] || red "UI on ${TEMPORAL_UI_PORT} returned HTTP ${code}"

binds="$(docker compose ps --format '{{.Ports}}' temporal)"
echo "$binds" | grep -q '0\.0\.0\.0' && red "a port is bound to 0.0.0.0: $binds"
echo "scenario 1 green: SERVING, UI 200, localhost-only ($binds)"

# --- Scenario 2: Exercise 1 returns "Hello Smoke!" ---------------------------
docker compose exec -d -w /app/exercises/hello-workflow/solution course python worker.py \
  || red "could not start the Exercise 1 worker"
sleep 4
wf="smoke-$(date +%s)"
docker compose exec -T temporal temporal workflow start \
  --type GreetSomeone --task-queue greeting-tasks \
  --workflow-id "$wf" --input '"Smoke"' >/dev/null || red "workflow start failed"
sleep 3
shown="$(docker compose exec -T temporal temporal workflow show --workflow-id "$wf" 2>&1)"
echo "$shown" | grep -q COMPLETED || red "workflow not COMPLETED: $shown"
echo "$shown" | grep -q '"Hello Smoke!"' || red "result is not \"Hello Smoke!\": $shown"
echo "scenario 2 green: workflow ${wf} COMPLETED with \"Hello Smoke!\""

echo "GREEN: 2/2 scenarios"
