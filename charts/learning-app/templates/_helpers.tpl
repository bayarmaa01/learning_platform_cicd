{{/*
Common template helpers for the learning-app chart
*/}}

{{- define "learning-app.name" -}}
{{- default .Chart.Name .Values.nameOverride -}}
{{- end -}}

{{- define "learning-app.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name (include "learning-app.name" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
