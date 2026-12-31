# Azure Container Registry image publishing

## Purpose

The supplied commands describe publishing a container image for a future
cross-platform server component to Azure Container Registry (ACR):

```sh
docker login <customer_id>.azurecr.io -u <username> -p <password>
docker build -t <customer_id>.azurecr.io/crossplay-server:v1 .
docker push <customer_id>.azurecr.io/crossplay-server:v1
```

Replace the placeholders with the actual registry name and an authorized
identity. Do not commit real credentials or paste them into shell history,
workflow files, issue comments, or logs.

## Safer login

Avoid passing a password with `docker login -p`, because command-line
arguments can be exposed through process listings and shell history. Prefer
Azure CLI authentication where available:

```sh
az login
az acr login --name <customer_id>
```

For automation, prefer an Azure workload identity/service connection or a
short-lived service principal scoped to the required registry permissions.
If Docker password authentication is unavoidable, read the secret from a
protected secret store and pass it through standard input:

```sh
printf '%s' "$ACR_PASSWORD" | docker login <customer_id>.azurecr.io \
  --username "$ACR_USERNAME" --password-stdin
```

Never echo the secret or enable shell tracing around credential handling.

## Build and push

Run these commands from the directory containing the intended server
`Dockerfile` and build context:

```sh
IMAGE="<customer_id>.azurecr.io/crossplay-server:v1"
docker build -t "$IMAGE" .
docker push "$IMAGE"
```

Before publishing, verify that the Dockerfile builds the intended server
component, that the image targets the deployment architecture, and that
secrets are supplied at runtime rather than baked into image layers. Add a
`.dockerignore` to exclude local build output, credentials, source-control
metadata, and unrelated files from the build context.

For repeatable releases, use an immutable version tag (for example, a release
version or commit SHA) and optionally publish a separately managed deployment
tag. Scan the image and validate its runtime configuration before deployment.

## Current repository status

This is deployment guidance only. The current repository foundation does not
yet contain a verified crossplay-server implementation or Dockerfile, so this
document does not add a placeholder server, claim an image was built, or publish
anything to ACR. Add the container build only after the server entry point,
runtime, health checks, configuration contract, and deployment target are
defined and reviewed.

## Security and service boundary

- Keep PlayFab title secrets, Xbox/PSN credentials, EntityTokens, session
  tickets, and signing keys out of the image and build arguments.
- Obtain service credentials from the deployment platform's secret store or
  managed identity at runtime, with least-privilege permissions.
- Validate all client messages and enforce authorization on the server; never
  trust client-provided player identity or entitlement claims.
- Use TLS for external service connections and avoid logging access tokens,
  authorization headers, or personal account data.
- A successful image push only confirms registry publication; it does not deploy
  or operate a server.
