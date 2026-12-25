# Webhook Notification Provider

> This repository is part of the commercial open-source project ILM. You can find more information about the project at the [ILM](https://github.com/OmniTrustILM/ilm) repository, including the contribution guide.

Webhook Notification Provider `Connector` is the implementation of the following `Function Groups` and `Kinds`:

| Function Group          | Kind      |
|-------------------------|-----------|
| `Notification Provider` | `WEBHOOK` |

It is compatible with the `Notification Provider` interface. This connector provides the following features:
- Send notifications as HTTP `POST` requests, as raw JSON or rendered from a JSON or XML template

## Database requirements

Webhook Notification Provider `Connector` requires the PostgreSQL database to store the data about the configured webhooks.

## Interfaces

Webhook Notification Provider implements `Notification Provider` interfaces. To learn more about the interfaces and end points, refer to the [Interfaces](https://github.com/OmniTrustILM/interfaces).

For more information, please refer to the [documentation](https://docs.otilm.com).

## Docker container

Webhook Notification Provider `Connector` is provided as a Docker container. Use the `hub.omnitrustregistry.com/ilm/webhook-notification-provider:tagname` to pull the required image from the repository. The [configuration reference](docs/site/deployment/configuration.md) lists its environment variables.

## Documentation and deployment

| Path | Contents |
|---|---|
| [`docs/site`](docs/site/overview.md) | User documentation: overview, deployment, integration guide, templates, operation and troubleshooting |
| [`docs/postman`](docs/postman/README.md) | Postman collection to try the API of a locally running connector |
| [`deploy/charts/webhook-notification-provider`](deploy/charts/webhook-notification-provider/README.md) | Helm chart |
| [`deploy/operator`](deploy/operator/README.md) | `Connector` resource for the ILM operator |
| [`connector.yaml`](connector.yaml) | Connector descriptor |
