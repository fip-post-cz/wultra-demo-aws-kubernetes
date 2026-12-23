{{- define "powerauth.fullname" -}}
{{- if contains .Chart.Name .Release.Name -}}
{{- .Release.Name | trunc 40 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 40 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "powerauth.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "powerauth.labels" -}}
{{ include "powerauth.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end -}}

{{- define "powerauth.secretName" -}}
{{- .Values.secrets.existingSecret | default (include "powerauth.fullname" .) -}}
{{- end -}}

{{- define "powerauth.databaseUrl" -}}
{{- if .Values.postgresql.enabled -}}
jdbc:postgresql://{{ include "powerauth.fullname" . }}-db:5432/powerauth
{{- else -}}
{{- required "database.externalUrl is required when postgresql.enabled is false" .Values.database.externalUrl -}}
{{- end -}}
{{- end -}}
