---
sidebar_position: 1
---

# Webhook Notification Provider

The Webhook Notification Provider delivers notifications of the platform to HTTP endpoints, such as a chat tool, a ticketing system or an automation pipeline. For each notification, it sends one HTTP `POST` request to a URL that you configure.

## How it works

| Term | Meaning |
|---|---|
| [`Notification` instance](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification) | The object in the platform that holds one webhook URL and the format of the request body. Create one instance for each endpoint |
| [`Notification Profile`](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification-profile) | Selects the instance, the recipients and the data to send |
| [Event](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/workflow/event) | What happened in the platform, such as an expiring certificate. A trigger sends the notification profile when the event occurs |

The connector stores the configuration of the instances in its own PostgreSQL database. It does not store notifications.

## Request format

You choose the body with the content type of the instance:

| Content type | Request body | `Content-Type` header |
|---|---|---|
| `RAW_JSON` | The complete notification request as JSON | `application/json` |
| `JSON` | Rendered from your [template](templates.md) | `application/json` |
| `XML` | Rendered from your [template](templates.md) | `application/xml` |

Every request also has these headers:

| Header | Value |
|---|---|
| `X-Webhook-Timestamp` | Time of the request, in milliseconds since 1 January 1970 UTC |
| `X-Webhook-Nonce` | Random value, different for every request |

## What it does not do

- **It does not repeat a failed request.** The connector tells the platform that it accepted the notification before the endpoint answers. If the endpoint cannot be reached or answers with an error, only the [log of the connector](operations.md#follow-the-deliveries) shows it.
- **It does not authenticate to the endpoint.** It does not sign requests, and sends neither credentials nor a client certificate. The two headers above do not prove who sent a request.
- **It does not use an HTTP proxy.** The connector must reach the endpoint directly.
- **It does not follow redirects.** Configure the final URL of the endpoint.

## Interface

The connector implements version 1 of the [Notification Provider](https://docs.otilm.com/docs/certificate-key/connectors/provider-interfaces/notification-provider) interface with the kind `WEBHOOK`.

## Where to start

1. [Prepare the database and the Secret](deployment/index.md), and deploy the connector.
2. [Send a first notification](integration-guide.md).
3. [Write a template](templates.md) if the endpoint expects its own format.
