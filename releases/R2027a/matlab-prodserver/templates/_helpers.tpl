# Chart validation checks:

{{- define "checkConditionReplicaCount" -}}
{{- if and (gt (int .Values.deploymentSettings.replicaCount) 1) .Values.matlabProductionServerSettings.autoDeploy.archivesApi.createPVC }}
{{- if ne .Values.matlabProductionServerSettings.autoDeploy.archivesApi.accessMode "ReadWriteMany" }}
{{- fail "Configuring multiple replicas requires PVC with ReadWriteMany Access-Mode." }}
{{- end }}
{{- end }}
{{- end }}

{{- define "checkConditionOpenShiftTypes" -}}
{{- $openShift := .Values.global.openShift }}
{{- if not (or (kindIs "invalid" $openShift) (kindIs "map" $openShift)) }}
{{- fail "global.openShift must be a map (see values.yaml)." }}
{{- end }}
{{- $route := dig "route" nil ($openShift | default dict) }}
{{- if not (or (kindIs "invalid" $route) (kindIs "map" $route)) }}
{{- fail "global.openShift.route must be a map (see values.yaml)." }}
{{- end }}
{{- range $key := list "annotations" "tls" }}
{{- $value := dig $key nil ($route | default dict) }}
{{- if not (or (kindIs "invalid" $value) (kindIs "map" $value)) }}
{{- fail (printf "global.openShift.route.%s must be a map (see values.yaml)." $key) }}
{{- end }}
{{- end }}
{{- end }}

{{- define "checkConditionVolumeType" -}}
{{- if .Values.matlabProductionServerSettings.autoDeploy.archivesApi.enabled }}
{{- $volumeType := .Values.matlabProductionServerSettings.autoDeploy.volumeType }}
{{- if and (ne $volumeType "pvc") (ne $volumeType "empty") }}
{{- fail "Configuring archives API is only supported with pvc or empty volume types." }}
{{- end }}
{{- end }}
{{- include "checkConditionOpenShiftTypes" . }}
{{- if dig "openShift" "enabled" false .Values.global }}
{{- $volumeType := .Values.matlabProductionServerSettings.autoDeploy.volumeType }}
{{- if and (ne $volumeType "pvc") (ne $volumeType "empty") }}
{{- fail "OpenShift (restricted-v2 SCC) supports only pvc or empty volume types; mount NFS/Azure Files through a PV + PVC with matlabProductionServerSettings.autoDeploy.volumeType: pvc." }}
{{- end }}
{{- end }}
{{- end }}

{{- define "checkConditionOpenShift" -}}
{{- include "checkConditionOpenShiftTypes" . }}
{{- $openShift := dig "openShift" "enabled" false .Values.global }}
{{- if dig "openShift" "route" "enabled" false .Values.global }}
{{- if not $openShift }}
{{- fail "global.openShift.route.enabled requires global.openShift.enabled: true." }}
{{- end }}
{{- if .Values.global.ingressController.enabled }}
{{- fail "Enable either global.openShift.route or global.ingressController, not both." }}
{{- end }}
{{- $insecure := toString (dig "openShift" "route" "tls" "insecureEdgeTerminationPolicy" "Redirect" .Values.global) }}
{{- if and (dig "openShift" "route" "tls" "enabled" false .Values.global) (ne $insecure "Redirect") (ne $insecure "None") }}
{{- fail "global.openShift.route.tls.insecureEdgeTerminationPolicy must be Redirect or None." }}
{{- end }}
{{- end }}
{{- end }}
