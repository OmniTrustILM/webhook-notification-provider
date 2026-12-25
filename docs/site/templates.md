---
sidebar_position: 4
---

# Templates

With the content types `JSON` and `XML`, you write the request body as a [FreeMarker](https://freemarker.apache.org/docs/) template. The connector renders it for every notification.

## Example: a message for a chat tool

Many chat tools accept a JSON object with the field `text`:

```text
{
  "text": "${event?json_string}: ${((notificationData.subjectDn)!"unknown certificate")?json_string}"
}
```

For a certificate whose status changed, the endpoint receives:

```json
{
  "text": "certificate_status_changed: CN=shop.example.com"
}
```

## Data in a template

| Variable | Content |
|---|---|
| `event` | Code of the event, such as `certificate_status_changed` |
| `eventType` | Older code of the event. Most events have the value `other`, so use `event` |
| `resource` | Type of the object, such as `certificates` |
| `notificationData` | Data of the event. The [supported events](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/workflow/event#supported-events) list the fields of each event |
| `objectData` | Data about the object, if the notification profile enables [event data](https://docs.otilm.com/docs/certificate-key/concept-design/core-components/notification-profile#event-data) |
| `recipients` | List of recipients, each with `name`, `email` and `mappedAttributes`. It can be empty |

`objectData` has these parts. Each part except `subject` is present only if its category is enabled and has data:

| Part | Content |
|---|---|
| `subject` | The object: `resource`, `uuid` and `name` |
| `customAttributes` | Custom attributes by name, each with `label`, `contentType` and the list `values` |
| `metadata` | List of groups, each with `connectorName`, `sourceObjectType` and `attributes` by name |
| `associations` | List of the owner, the groups and the RA profile, each with `resource`, `uuid` and `name` |
| `content` | Content of the object: `format`, such as `X509_DER_BASE64`, and `data` |

## Give every value a default

A field can be missing: events have different fields, and `objectData` is empty unless you enable it. If a template uses a missing field without a default, the connector sends nothing.

Put the field in parentheses, and add `!` and the default:

```text
${(objectData.customAttributes.department.values[0])!"not set"}
```

## Escape every value

The connector does not escape values. A name with a quote or a `<` would break the body, so escape each value for the format:

| Format | Escape | Example |
|---|---|---|
| JSON text | `?json_string` | `"${((objectData.subject.name)!"")?json_string}"` |
| JSON number | `?c` | `${((notificationData.totalCertificateDiscovered)!0)?c}` |
| XML | `?xml` | `<name>${((objectData.subject.name)!"")?xml}</name>` |

Apply the escape to the value and its default together, in parentheses as shown. Do not use `?string` for a number: it can add separators, and `8443` becomes `8,443`.

## A complete JSON body

This template works with and without event data:

```text
{
  "event": "${event?json_string}",
  "certificate": "${((notificationData.subjectDn)!"")?json_string}",
  "department": "${((objectData.customAttributes.department.values[0])!"")?json_string}",
  "recipients": [<#list recipients![] as recipient>"${((recipient.email)!"")?json_string}"<#sep>, </#sep></#list>]
}
```

## A complete XML body

```text
<?xml version="1.0" encoding="UTF-8"?>
<notification event="${event?xml}">
  <certificate>${((notificationData.subjectDn)!"")?xml}</certificate>
  <department>${((objectData.customAttributes.department.values[0])!"")?xml}</department>
</notification>
```

## Test a template

The connector checks the syntax when you save the instance, and shows the line and the column of an error. It cannot check then whether a field exists, or whether the result is valid JSON or XML. Cause the event once, and check what the endpoint receives.
