# A Kubernetes cluster with the Tailscale Operator deployed

This repo guides you through how to implement access to Kubernetes resources using Tailscale including all the source code and configuration required to reproduce the deployment. All resources and configuration are available as infrastructure as code.

The Tailscale Kubernetes Operator provides secure connectivity for your Kubernetes clusters. 

Imagine you have multiple applications (services) running inside a Kubernetes cluster, and you need to give users and agents private access to those applications with a Zero trust approach (always verify, never trust), end to end encrypted and without exposing anything to the internet.

> [!TIP]
> While this example repo is tailored to a specific use-case, be sure to check out the official [Tailscale Quickstart tutorial for the Tailscale Kubernetes Operator](https://tailscale.com/docs/kubernetes-operator/quickstart). Alternatively, have your [AI agent perform the steps for you.](https://tailscale.com/docs/features/tailscale-skill)

## Why the Tailscale Operator
Exposes Kubernetes services with an identity-based approach, in a highly available manner, with zero public ingress and no VPNs, bastions/jumpboxes to manage.

## Why Terraform and Helm
Allows developers to adopt IaC end to end. Keeps the Tailnet policy, oauth, tag setup and cluster deployment as code making it reproducable, reviewable in Git and easy for a customer team to deploy.

## Why kind for the Kubernetes cluster
Allows a user to spin up this whole stack locally in minutes, without the need for deploying cloud infrastructure, all while operator and manifests can be carried over to AWS, GCP, DigitalOcean etc.

## Architecture Diagram

![Architecture diagram](/architecture.excalidraw.png)

## Components used:
- Tailscale
- [Tailscale Kubernetes Operator](https://tailscale.com/docs/kubernetes-operator)
- Terraform
- Helm
- Kubernetes Cluster
- [kind](https://kind.sigs.k8s.io/#installation-and-usage) (optional)

### Prerequisites

- A Tailscale API key [generate here](https://login.tailscale.com/admin/settings/keys)

## Step 1 - Create the Kubernetes Cluster (optional)

This step is optional if you already have a k8s cluster, however if you need a temporary, super simple way to create a k8s cluster to test this deployment, [kind](https://kind.sigs.k8s.io/) is a tool for running local Kubernetes clusters using Docker container nodes.

### Create the cluster

```bash
kind create cluster --config cluster/kind.yaml
```

### Verify

```bash
kubectl get nodes
NAME                          STATUS   ROLES           AGE   VERSION
tailscale-fde-control-plane   Ready    control-plane   30s   v1.37.0
tailscale-fde-worker          Ready    <none>          15s   v1.37.0
tailscale-fde-worker2         Ready    <none>          15s   v1.37.0
```

### Delete the cluster (after you're done!)

```bash
kind delete cluster --name tailscale-fde
```

## Step 2 - Tags and OAuth credentials

The [operator install guide](https://tailscale.com/docs/kubernetes-operator/install-operator#configure-tags-and-oauth-credentials) adds tags in Access controls and an OAuth client in the admin console. Here, Terraform does the same thing from `terraform/`.

Terraform will:

- Apply `tailscale_acl`
- Create `tailscale_oauth_client`

### Set credentials

Edit `.env` and set `TAILSCALE_API_KEY`.

> [!TIP]
> Saving credentials to disk is insecure, use something like [1Password Environments](https://1password.com/blog/1password-environments-env-files-public-beta) instead

### Initialize Terraform

```bash
cd terraform && terraform init
```

### Plan and apply

```bash
terraform plan
terraform apply
```

### Read OAuth values for Helm

```bash
terraform output -raw kubernetes_operator_oauth_client_id
terraform output -raw kubernetes_operator_oauth_client_secret
```

Use those as `oauth.clientId` and `oauth.clientSecret` when you install the operator.

## Step 3 - Install the Tailscale Operator

### Install

```bash
helmfile apply
```

### Verify

```bash
kubectl get pods -n tailscale
```

```
NAME                        READY   STATUS    RESTARTS   AGE
operator-5fbbbcf6c6-4rgqh   1/1     Running   0          55m
```

## Step 4 - Grant specific users access to specific resources

### Deploy some example HTTPS applications to the Kubernetes Cluster

We will deploy two applications (https endpoints) to the Kubernetes cluster and then scope access to users who belong to a certain group.

In this example, IT Admins can access both the admin panel and user dashboard. Developers can only access the user dashboard.

### What are we deploying?

 - A couple of pods running image: hashicorp/http-echo:1.0.0
 - A couple of services for those pods
 - A Tailscale 'ProxyGroup' - multiple ingress proxy replicas
 - Tailscale ingress for those services.

### Deploy the resources

```bash
kubectl apply -f workloads/namespace.yaml
kubectl apply -f workloads/user-dashboard.yaml
kubectl apply -f workloads/admin-panel.yaml
kubectl apply -f workloads/ingress-proxygroup.yaml
kubectl get svc -n demo -w
```

### Assign users to groups

- In the [tailnet policy file](https://tailscale.com/docs/reference/syntax/policy-file) example in this repo (terraform/policy.hujson) we have already defined the following groups: it-admin, developer.
- Add yourself to the group and `terraform apply`

```json
  "groups": {
    "group:developer": [
      "example-user@github",
    ],
```

### Check the Magic DNS name

```bash
k get ingress -n demo
```

### Verify access

```bash
curl "https://user-dashboard.<tailnet>.ts.net"
I am the user dashboard
```

```bash
curl "https://admin-panel.<tailnet>.ts.net"
curl: (6) Could not resolve host
```

## What to add with more time

 - CI/CD Examples
 - No more static oauth client secrets ([Workload identity federation](https://tailscale.com/docs/kubernetes-operator/manage-and-configure/workload-identity-federation))
 - Terraform for helm deployments - better end to end create and destroy
 - Additional Tailscale resource examples
 - Setup dependancy updates for this repo
 - [Highly available ingress](https://tailscale.com/docs/kubernetes-operator/ingress#high-availability-ha-ingress)
