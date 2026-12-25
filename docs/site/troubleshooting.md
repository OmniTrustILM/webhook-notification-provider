---
sidebar_position: 6
---

# Troubleshooting

Start with the [log of the connector](operations.md#follow-the-deliveries).

## The connector does not start

| Symptom | Cause | Solution |
|---|---|---|
| The pod is in `CreateContainerConfigError` | The Secret is missing, or it has no `dbUsername` or `dbPassword` | [Create the Secret](deployment/index.md#2-create-the-secret) in the namespace of the connector |
| The log says that the connection was refused or timed out | The connector does not reach the database | Check the address and the port. With Helm, check that `global.database.pgBouncer.enabled` is `false` if you do not use PgBouncer |
| The log says that the password authentication failed | The credentials in the Secret are wrong | Correct the Secret and restart the pod |
| The log says that the permission was denied | The database user may not create the schema | Make it the owner of the database, or grant it `CREATE` on the database |

## The platform does not reach the connector

| Symptom | Cause | Solution |
|---|---|---|
| The connector is offline in the platform | The URL is wrong, or a NetworkPolicy blocks ILM Core | Check the URL, and admit the pods of ILM Core |
| The registration fails, although the URL is correct | The version `v2` was selected | Select `v1` |

## A `Notification` instance cannot be saved

| Message | Cause | Solution |
|---|---|---|
| `Invalid webhook URL format` | The URL does not start with `http://` or `https://` | Enter the complete URL |
| `The webhook content template cannot be rendered: Syntax error …` | The template has a syntax error | Correct it at the line and the column in the message |

## The endpoint receives nothing

If the log has no line `Sending webhook to`, the notification did not reach that point:

| Line in the log | Cause | Solution |
|---|---|---|
| No line at all | The platform did not send the notification | Check in the [Event Viewer](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/workflow/event-viewer) whether the trigger matched, and whether the notification profile uses this instance |
| `Failed to render the webhook content template: … InvalidReferenceException at line …` | The template uses a field that this event does not have | [Give the field a default](templates.md#give-every-value-a-default) |

Otherwise, read the reason after `Error sending webhook to`:

| Reason | Cause | Solution |
|---|---|---|
| `Connection refused`, `Failed to resolve` or a timeout | The connector does not reach the endpoint | Check the URL, the DNS and the firewall. The connector does not use a proxy |
| `PKIX path building failed` | The connector does not trust the certificate of the endpoint | [Trust its certificate authority](deployment/configuration.md#trust-a-private-certificate-authority) |
| `401` or `403` | The endpoint expects credentials, which the connector does not send, or the token in the URL is wrong | Check the URL. If it contains `%`, see [Webhook URL](integration-guide.md#webhook-url) |
| `400` or `422` | The endpoint does not accept the body | Check the format that the endpoint expects, and the [escaping](templates.md#escape-every-value) in the template |

If the log says `Webhook sent to`, but the endpoint has no notification, the URL probably answers with a redirect. Configure the final URL.
