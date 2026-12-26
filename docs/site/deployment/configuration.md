---
sidebar_position: 3
---

# Configuration reference

The connector reads its settings from environment variables when it starts. The webhook URLs and templates are not settings of the connector. You enter them [in the platform](../integration-guide.md#1-create-the-notification-instance).

| Method | Where to set a variable |
|---|---|
| Helm | The chart value in the table |
| Kubernetes Operator | `spec.env` of the `Connector` resource, or `spec.secretRefs` for a value from the Secret |

If you deployed the connector with the platform chart, put the chart values under `webhookNotificationProvider` in the values of the platform.

<!-- ilm:parameters -->

| Variable | Default | Helm chart value | Description |
|---|---|---|---|
| `JDBC_URL` | none, required | set from `database.*` | JDBC URL of the PostgreSQL database |
| `JDBC_USERNAME` | none, required | `existingSecret`, key `dbUsername` | User of the database |
| `JDBC_PASSWORD` | none, required | `existingSecret`, key `dbPassword` | Password of the database user |
| `LOGGING_LEVEL_COM_OTILM` | `INFO` | `logging.level` | Level of the log lines of the connector: `TRACE`, `DEBUG`, `INFO`, `WARN` or `ERROR` |
| `NOTIFICATION_LOG_REQUEST_PAYLOAD` | `false` | `additionalEnv.variables` | Whether `DEBUG` lines contain the complete notification requests, with their [sensitive data](../operations.md#log-more-details) |
| `DB_SCHEMA` | `webhooknp` | `additionalEnv.variables` | Schema of the connector in the database |
| `PORT` | `8080` | `service.port` | Port the connector listens on. With the Kubernetes Operator, set `spec.service.port` to the same value |
| `JAVA_OPTS` | empty | `javaOpts` | Options of the Java virtual machine, such as `-Xmx512m` |

<!-- /ilm:parameters -->

## Set a variable that has no chart value

Add it to `additionalEnv.variables`:

```yaml
additionalEnv:
  variables:
    - name: NOTIFICATION_LOG_REQUEST_PAYLOAD
      value: "true"
```

## Database credentials in the chart values

Without `existingSecret`, the chart creates the Secret `webhook-notification-provider-secret` from `database.username` and `database.password`. Helm then keeps these values in its release history, so prefer your own Secret. Your Secret must have another name than this one.

## Trust a private certificate authority

By default, the connector trusts the public certificate authorities that Java knows. To send to an endpoint whose certificate comes from a private one, give the connector a trust store.

You need the certificate of the certificate authority as `ca.crt`, and a Java installation, version 21 or later, on your computer.

1. Copy the trust store of Java, so that the public certificate authorities stay trusted, and add your own:

   ```bash
   cp "$JAVA_HOME/lib/security/cacerts" truststore.p12
   chmod u+w truststore.p12
   keytool -importcert -noprompt -alias webhook-ca -file ca.crt \
     -keystore truststore.p12 -storepass changeit
   ```

   `changeit` is the standard password of this file. The file holds only public certificates.

2. Store it in the cluster:

   ```bash
   kubectl -n ilm create configmap webhook-truststore --from-file=truststore.p12
   ```

3. Mount it and tell Java to use it. With Helm, add this to `values.yaml` and upgrade the release:

   ```yaml
   javaOpts: "-Djavax.net.ssl.trustStore=/etc/webhook-truststore/truststore.p12 -Djavax.net.ssl.trustStorePassword=changeit"
   additionalVolumes:
     - name: truststore
       configMap:
         name: webhook-truststore
   additionalVolumeMounts:
     - name: truststore
       mountPath: /etc/webhook-truststore
       readOnly: true
   ```

   With the Kubernetes Operator, add these entries under `spec`, and apply the resource:

   ```yaml
   configMapRefs:
     - name: webhook-truststore
       type: volume
       mountPath: /etc/webhook-truststore
   env:
     - name: JAVA_OPTS
       value: "-Djavax.net.ssl.trustStore=/etc/webhook-truststore/truststore.p12 -Djavax.net.ssl.trustStorePassword=changeit"
   ```

   Keep the other entries of `env`. If `JAVA_OPTS` is already there, change its value instead of adding a second entry.

If you change the trust store later with Helm, restart the pod. The operator restarts it itself.
