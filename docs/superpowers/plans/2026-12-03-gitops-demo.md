# GitOps Demo Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the repository into a one-service GitOps demo that deploys through Portainer App Delivery and can be redeployed by changing an image tag.

**Architecture:** A static HTML page is mounted read-only into an Nginx container defined by the root `compose.yaml`. A shell smoke test starts an isolated Compose project, waits for health, verifies the page marker, and removes the test resources.

**Tech Stack:** Docker Compose, Nginx Alpine, POSIX shell, static HTML

---

### Task 1: Add the smoke test contract

**Files:**
- Create: `scripts/verify-demo.sh`

- [ ] **Step 1: Create the verification script**

```bash
#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
project_name="asdas2-demo-smoke-$$"
port="${DEMO_PORT:-18081}"

cleanup() {
  DEMO_PORT="$port" docker compose \
    -f "$repo_dir/compose.yaml" \
    -p "$project_name" \
    down --remove-orphans >/dev/null 2>&1 || true
}
trap cleanup EXIT

DEMO_PORT="$port" docker compose \
  -f "$repo_dir/compose.yaml" \
  -p "$project_name" \
  config >/dev/null

DEMO_PORT="$port" docker compose \
  -f "$repo_dir/compose.yaml" \
  -p "$project_name" \
  up -d --wait

body="$(curl -fsS "http://127.0.0.1:${port}/")"
grep -Fq "asdas2 GitOps Demo" <<<"$body"

echo "Smoke test passed"
```

- [ ] **Step 2: Make the script executable**

Run:

```bash
chmod +x scripts/verify-demo.sh
```

- [ ] **Step 3: Run the test to verify it fails against the placeholder**

Run:

```bash
./scripts/verify-demo.sh
```

Expected: FAIL while creating the Compose project because the placeholder
repository has no usable `demo` page contract.

- [ ] **Step 4: Commit**

```bash
git add scripts/verify-demo.sh
git commit -m "test: add GitOps demo smoke test"
```

### Task 2: Replace the placeholder with the Demo

**Files:**
- Modify: `compose.yaml`
- Create: `site/index.html`
- Modify: `README.md`
- Test: `scripts/verify-demo.sh`

- [ ] **Step 1: Replace `compose.yaml`**

```yaml
name: asdas2-demo

services:
  demo:
    image: nginx:1.29-alpine
    ports:
      - "${DEMO_PORT:-18080}:80"
    volumes:
      - ./site:/usr/share/nginx/html:ro
    restart: unless-stopped
    healthcheck:
      test:
        - CMD-SHELL
        - wget -qO- http://127.0.0.1/ | grep -q 'asdas2 GitOps Demo'
      interval: 5s
      timeout: 3s
      retries: 12
      start_period: 5s
```

- [ ] **Step 2: Create the static page**

```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>asdas2 GitOps Demo</title>
    <style>
      :root {
        color-scheme: dark;
        font-family: Inter, ui-sans-serif, system-ui, sans-serif;
        background: #07111f;
        color: #e7eef7;
      }
      body {
        min-height: 100vh;
        margin: 0;
        display: grid;
        place-items: center;
        background:
          radial-gradient(circle at 20% 20%, #184d74 0, transparent 35%),
          radial-gradient(circle at 80% 80%, #1f3c2f 0, transparent 35%),
          #07111f;
      }
      main {
        width: min(680px, calc(100% - 48px));
        padding: 48px;
        border: 1px solid #284157;
        border-radius: 24px;
        background: rgb(10 24 39 / 88%);
        box-shadow: 0 24px 80px rgb(0 0 0 / 35%);
      }
      .badge {
        display: inline-block;
        padding: 7px 12px;
        border-radius: 999px;
        background: #50d890;
        color: #062516;
        font-size: 13px;
        font-weight: 800;
        letter-spacing: .08em;
        text-transform: uppercase;
      }
      h1 {
        margin: 24px 0 12px;
        font-size: clamp(38px, 9vw, 72px);
        line-height: .95;
        letter-spacing: -.05em;
      }
      p {
        margin: 18px 0 0;
        color: #a7bbd0;
        font-size: 18px;
        line-height: 1.65;
      }
      code {
        color: #77d9ff;
      }
      footer {
        margin-top: 36px;
        padding-top: 20px;
        border-top: 1px solid #22384d;
        color: #7690a8;
        font-size: 14px;
      }
    </style>
  </head>
  <body>
    <main>
      <span class="badge">Running</span>
      <h1>asdas2 GitOps Demo</h1>
      <p>
        This page is served by Nginx and deployed from
        <code>compose.yaml</code> through Portainer App Delivery.
      </p>
      <footer>Demo release 1 · Git is the source of truth</footer>
    </main>
  </body>
</html>
```

- [ ] **Step 3: Replace `README.md`**

```markdown
# asdas2 GitOps Demo

A one-service Docker Compose demo for Portainer App Delivery.

## Run locally

```bash
docker compose up -d
curl http://localhost:18080/
```

Set a different host port when needed:

```bash
DEMO_PORT=18082 docker compose up -d
```

## Portainer App Delivery

Create a Workflow with:

- Source: `https://github.com/laojiu20123/asdas2`
- Ref: `main`
- Compose path: `compose.yaml`
- Platform: Docker Standalone
- Target: the local Docker environment

The default address is `http://localhost:18080`.

## Verify

```bash
./scripts/verify-demo.sh
```

## Demonstrate an image update

Change the image tag in `compose.yaml`, commit, and push the change. App
Delivery should detect the new commit and redeploy the Stack.
```

- [ ] **Step 4: Run the smoke test**

Run:

```bash
./scripts/verify-demo.sh
```

Expected:

```text
Smoke test passed
```

- [ ] **Step 5: Commit**

```bash
git add compose.yaml site/index.html README.md
git commit -m "feat: add GitOps deployment demo"
```

### Task 3: Publish and verify

**Files:**
- No source changes

- [ ] **Step 1: Confirm the working tree is clean**

Run:

```bash
git status --short
```

Expected: no output.

- [ ] **Step 2: Push main**

Run:

```bash
git push origin main
```

Expected: `main -> main` succeeds.

- [ ] **Step 3: Confirm the remote commit**

Run:

```bash
git ls-remote origin refs/heads/main
```

Expected: the displayed SHA matches `git rev-parse HEAD`.

