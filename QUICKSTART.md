# Quickstart: Temporal 101 (Python)

**Use Docker Compose.** It needs only Docker and git, nothing else installed.
The Codespace is a fallback and does not work on some corporate networks (see below).

## Path 1 (recommended): Docker Compose

```bash
git clone <REPO_URL> temporal-101 && cd temporal-101
docker compose up -d --build
docker compose ps        # wait until "temporal" shows (healthy)
```

- **Web UI:** <http://localhost:8233>
- **Server:** `localhost:7233` (what the course code connects to)
- Ports are bound to `127.0.0.1` only. Your workflow history survives restarts.

### Run Exercise 1 (Hello Workflow)

Terminal 1, the worker:

```bash
docker compose exec -w /app/exercises/hello-workflow/solution course python worker.py # <!-- doc-ref: allow container path, relative to this repo root -->
```

Terminal 2, start the workflow and read its result (the `temporal` CLI lives in the server container, so you install nothing):

```bash
docker compose exec temporal temporal workflow start \
  --type GreetSomeone --task-queue greeting-tasks \
  --workflow-id my-first-workflow --input '"Joey"'
docker compose exec temporal temporal workflow show --workflow-id my-first-workflow
```

Expected: `Status COMPLETED` and `Result "Hello Joey!"`. Then open the UI and click the workflow.

Other exercises: swap the folder in `-w` (for example `exercises/farewell-workflow/solution`). <!-- doc-ref: allow path is relative to this repo root, not the cwd the gate resolves from --> The Exercise 3 microservice runs the same way: `docker compose exec -w /app/exercises/farewell-workflow/solution course python microservice.py`. <!-- doc-ref: allow container path, relative to this repo root -->
Exercise 4 needs Java and a prebuilt jar and is not covered here.

Stop (keeps your history): `docker compose stop`. Start again: `docker compose start`.

## Path 2 (fallback): GitHub Codespace

Click **Code → Codespaces → +** on the repo. The server now starts in the background and
the setup waits for it, then opens this file.

> **Fails on Accenture networks and accounts:** the forwarded Web UI port (8080) returns
> HTTP 502 there. Try a personal GitHub account off the corporate network, or use Docker locally (Path 1).

## Common errors

| symptom | cause and fix |
|---|---|
| Codespace UI on port 8080 shows **502** | Reported on Accenture networks/accounts: use Path 1 or a personal account. Elsewhere: the server is not up yet; check `cat /tmp/temporal-dev.log`. |
| Codespace stuck on the start command | Fixed in this fork (server now starts in the background). If it still hangs, rebuild the Codespace. |
| `port is already allocated` | Something uses 7233 or 8233. Pick others: `TEMPORAL_PORT=17233 TEMPORAL_UI_PORT=18233 docker compose up -d`. The course code still needs the server on 7233 inside the container; only the host side changes. |
| `unable to open database file` in the server log | The data volume is root-owned and the server ran as a normal user. The compose file sets `user: root`; do not remove it. |
| Worker prints `connection refused` | The server is not healthy yet. Run `docker compose ps` and wait for `(healthy)`. |
| `Permission denied` opening course files inside the container | SELinux (Fedora/RHEL) blocking the bind mount. The compose file mounts the repo with `:z` to fix this; do not remove it. |
| `docker compose` not found | Install Docker Desktop (or the compose plugin) and retry. |
