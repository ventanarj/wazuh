#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
KUSTOMIZE_DIR="${PROJECT_ROOT}/openshift"

if ! command -v oc >/dev/null 2>&1; then
  echo "oc CLI not found. Instale a CLI do OpenShift antes de executar este script." >&2
  exit 1
fi

echo "Criando namespace wazuh (idempotente)..."
oc apply -f "${KUSTOMIZE_DIR}/namespace.yaml"

echo "Aplicando manifestos do Wazuh via kustomize..."
oc apply -k "${KUSTOMIZE_DIR}"

echo "Aguardando os pods ficarem prontos..."
oc wait --for=condition=Ready pod -l app=wazuh-indexer -n wazuh --timeout=600s
oc wait --for=condition=Ready pod -l app=wazuh-manager -n wazuh --timeout=600s
oc wait --for=condition=Available deployment/wazuh-dashboard -n wazuh --timeout=600s

echo "Implantação concluída. Para acessar o dashboard, obtenha a rota com:"
echo "  oc get route wazuh-dashboard -n wazuh -o jsonpath='{.spec.host}'"
