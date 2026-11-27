{{/*
Nom court de l'application : le nom du chart, sauf si nameOverride est défini.
*/}}
{{- define "countvisit.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Nom complet, préfixe de tous les objets.
Si le nom de la release contient déjà le nom du chart, on ne le répète pas :
  release "prod"       -> prod-countvisit
  release "countvisit" -> countvisit
*/}}
{{- define "countvisit.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Labels communs, posés sur tous les objets.
*/}}
{{- define "countvisit.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 }}
{{ include "countvisit.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Labels de sélection : stables d'une version à l'autre (un selector est immuable).
*/}}
{{- define "countvisit.selectorLabels" -}}
app.kubernetes.io/name: {{ include "countvisit.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Image de l'application : le tag par défaut est l'appVersion du chart.
*/}}
{{- define "countvisit.image" -}}
{{- printf "%s:%s" .Values.webapp.image.repository (.Values.webapp.image.tag | default .Chart.AppVersion) }}
{{- end }}

{{/*
Nom du Secret qui porte les identifiants de la base.
*/}}
{{- define "countvisit.secretName" -}}
{{- .Values.postgres.existingSecret | default (printf "%s-db" (include "countvisit.fullname" .)) }}
{{- end }}
