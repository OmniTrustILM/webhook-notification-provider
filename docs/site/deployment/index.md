---
sidebar_position: 2
---

# Deployment

The connector is one container with a PostgreSQL database. Prepare the database and a Secret, then deploy with Helm or with the Kubernetes Operator.

## Before you begin

You need:

- the platform in version 2.20.0 or later
- a namespace in Kubernetes; the examples use `ilm`
- a PostgreSQL server, version 14 or later, that the cluster can reach
- network access from the cluster to your webhook endpoints, without a proxy

The image and the chart are public, so you need no registry account.

## 1. Prepare the database

Create a user and a database, or use an existing one. The user must be allowed to create a schema:

```sql
CREATE USER webhooknp WITH PASSWORD '<DB_PASSWORD>';
CREATE DATABASE webhooknp OWNER webhooknp;
```

On its first start, the connector creates the schema `webhooknp` and its tables.

## 2. Create the Secret

The Secret holds the credentials of the database user:

```bash
kubectl -n ilm create secret generic webhook-notification-provider-credentials \
  --from-literal=dbUsername=webhooknp \
  --from-literal=dbPassword='<DB_PASSWORD>'
```

## 3. Deploy the connector

| | [Helm](helm.md) | [Kubernetes Operator](operator.md) |
|---|---|---|
| You write | A values file | A `Connector` resource |
| Network access | You switch on a NetworkPolicy in the values | The operator creates a NetworkPolicy |
| Requires | Helm 3.8 or later | Kubernetes Operator 1.1.0 or later |

With both methods, you register the connector in the platform by hand. The Helm chart can also [register it for you](helm.md#with-the-chart).

### As part of the platform chart

If you install the platform with its Helm chart, you can deploy the connector with it. It then uses the database of the platform:

1. [Create the Secret](#2-create-the-secret) as above, with the user and the password of the platform database.
2. Add this to the values of the platform, with the name of your platform release:

   ```yaml
   webhookNotificationProvider:
     enabled: true
     existingSecret: webhook-notification-provider-credentials
     networkPolicy:
       enabled: true
       ingress:
         - podSelector:
             matchLabels:
               app.kubernetes.io/name: platform-core
         - podSelector:
             matchLabels:
               batch.kubernetes.io/job-name: <PLATFORM_RELEASE>-register-connectors-job
         - podSelector:
             matchLabels:
               app.kubernetes.io/component: test-connection
   ```

   The policy [restricts the network access](helm.md#2-restrict-network-access) to ILM Core, to the job that registers the connectors, and to the pod that `helm test` starts. It needs version 2.22.0 or later of the platform chart. Older versions ignore `networkPolicy`.

3. Install or upgrade the platform.
4. In the platform, approve the connector `Webhook-Notification-Provider`. If it does not exist, [register it](helm.md#5-register-the-connector).

## Sizing

<!-- ilm:sizing -->

Neither method sets resource requests by default. If your cluster needs them, request 100m CPU and 450M memory for each replica: with Helm in `image.resources`, with the Kubernetes Operator in `spec.resources`.
