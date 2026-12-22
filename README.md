# azure-terraform-platform

Terraform for a production-style Azure platform: VNet, AKS, Container Registry,
Key Vault and Log Analytics, deployed to `dev` and `prod` from one root module
by a GitHub Actions pipeline that authenticates with **OIDC, not client secrets**.

![Output of the checks in azure-terraform-platform](docs/images/demo.png)

*Unsafe production settings are rejected before anything is created. From the CI log, shortened.*

## Architecture

```mermaid
flowchart TB
    subgraph RG["rg-shop-&lt;env&gt;"]
        subgraph VNET["vnet 10.x.0.0/16"]
            SAKS["snet-aks /20<br/>system + user node pools"]
            SPE["snet-private-endpoints /24<br/>NSG: 443 from VNet only"]
        end
        AKS["AKS<br/>Entra ID RBAC · workload identity<br/>Cilium · Azure Policy"]
        ACR["ACR<br/>admin disabled"]
        KV["Key Vault<br/>RBAC mode"]
        LAW["Log Analytics<br/>Container Insights + audit logs"]
    end
    SAKS --- AKS
    AKS -- AcrPull (kubelet MI) --> ACR
    SPE -. prod only .- ACR
    SPE -. prod only .- KV
    AKS --> LAW
```

| | dev | prod |
|---|---|---|
| API server | public, Entra ID auth only | **private** |
| AKS tier | Free | Standard (SLA) |
| Zones | none | 1, 2, 3 |
| ACR | Basic, public | Premium, private endpoint, zone-redundant |
| Key Vault | public, no purge protection | private endpoint, purge protection |

## Repository layout

```
modules/            reusable building blocks (network, aks, registry, keyvault)
live/               single root module for all environments
  env/<env>.tfvars  environment differences, nothing else
  backend/<env>.hcl state location per environment
  tests/            terraform test with mocked providers
bootstrap/          one-off creation of the state storage account
```

## Pipeline

```mermaid
flowchart LR
    PR[Pull request] --> ST[fmt · validate · test<br/>tflint · checkov]
    ST --> PD[plan dev] & PP[plan prod]
    PD & PP --> C[plan as PR comment]
    M[merge to main] --> ST2[static checks] --> AD[apply dev] --> R{{required reviewer}} --> AP[apply prod]
```

## Design decisions

**One root module + tfvars instead of a directory per environment.** Copying `envs/dev` to
`envs/prod` is the most common layout, but it lets environments drift apart silently. Here the
code is identical by construction; the only differences are the values in `env/*.tfvars`.
Terragrunt would solve the same problem but adds a tool. Workspaces were rejected because the
backend and the credentials must differ per environment, which workspaces do not separate.

**Guardrails as variable validation.** `prod` *cannot* be planned with a public API server,
without private endpoints or without Key Vault purge protection. This uses cross-variable
validation (Terraform ≥ 1.9) and is covered by `terraform test` with mocked providers, so the
tests run in CI without any cloud credentials.

**Two identities for the pipeline.** Pull requests get a read-only *planner* identity
(Reader, state blob access, and *AKS Cluster User* because plan reads the cluster credentials).
Only `apply` on `main` gets the *contributor* identity, and the federated credential is bound to
the GitHub environment, so a pull request cannot obtain write access even if a workflow file is
changed. The identities themselves are created in
[`workload-identity-zero-secrets`](https://github.com/devdatapl/workload-identity-zero-secrets).

**Re-plan on apply instead of reusing the PR plan.** A plan from the PR can be outdated by the
time it is merged (other merges, manual drift). Applying a fresh plan from `main` is safer; the
cost is that the applied plan is not byte-identical to the reviewed one.

**AKS choices.**
- *Azure CNI Overlay + Cilium*: pods do not consume VNet IPs, and Cilium provides network
  policies and eBPF dataplane without a separate CNI install.
- *Local accounts disabled*: no static admin kubeconfig; access is Entra ID group-based.
- *Workload identity + OIDC issuer*: the basis for secret-less access from pods to Azure.
- *Kubelet identity created up front*: AcrPull is granted to a user-assigned identity that
  exists before the cluster, so the grant does not depend on a computed cluster attribute and
  survives a cluster re-creation.
- *Autoscaler owns `node_count`*: `ignore_changes` stops Terraform from fighting the autoscaler.
- *Upgrade channels* `patch` / `NodeImage`: security patches without manual work; minor
  versions remain a deliberate change.

**State.** Azure Storage with Entra ID auth (`use_azuread_auth`), shared-key access disabled,
blob versioning and a delete lock. A corrupted state can be restored from a previous version.

## Static analysis

Checkov runs with a documented skip list (`.checkov.yaml`). Most skips exist because Checkov
reads code statically and cannot see that `prod.tfvars` sets the secure value; those cases are
enforced by validation instead. The remaining skips are accepted trade-offs, each with a reason.

## Usage

```bash
az login
./bootstrap/bootstrap-state.sh                # once; put the account name into backend/*.hcl
cd live
terraform init -backend-config=backend/dev.hcl
terraform plan  -var-file=env/dev.tfvars
terraform apply -var-file=env/dev.tfvars
```

> **Cost note.** `dev` is a small cluster (around 2–3 `D2s_v5` nodes). Run `terraform destroy`
> after a demo and set a budget alert on the subscription. Host encryption requires
> `az feature register --namespace Microsoft.Compute --name EncryptionAtHost` once per
> subscription.

## Limitations and next steps

- No hub-and-spoke or Azure Firewall egress control; outbound goes through the AKS load balancer.
  A real enterprise landing zone would route egress through a central firewall.
- A private prod cluster means in-cluster deployment needs a runner inside the VNet or Argo CD
  pulling from Git (the approach used in [`gitops-kubernetes-platform`](https://github.com/devdatapl/gitops-kubernetes-platform)).
- Platform-managed disk encryption keys; customer-managed keys would add a rotation process.
- Policy as code for Azure (Azure Policy assignments via Terraform) is not included yet.
