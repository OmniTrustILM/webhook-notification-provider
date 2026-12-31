---
sidebar_position: 2
sidebar_label: Kubernetes Operator
---

# Deploy with the Kubernetes Operator

First [prepare the database and the Secret](index.md).

## 1. Create the `Connector` resource

Save this as `webhook-notification-provider.yaml`:

```yaml
apiVersion: otilm.com/v1alpha1
kind: Connector
metadata:
  name: webhook-notification-provider
  namespace: ilm
spec:
  replicas: 1
  image:
    repository: hub.omnitrustregistry.com/ilm/webhook-notification-provider
    tag: "<VERSION>"
  service:
    port: 8080
  securityContext:
    runAsNonRoot: true
    readOnlyRootFilesystem: true
  volumes:
    - name: tmp
      mountPath: /tmp
      emptyDir:
        medium: Memory
        sizeLimit: 1Mi
  env:
    - name: JDBC_URL
      value: "jdbc:postgresql://postgres.example.com:5432/webhooknp?characterEncoding=UTF-8"
  secretRefs:
    - name: webhook-notification-provider-credentials
      type: env
      keys:
        - secretKey: dbUsername
          envVar: JDBC_USERNAME
        - secretKey: dbPassword
          envVar: JDBC_PASSWORD
  probes:
    liveness:
      path: /health/liveness
    readiness:
      path: /health/readiness
    startup:
      path: /health/liveness
      failureThreshold: 45
  healthCheck:
    path: /v1/health
```

Adjust these values:

| Value | What to set |
|---|---|
| `namespace` | The namespace of the platform. See [Network access](#network-access) for another one |
| `<VERSION>` | A [released version](https://github.com/OmniTrustILM/webhook-notification-provider/releases) of the connector |
| `JDBC_URL` | The address and the name of your database |

Then apply it:

```bash
kubectl apply -f webhook-notification-provider.yaml
```

## 2. Check the deployment

```bash
kubectl -n ilm get connector webhook-notification-provider
```

Wait until `PHASE` is `Running` and `HEALTHY` is `True`. If the pod does not start, see [Troubleshooting](../troubleshooting.md).

## 3. Register the connector

The operator registers only connectors with a v2 interface. Do not add `registration` to the resource. In the platform, add the connector by hand:

| Field | Value |
|---|---|
| Name | For example `Webhook-Notification-Provider` |
| Version | v1 |
| URL | `http://webhook-notification-provider.ilm.svc.cluster.local:8080` |
| Authentication type | None |

Continue with the [integration guide](../integration-guide.md).

## Network access

The connector does not authenticate its callers. The operator creates a NetworkPolicy that admits all pods in the namespace of the connector, and the operator itself. If the platform runs in another namespace, also apply this policy:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: webhook-notification-provider-platform    # the operator uses webhook-notification-provider
  namespace: ilm
spec:
  podSelector:
    matchLabels:
      app.kubernetes.io/name: webhook-notification-provider
  policyTypes: [Ingress]
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: <PLATFORM_NAMESPACE>
          podSelector:
            matchLabels:
              app.kubernetes.io/name: core    # platform-core if Helm installed the platform
      ports:
        - port: 8080
```

If other workloads share the namespace, set `spec.networkPolicy.enabled` to `false` and apply your own policy first. It must admit ILM Core and the operator, whose pods have the label `app.kubernetes.io/name: ilm-operator`.

## Change or remove the connector

Change the resource and apply it again. The [configuration reference](configuration.md) lists the settings, and [The Connector CR](https://docs.otilm.com/docs/certificate-key/installation-guide/deployment/deployment-operator/custom-resources/connector) describes all fields. The operator restarts the pod when the Secret changes.

When you delete the resource, the database, the Secret and the registration in the platform remain. Remove the registration in the platform by hand.
