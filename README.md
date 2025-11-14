# Implantação do Wazuh no OpenShift

Este repositório contém um conjunto de manifestos e scripts para implantar a plataforma Wazuh (Indexer, Manager e Dashboard) em um cluster OpenShift utilizando `oc` e `kustomize`.

## Estrutura do projeto

- `openshift/`: manifestos Kubernetes/OpenShift organizados via `kustomization.yaml`.
  - `namespace.yaml`: cria o namespace dedicado `wazuh`.
  - `serviceaccounts.yaml`: service account e permissões necessárias para utilizar a SCC `privileged`.
  - `wazuh-secrets.yaml`: credenciais padrão (substitua em produção).
  - `wazuh-configmap.yaml`: configuração inicial do Wazuh Manager.
  - `wazuh-indexer-statefulset.yaml`: StatefulSet do Wazuh Indexer.
  - `wazuh-manager-statefulset.yaml`: StatefulSet do Wazuh Manager.
  - `wazuh-dashboard-deployment.yaml`: Deployment do Wazuh Dashboard.
  - `services.yaml`: serviços internos para comunicação entre os componentes.
  - `routes.yaml`: rota externa para acesso ao dashboard via TLS pass-through.
- `scripts/deploy.sh`: script utilitário para aplicar os recursos e aguardar os pods ficarem prontos.

## Pré-requisitos

1. Cluster OpenShift 4.x com contexto configurado via `oc login`.
2. CLI do OpenShift (`oc`) instalada e disponível no `PATH`.
3. Permissão para criar namespaces, PVCs e rotas no cluster.

## Passo a passo de implantação

```bash
# 1. Ajuste as credenciais e segredos conforme sua necessidade
vim openshift/wazuh-secrets.yaml

# 2. Ajuste parâmetros opcionais nos manifestos (réplicas, recursos, storage class)
vim openshift/wazuh-manager-statefulset.yaml
vim openshift/wazuh-indexer-statefulset.yaml

# 3. Aplique os manifestos usando o script
./scripts/deploy.sh

# 4. Consulte a rota do dashboard
oc get route wazuh-dashboard -n wazuh -o jsonpath='{.spec.host}'
```

## Personalizações

- Para alterar as imagens dos componentes, edite os manifestos correspondentes em `openshift/`.
- Ajuste as requisições de CPU/Memória, réplicas e opções de Java no Indexer conforme o tamanho do seu ambiente.
- Considere armazenar segredos no OpenShift Vault ou por meio de `SealedSecrets` em ambientes de produção.

## Limpeza

Para remover todos os recursos do projeto:

```bash
oc delete -k openshift/
```
