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
