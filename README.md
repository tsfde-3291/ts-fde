# A Kubernetes cluster with the Tailscale Operator deployed

If you have multiple applications (services) running inside a Kubernetes cluster, and you need to give users and agents private access to those applications with a Zero trust approach (always verify, never trust), end to end encrypted and without exposing anything to the internet, this guide is for you.

The Tailscale Kubernetes Operator provides secure connectivity for your Kubernetes clusters. 

This repository guides you through how to implement access using Tailscale including all the source code and configuration required to reproduce the deployment.

> [!TIP]
> While this example repo is tailored to a specific use-case, be sure to check out the official [Tailscale Quickstart tutorial for the Tailscale Kubernetes Operator](https://tailscale.com/docs/kubernetes-operator/quickstart)

## Architecture Diagram

## Components used:
- Tailscale
- Kubernetes Cluster
- [kind](https://kind.sigs.k8s.io/#installation-and-usage) (optional)
- [Tailscale Kubernetes Operator](https://tailscale.com/docs/kubernetes-operator)

## Step 0 - Create Tailscale Configure tags and OAuth credentials for the operator
https://tailscale.com/docs/kubernetes-operator/install-operator#configure-tags-and-oauth-credentials



## Step 1 - Create the Kubernetes Cluster (optional)

This step is optional if you already have a k8s cluster, however if you need a temporary, super simple way to create a k8s cluster to test this deployment, [KIND](https://kind.sigs.k8s.io/) is a tool for running local Kubernetes clusters using Docker container nodes.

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

### Delete the cluster

```bash
kind delete cluster --name tailscale-fde
```
