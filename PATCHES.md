# Patches

Every change to upstream files, kept thin so `git merge upstream/main` stays easy.

## Modified upstream files

- `.devcontainer/devcontainer.json` <!-- doc-ref: allow path is relative to this repo root, not the cwd the gate resolves from -->
  - `postCreateCommand` no longer starts the server. It ran `temporal server start-dev`
    in the foreground, so the command never returned and the Codespace stayed "stuck".
  - New `postStartCommand` runs `.devcontainer/start-temporal.sh`, which starts the <!-- doc-ref: allow path is relative to this repo root, not the cwd the gate resolves from -->
    server in the background and waits until gRPC and the UI both answer.
  - Added `portsAttributes` labels; the Codespace opens `QUICKSTART.md` instead of `README.md`.
- `README.md`: one blockquote banner added at the top, linking to `QUICKSTART.md`.

## Added files (no upstream equivalent)

`PROVENANCE.md`, `PATCHES.md`, `QUICKSTART.md`, `docker-compose.yml`, `Dockerfile`,
`.devcontainer/start-temporal.sh`, `spec/quickstart.feature`, `tests/smoke_compose.sh`. <!-- doc-ref: allow paths are relative to this repo root, not the cwd the gate resolves from -->
