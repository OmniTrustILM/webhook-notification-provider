---
sidebar_position: 3
---

# Integration guide

Send the events of the platform to an HTTP endpoint.

## Before you begin

You need:

- the connector, [deployed](deployment/index.md) and registered
- the URL of an endpoint that accepts `POST` requests and that the connector can reach

If the certificate of the endpoint comes from a private certificate authority, [let the connector trust it](deployment/configuration.md#trust-a-private-certificate-authority) first.

## 1. Create the `Notification` instance

In the platform, create a [`Notification`](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification) instance that uses the connector and the kind `WEBHOOK`, with these attributes:

| Attribute | Description |
|---|---|
| Webhook URL | Address of the endpoint. It starts with `http://` or `https://`. See [Webhook URL](#webhook-url) |
| Content type | `RAW_JSON`, `JSON` or `XML`. Choose `RAW_JSON` for a first test, because it needs no template |
| Content template | Only for `JSON` and `XML`: the [template](templates.md) of the request body |

The connector has no mapping attributes, because it sends to the URL and not to addresses of the recipients.

### Webhook URL

- **Use HTTPS.** Notifications can contain sensitive data. For example, the event **Certificate registered** carries a one-time credential.
- **Write the URL without percent-encoding.** The connector encodes it itself, so `%2F` in your URL arrives as `%252F`. Replace each encoded character with the character itself. For example, write `sp=/triggers/manual/run` instead of `sp=%2Ftriggers%2Fmanual%2Frun`. This does not work where the plain character would change the URL: `%26`, `%23` and `%2B` in a parameter, or `%2F`, `%3F` and `%23` in the path. The connector cannot send to such a URL, so create one without these characters.
- **Do not use curly brackets.** The connector cannot send to a URL that contains `{` or `}`.
- **Do not put a user name and a password in front of the host.** The connector does not send them.
- **Protect a URL that contains a token.** The connector writes the complete URL to its log for every notification.

## 2. Create the notification profile

Create a [`Notification Profile`](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification-profile):

1. Select the `Notification` instance.
2. Select the recipient type `None`. The webhook does not need recipients. If you select another type, the recipients are part of the request.
3. If the endpoint needs more than the data of the event, enable categories under [event data](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification-profile#event-data), such as the custom attributes of the certificate.

## 3. Send the profile on an event

Follow [Send notifications on events](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification-profile#send-notifications-on-events) to connect the notification profile to an event.

For a first test, choose an event that you can cause yourself, such as **Certificate uploaded**.

## 4. Check the delivery

Cause the event, and read the [log of the connector](operations.md#follow-the-deliveries). A delivered request ends with this line:

```text
Webhook sent to: https://hooks.example.com/ilm
```

With `RAW_JSON`, the endpoint receives a body like this one:

```json
{
  "recipients": [],
  "eventType": "certificate_status_changed",
  "event": "certificate_status_changed",
  "resource": "certificates",
  "notificationData": {
    "subjectDn": "CN=shop.example.com",
    "serialNumber": "0a1b2c3d4e5f",
    "oldStatus": "valid",
    "newStatus": "revoked"
  }
}
```

The example is shortened. The fields of `notificationData` depend on the [event](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/workflow/event#supported-events). If you enable event data in the notification profile, the body also has the field `objectData`.

If no request arrives, see [Troubleshooting](troubleshooting.md).

## What the endpoint should do

- Answer with a status from 200 to 299 when it has accepted the request. The connector treats 400 and higher as a failure. It logs a redirect as sent, although the target of the redirect receives nothing.
- Answer quickly, and process the notification afterwards. The connector waits for the answer without a time limit.
- Ignore fields that it does not know. New versions of the platform can add fields.
- Accept requests only from networks you trust, or use a URL that cannot be guessed. The connector does not authenticate itself.
