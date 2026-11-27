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
Connexion à la base : sous-chart postgres, ou base externe.
Le sous-chart nomme ses objets <release>-postgres.
*/}}
{{- define "countvisit.dbHost" -}}
{{- if .Values.postgres.enabled }}
{{- .Values.postgres.fullnameOverride | default (printf "%s-postgres" .Release.Name) | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- required "externalDatabase.host est obligatoire quand postgres.enabled=false" .Values.externalDatabase.host }}
{{- end }}
{{- end }}

{{- define "countvisit.dbPort" -}}
{{- if .Values.postgres.enabled }}5432{{ else }}{{ .Values.externalDatabase.port }}{{ end }}
{{- end }}

{{- define "countvisit.secretName" -}}
{{- if .Values.postgres.enabled }}
{{- .Values.postgres.existingSecret | default (include "countvisit.dbHost" .) }}
{{- else }}
{{- required "externalDatabase.existingSecret est obligatoire quand postgres.enabled=false" .Values.externalDatabase.existingSecret }}
{{- end }}
{{- end }}

{{/*
Variables de connexion pour les clients PostgreSQL (pg_dump, psql, pg_isready).
*/}}
{{- define "countvisit.pgEnv" -}}
- name: PGHOST
  value: {{ include "countvisit.dbHost" . | quote }}
- name: PGPORT
  value: {{ include "countvisit.dbPort" . | quote }}
- name: PGUSER
  value: {{ .Values.global.database.user | quote }}
- name: PGDATABASE
  value: {{ .Values.global.database.name | quote }}
- name: PGPASSWORD
  valueFrom:
    secretKeyRef:
      name: {{ include "countvisit.secretName" . }}
      key: password
{{- end }}

{{/*
Contenu d'un Secret de type kubernetes.io/dockerconfigjson, encodé en base64.
Contexte attendu : .Values.imageCredentials
*/}}
{{- define "countvisit.dockerconfigjson" -}}
{{- $auth := printf "%s:%s" .username .password | b64enc -}}
{{- dict "auths" (dict .registry (dict "username" .username "password" .password "auth" $auth)) | toJson | b64enc -}}
{{- end }}
