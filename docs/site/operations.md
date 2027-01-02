---
sidebar_position: 5
---

# Operate the connector

## Follow the deliveries

The platform does not show whether the endpoint accepted a request. The log of the connector does. This command shows the log of all replicas, with Helm and with the Kubernetes Operator:

```bash
kubectl -n ilm logs --selector app.kubernetes.io/name=webhook-notification-provider --prefix --tail=-1
```

| Line in the log | Meaning |
|---|---|
| `Sending webhook to: <URL>` | The request starts |
| `Webhook sent to: <URL>` | The endpoint answered with a status below 400 |
| `Error sending webhook to <URL>` | The delivery failed. The reason follows. The connector does not repeat it |

Collect the log and set an alert on `Error sending webhook` if you depend on the notifications.

The log contains the complete webhook URLs. Restrict access to it if a URL contains a token.

## Log more details

Set the [log level](deployment/configuration.md) to `DEBUG` to see the event, the resource and the number of recipients of each notification.

To see the complete notification requests as well, set `NOTIFICATION_LOG_REQUEST_PAYLOAD` to `true`. The log then contains sensitive data, such as one-time credentials. Use it only while you search for a problem, and delete that part of the log afterwards.

## Monitor the connector

| Path | Content |
|---|---|
| `/health/liveness`, `/health/readiness` | The probes of Kubernetes. They do not check the database |
| `/v1/health` | The state of the connector and of its database. The HTTP status is always 200, so read the field `status`: `ok` or `nok` |

To read `/v1/health`, forward the port of the Service and open `http://localhost:8080/v1/health`. With Helm:

```bash
kubectl -n ilm port-forward service/webhook-notification-provider-service 8080:8080
```

With the Kubernetes Operator, the Service is `webhook-notification-provider`. The operator also reads this path, and shows the result in the column `HEALTHY`:

```bash
kubectl -n ilm get connector webhook-notification-provider
```

The connector has no metrics.

## Run several replicas

Several replicas can share one database:

- Helm: `replicaCount: 2`
- Kubernetes Operator: `spec.replicas: 2`

The chart creates no autoscaler.

## Back up the database

Back up the schema `webhooknp`. It holds the URL, the content type and the template of every `Notification` instance. If it is lost, the instances in the platform no longer work.

## Upgrade

1. Back up the database.
2. Install the new version:
   - With the Kubernetes Operator, change `spec.image.tag` and apply the resource.
   - With the platform chart, upgrade the platform. It brings its own version of the connector.
   - With Helm, use the name and the values of your installation. If `values.yaml` sets `image.tag` or `image.digest`, remove them first. Otherwise the old image keeps running:

     ```bash
     helm upgrade webhook-notification-provider \
       oci://hub.omnitrustregistry.com/ilm-helm/webhook-notification-provider \
       --version <VERSION> --namespace ilm --values values.yaml --wait
     ```

3. Check that the pods run the new image, and read the [health of the connector](#monitor-the-connector):

   ```bash
   kubectl -n ilm get pods --selector app.kubernetes.io/name=webhook-notification-provider \
     --output 'custom-columns=POD:.metadata.name,IMAGE:.spec.containers[*].image'
   ```

After an upgrade, look for `Notification instance` with the level `WARN` in the log. When the connector starts, it checks the syntax of all stored templates, and names each instance whose template it can no longer render.

The connector updates its tables when it starts. Old and new pods can run at the same time during the upgrade. A request that is in progress when its pod stops can be lost.

### Upgrade to 1.2.0

This applies to the Helm chart only:

- `replicaCount` now takes effect. Before, `global.replicaCount` always replaced it.
- The chart creates no autoscaler, so the `autoscaling` limits have no effect. If you run an autoscaler of your own, keep `autoscaling.enabled: true`: the chart then does not set the number of replicas, and `replicaCount` has no effect. Otherwise, remove the `autoscaling` block and set the number with `replicaCount`.

### Upgrade from a version before 1.1.0

The names of two request headers changed in 1.1.0. Adapt endpoints that read them:

| Before | Since 1.1.0 |
|---|---|
| `X-CZERTAINLY-Timestamp` | `X-Webhook-Timestamp` |
| `X-CZERTAINLY-Nonce` | `X-Webhook-Nonce` |
