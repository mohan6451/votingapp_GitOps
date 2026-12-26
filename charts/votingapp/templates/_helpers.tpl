{{/* commmon labels applied to every resource */}}
{{- define "votingapp.labels" -}}
project: {{ .Values.global.project}}
app.kubernetes.io/part-of: {{ .Chart.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" }}
{{- end }}

{{/* Namespace helper */}}
{{- define "votingapp.namespace" -}}
{{- .Values.namespace.name | default .Release.Namespace -}}
{{- end }}