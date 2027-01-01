# stuttgart-things/ansible/collections/container

## INSTALL

<details><summary>INSTALL COLLECTION</summary>

```bash
COLLECTION_VERSION=25.3.607
ansible-galaxy collection install https://github.com/stuttgart-things/ansible/releases/download/sthings-container-${COLLECTION_VERSION}/sthings-container-${COLLECTION_VERSION}.tar.gz -f
```

</details>

## ROLE DEPS

| Role | Version | Description |
|------|---------|-------------|
| install-configure-docker | 2026.10.15 | Docker installation and configuration |
| install-requirements | 2025.12.12 | General requirements installation |
| install-configure-vault | 2026.09.01 | Vault integration |
| create-send-webhook | 2022.01.01 | Webhook creation |
| download-install-binary | 2025.03.27 | Binary download and installation |

## PLAYBOOKS

### Container Runtimes

| Playbook | Description |
|----------|-------------|
| `sthings.container.docker` | Install and configure Docker (with compose) |
| `sthings.container.podman` | Install Podman on Debian/Ubuntu and RHEL |
| `sthings.container.nerdctl` | Install nerdctl (v2.2.1) with containerd and buildkit |
| `sthings.container.sbx` | Install Docker Sandboxes (`docker-sbx`), add users to `kvm`, run `sandboxd` as `sbx-daemon@<user>`. Ubuntu 24.04+ with `/dev/kvm` only. Optional `sbx_state_dir` moves state off `/home`. `sbx_network_policy` (default `deny-all`: only what a kit or policy rule allows; alternatives `balanced`, `allow-all`) is set on the first daemon start; an existing policy is kept. Docker sign-in is manual (`sbx login`) unless `sbx_login=true`, with a PAT from `-e sbx_docker_username/sbx_docker_token` or Vault (`sbx_vault_secret`) |

### KIND Cluster(s)

| Playbook | Description |
|----------|-------------|
| `sthings.container.kind` | Create KIND cluster with Cilium, cert-manager and ingress-nginx. Installs docker plus the CLI set: kubectl, kind, helm, helmfile, k9s, yq (from the docker role) and crossplane + sops (added here), which together cover what `kind_machinery` shells out to. Set `install_machinery_bins=false` to skip the latter two |
| `sthings.container.kind_xplane` | Create KIND cluster for Crossplane with helmfile deployments |
| `sthings.container.kind_machinery_profile` | Extend a cilium KIND cluster into a "machinery" vSphere-VM builder (remote/become form): sops-operator + age key → openebs → tekton → waited crossplane → Configuration packages → capabilities |
| `sthings.container.kind_secrets` | Places the ONE secret that cannot come from git: the sops age key, on a cluster the caller names. Uses `kubernetes.core` only, so it runs on the stock `sthings-ansible` image, which carries no kubectl, helm or kustomize. Meant to be driven by an `AnsibleRun` from a seed — the key then travels Secret → envFrom → process environment and never lands in a CR. cert-manager, sops-secrets-operator and sops-git-secrets are deliberately NOT here: they are ordinary cluster software and belong to the platform |
| `sthings.container.kind_machinery` | Same machinery bootstrap, flat/local-testable form (hosts=localhost, connection=local, no become) — the copy proven end-to-end |
| `sthings.container.get_controlplane_ip` | Extract control plane IP from KIND cluster |

### K3s Clusters

| Playbook | Description |
|----------|-------------|
| `sthings.container.k3s` | Install K3s with Cilium CNI and cert-manager root certificate |
| `sthings.container.uninstall_k3s` | Uninstall K3s cleanly |

### Kubernetes Deployments

| Playbook | Description |
|----------|-------------|
| `sthings.container.deploy_to_k8s` | Deploy helm charts and manifests to Kubernetes using profiles |
| `sthings.container.deploy_helmfile` | Deploy using helmfile with app catalog support |
| `sthings.container.helm_config` | Configure helm repositories and plugins |
| `sthings.container.helm` | Deploy individual helm charts with templating |
| `sthings.container.manifests` | Create and apply Kubernetes manifests from templates |

### Dagger

| Playbook | Description |
|----------|-------------|
| `sthings.container.dagger` | Deploy Dagger engine container (v1.0.1) with custom CA support. Replaces all running `dagger-engine-*` containers |

### Edge / Composite

