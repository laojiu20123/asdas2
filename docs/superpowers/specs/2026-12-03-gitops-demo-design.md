# GitOps Demo Design

## Goal

Replace the placeholder deployment with a small, reliable demo that proves
Portainer App Delivery can deploy a Docker Compose project from this Git
repository and redeploy it after a commit changes the image tag.

## Scope

The demo contains one Nginx service serving a static page. It has no database,
backend API, custom image build, or secret configuration.

Repository layout:

```text
README.md
compose.yaml
```

## Compose Contract

The root `compose.yaml` defines one service named `demo`.

- Image: `nginx:1.29-alpine`
- Host port: `${DEMO_PORT:-18080}`
- Container port: `80`
- Static content: embedded with a Compose config and mounted at
  `/usr/share/nginx/html/index.html`
- Restart policy: `unless-stopped`
- Health check: request `/` from inside the Nginx container

The service does not persist mutable application data.

## Demo Page

`site/index.html` presents a self-contained page identifying the project,
GitOps demo mode, and example release version. It uses no external CDN,
JavaScript dependency, or network asset so it can render inside a local network.

## Deployment Flow

Portainer App Delivery uses:

- Source: `https://github.com/laojiu20123/asdas2`
- Ref: `main`
- Compose path: `compose.yaml`
- Platform: Docker Standalone
- Target: the local Docker environment

The default published address is `http://localhost:18080`.

## Validation

Before delivery:

1. Run `docker compose config` against the repository file.
2. Start the stack with an isolated Compose project name.
3. Verify the container becomes healthy.
4. Request the published page and verify the demo marker is present.
5. Stop the test project and remove its container and network.

In Portainer:

1. Confirm the Source status is healthy.
2. Create a Workflow using the settings above.
3. Verify the deployed Stack becomes active.
4. Open the published port and verify the page.
5. Push an image-tag change and verify App Delivery redeploys it.

## Error Handling

- A port conflict is reported by Compose and can be avoided with
  `DEMO_PORT`.
- An image pull failure leaves the workflow unhealthy and surfaces the error in
  Portainer.
- A missing `site/index.html` is caught by the container health check because
  Nginx does not return the expected page.
- No secrets are stored in the repository.

## Non-Goals

- Multi-service networking
- PostgreSQL or other persistent services
- Application source-code builds
- Ingress, TLS, authentication, or production hardening

