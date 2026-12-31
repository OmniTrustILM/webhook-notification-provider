{{/*
What is fixed for this connector and not a choice of the user. The README of chart-lib describes the settings:
https://github.com/OmniTrustILM/helm-common#settings
*/}}
{{- define "webhook-notification-provider.settings" -}}
{{- /* the default is the chart name, which is an alias with capital letters in the platform chart */}}
containerName: webhook-notification-provider
names:
  deployment: webhook-notification-provider-deployment
  service: webhook-notification-provider-service
  secret: webhook-notification-provider-secret
probePaths: {liveness: /health/liveness, readiness: /health/readiness, startup: /health/liveness}
env:
  - name: PORT
    value: {{ .Values.service.port | quote }}
  - name: LOGGING_LEVEL_COM_OTILM
    value: {{ .Values.logging.level | quote }}
  - name: JAVA_OPTS
    value: {{ .Values.javaOpts | quote }}
{{- /* values.yaml has the keys of the older charts, so a key that is missing was set to null by the user */}}
legacyValues: true
database: {env: jdbc, usernameKey: dbUsername, passwordKey: dbPassword}
testPath: /health/readiness
{{- end -}}