| Playbook | Description |
|----------|-------------|
| `sthings.container.provision_edge` | Full edge cluster provisioning (KIND or K3s + Headlamp + Loki + Promtail + Grafana + Homerun + Redis) |
| `sthings.container.send_events_homerun` | Send mock events to Homerun app and probe test URLs |
| `sthings.container.redis_setup` | Setup Redis port-forward and create RedisSearch index |
| `sthings.container.homerun2_led_catcher_pi` | Install homerun2-led-catcher on a Raspberry Pi with a HUB75 matrix: boot config, audio blacklist, venv with rpi-rgb-led-matrix, systemd unit, `/healthz` check. Needs `-e led_api_token=…` (standalone) or `led_redis_addr` (led/full/web). Optional: `led_profile_src` (a profile on the controller, kept in sync) `led_ui_stream_presets` (the simulator's stream buttons) and `led_base_path` (a URL prefix such as `/matrix` behind homerun2-portal) |

### LLM

| Playbook | Description |
|----------|-------------|
| `sthings.container.ollama_gpu` | Ollama on an NVIDIA GPU (Ubuntu; a Harvester VM with the GPU passed through, or bare metal): checks the GPU is on the PCI bus, installs the driver with open kernel modules (`nvidia_driver_version`, default 580, >= 570 for RTX 50xx), reboots only when it changed, keeps the driver packages out of unattended-upgrades (`nvidia_block_unattended`, default true: an automatic driver update under the loaded module sends Ollama/llama-server silently to the CPU; update by hand and reboot), unpacks Ollama `ollama_version` to `/usr` as a systemd service (`/etc/default/ollama`: `OLLAMA_CONTEXT_LENGTH` 16384, `OLLAMA_KEEP_ALIVE=-1`, 2 models loaded), pulls `ollama_models` (default `gemma3:12b`, `bge-m3`) and verifies one chat and one embedding call through the OpenAI-compatible `/v1` API plus `ollama ps` on the GPU. `ollama_require_gpu=false` for a CPU-only run |
| `sthings.container.llama_server_gpu` | llama-server from the PrismML llama.cpp fork (needed for the ternary Bonsai GGUFs, which stock llama.cpp/Ollama cannot load) next to Ollama on the same GPU host; run after `ollama_gpu`, which installs the driver. Unpacks the prebuilt CUDA release `llama_server_release` (default `prism-b12220-41c86f7`, CUDA `llama_server_cuda` 12.8) to `/opt/llama-prism`, downloads the GGUF from `llama_server_model_repo` (default `prism-ml/Ternary-Bonsai-2.5-27B-GGUF`, file picked by `llama_server_model_suffix`, default `-PTQ1_0-mtp.gguf`), runs it as a systemd service on `:8080` with the model id `llama_server_alias` (`bonsai-27b`), 32k context, thinking off (`llama_server_thinking`), MTP speculative decoding for `-mtp` files, and verifies `/v1/models`, one chat call and the process on the GPU. With `ollama_gpu`, `ollama_models: [bge-m3]` alone keeps Ollama for embeddings only |

### Tools

| Playbook | Description |
|----------|-------------|
| `sthings.container.tools` | Install CLI tools for Kubernetes and cloud-native workflows |
| `sthings.container.kargo` | Install the Kargo CLI (single binary, sha256-verified), pinned to the Kargo server's version. Part of `sthings.baseos.dev`, not of the runner tool chain |

## HELM PROFILES

Profiles are used with `sthings.container.deploy_to_k8s -e profile=<name>`:

### KIND Profiles

| Profile | Description |
|---------|-------------|
| `cilium-kind` | Cilium CNI with L2 announcements and LB IP pool |
| `cert-manager-kind` | cert-manager with self-signed ClusterIssuer |
| `ingress-nginx-kind` | ingress-nginx with NodePort and hostPort |
| `awx-operator-kind` | AWX operator with AWX instance and ingress |

### K3s Profiles

| Profile | Description |
|---------|-------------|
| `argo-cd-k3s` | ArgoCD (v7.6.8) with ingress |
| `ingress-nginx-k3s` | ingress-nginx with hostNetwork |

### K8s Profiles

| Profile | Description |
|---------|-------------|
| `cert-manager` | cert-manager (v1.17.1) |
| `ingress-nginx` | ingress-nginx (v4.10.1) |
| `rancher` | Rancher cluster manager (v2.8.5) |
| `headlamp` | Headlamp Kubernetes dashboard (v0.33.0) |
| `grafana` | Grafana monitoring (v7.3.9) with persistence and ingress |
| `loki` | Loki log aggregation (v6.31.0) in SingleBinary mode |
| `promtail` | Promtail log collector (v6.17.0) |
| `homerun-base-stack` | Homerun app with Redis, generic-pitcher and text-catcher |

## TOOLS (installed by `sthings.container.tools`)

| Tool | Version |
|------|---------|
| kubectl | v1.35.0 |
| helm | 4.1.3 |
| helmfile | 1.4.1 |
| k9s | 0.50.18 |
| kubectx, kubens | 0.11.0 |
| kind | 0.31.0 |
| cilium-cli | 0.19.2 |
| dagger | 1.0.1 |
| skopeo | 1.22.0 |
| velero | 1.18.0 |
| argocd | 3.3.3 |
| flux | 2.8.2 |
| tkn | 0.44.0 |
| vcluster | 0.32.1 |
| kubectl-slice | 1.4.2 |
| glab | 1.89.0 |
| vals | 0.43.7 |

## KARGO CLI (`sthings.container.kargo`)

Pinned to the version of the Kargo server on machinery-dev (1.12; `kargo_version` follows the Kargo chart, see `renovate.json`). Installed on dev VMs by `sthings.baseos.dev` (stuttgart-things/stuttgart-things#5230).

**Login from the CLI: to follow.** Until then, use the UI (https://kargo.machinery-dev.sthings-vsphere.labul.sva.de).

```bash
kargo version --client
kargo verify stage machinery-dev --project kargo-machinery
kargo get freight --project kargo-machinery
kargo promote --project kargo-machinery --freight <freight> --stage machinery-dev
```

**Not in the runner tool chain** (`sthings.container.tools`, which the create-vm template's `runner_toolchain` installs): no workflow calls the CLI. Promotions are done by the Kargo controller, which commits and opens its own pull requests. And the planned login is interactive SSO, so a runner would need a long-lived Kargo token on a host shared by all repos. When a workflow does need a promote step, add `sthings.container.kargo` to the runner plays and give that job a scoped token.

## USAGE

<details><summary>INSTALL CONTAINER RUNTIMES</summary>

```bash
# Install Docker
ansible-playbook sthings.container.docker -vv \
-e target_host=all \
-i /tmp/hosts

# Install Podman
ansible-playbook sthings.container.podman -vv \
-e target_host=all \
-i /tmp/hosts

# Install nerdctl
ansible-playbook sthings.container.nerdctl -vv \
-e target_host=all \
-i /tmp/hosts

# Install Docker Sandboxes (sbx), state on /var instead of /home
ansible-playbook sthings.container.sbx -vv \
-e target_host=all \
-e sbx_state_dir=/var/lib/sbx \
-i /tmp/hosts
# then, as the user on the host: sbx login

# Docker sign-in via the play (off by default): PAT as extra vars ...
ansible-playbook sthings.container.sbx -vv \
-e target_host=all \
-e sbx_login=true \
-e sbx_docker_username=<user> \
-e sbx_docker_token=<pat> \
-i /tmp/hosts

# ... or from Vault (KV v2, keys username + token; approle via
# VAULT_ADDR / VAULT_ROLE_ID / VAULT_SECRET_ID)
ansible-playbook sthings.container.sbx -vv \
-e target_host=all \
-e sbx_login=true \
-e sbx_vault_secret=apps/data/docker-sbx \
-i /tmp/hosts
```

</details>

<details><summary>CREATE KIND CLUSTER</summary>

```bash
ansible-playbook sthings.container.kind -vv \
-e kind_cluster_name=dev1 \
-e kubectl_version=1.35.0 \
-e provision_cluster=true \
-e ansible_user=sthings \
-i /tmp/hosts \
-vv
```

</details>

<details><summary>CREATE XPLANE KIND CLUSTER</summary>

```bash
ansible-playbook sthings.container.kind_xplane -vv \
-e target_host=all \
-e ansible_user=sthings \
-i /tmp/hosts
```

</details>

<details><summary>DEPLOY DAGGER ENGINE</summary>

```bash
ansible-playbook sthings.container.dagger -vv \
-e target_host=all \
-i /tmp/hosts
```

</details>

<details><summary>INSTALL K3S CLUSTER</summary>

```bash
ansible-playbook sthings.container.k3s -vv \
-e target_host=all \
-i /tmp/hosts

# Uninstall K3s
ansible-playbook sthings.container.uninstall_k3s -vv \
-e target_host=all \
-i /tmp/hosts
```

</details>

<details><summary>DEPLOY TO KUBERNETES (HELM PROFILES)</summary>

```bash
# Deploy Cilium on KIND cluster
ansible-playbook sthings.container.deploy_to_k8s \
-e profile=cilium-kind \
-e state=present \
-e path_to_kubeconfig=/home/sthings/.kube/kind1 \
-e target_host=all \
-i /tmp/hosts -vv

# Deploy cert-manager on KIND cluster
ansible-playbook sthings.container.deploy_to_k8s \
-e profile=cert-manager-kind \
-e state=present \
-e path_to_kubeconfig=/home/sthings/.kube/kind1 \
-e target_host=all \
-i /tmp/hosts -vv

# Deploy ingress-nginx on K3s
ansible-playbook sthings.container.deploy_to_k8s \
-e profile=ingress-nginx-k3s \
-e state=present \
-e path_to_kubeconfig=/etc/rancher/k3s/k3s.yaml \
-e target_host=all \
-i /tmp/hosts -vv

# Deploy ArgoCD on K3s
ansible-playbook sthings.container.deploy_to_k8s \
-e profile=argo-cd-k3s \
-e state=present \
-e ingress_host=argocd.example.com \
-e path_to_kubeconfig=/etc/rancher/k3s/k3s.yaml \
-e target_host=all \
-i /tmp/hosts -vv

# Deploy Rancher
ansible-playbook sthings.container.deploy_to_k8s \
-e profile=rancher \
-e state=present \
-e hostname=rancher \
-e domain=example.com \
-e password=admin \
-e path_to_kubeconfig=/home/sthings/.kube/config \
-e target_host=all \
-i /tmp/hosts -vv

# Deploy monitoring stack (Grafana + Loki + Promtail)
ansible-playbook sthings.container.deploy_to_k8s \
-e profile=loki -e state=present \
-e path_to_kubeconfig=/home/sthings/.kube/config \
-e target_host=all -i /tmp/hosts -vv

ansible-playbook sthings.container.deploy_to_k8s \
-e profile=promtail -e state=present \
-e path_to_kubeconfig=/home/sthings/.kube/config \
-e target_host=all -i /tmp/hosts -vv

ansible-playbook sthings.container.deploy_to_k8s \
-e profile=grafana -e state=present \
-e hostname=grafana -e domain=example.com \
-e path_to_kubeconfig=/home/sthings/.kube/config \
-e target_host=all -i /tmp/hosts -vv

# Deploy Headlamp dashboard
ansible-playbook sthings.container.deploy_to_k8s \
-e profile=headlamp \
-e state=present \
-e hostname=headlamp \
-e domain=example.com \
-e path_to_kubeconfig=/home/sthings/.kube/config \
-e target_host=all \
-i /tmp/hosts -vv

# Deploy AWX operator on KIND
ansible-playbook sthings.container.deploy_to_k8s \
-e profile=awx-operator-kind \
-e state=present \
-e path_to_kubeconfig=/home/sthings/.kube/kind1 \
-e target_host=all \
-i /tmp/hosts -vv
```

</details>

<details><summary>DEPLOY HELMFILE</summary>

```bash
# Use app catalog defaults
ansible-playbook sthings.container.deploy_helmfile \
-e profile=catalog \
-e kubeconfig_path=~/.kube/config \
-e target_host=all \
-i /tmp/hosts -vv

# Override specific apps
ansible-playbook sthings.container.deploy_helmfile \
-e profile=catalog \
-e enable_cilium=true \
-e enable_cert_manager=true \
-e enable_crossplane=false \
-e kubeconfig_path=~/.kube/config \
-e target_host=all \
-i /tmp/hosts -vv
```

</details>

<details><summary>INSTALL TOOLS</summary>

```bash
ansible-playbook sthings.container.tools -vv \
-i /tmp/hosts
```

</details>

<details><summary>PROVISION EDGE CLUSTER</summary>

```bash
# Provision full edge stack (KIND + monitoring + Homerun)
ansible-playbook sthings.container.provision_edge -vv \
-e cluster_type=kind \
-e k8s_cluster_name=edge-dev \
-e headlamp_domain=example.com \
-e grafana_domain=example.com \
-i /tmp/hosts

# Provision with K3s instead of KIND
ansible-playbook sthings.container.provision_edge -vv \
-e cluster_type=k3s \
-e k8s_cluster_name=edge-dev \
-i /tmp/hosts
```

</details>
