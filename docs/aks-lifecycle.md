# AKS versions, upgrades and ingress

Checked against Microsoft documentation in December 2026. Dates move, so confirm them on the linked
pages before planning a change.

## Kubernetes versions

| Version | Community support ends | LTS support ends (Premium tier) |
|---|---|---|
| 1.37 | Oct 2027 | Oct 2028 |
| 1.36 | Jun 2027 | Jun 2028 |
| 1.35 | Mar 2027 | Mar 2028 |
| 1.34 | Nov 2026 (ended) | Nov 2027 |

Source: [Supported Kubernetes versions in AKS](https://learn.microsoft.com/en-us/azure/aks/supported-kubernetes-versions).

## How this module upgrades

- `kubernetes_version` applies when the cluster is created. Terraform ignores later changes to it, so
  auto-upgrades do not show up as drift.
- The default `automatic_upgrade_channel = "patch"` stays on the same minor version. **It does not
  move the cluster to a new minor**, so a cluster left alone runs out of support.
- To change minor version, either set the channel to `stable`, or run a planned
  `az aks upgrade --kubernetes-version <minor>` after checking for removed APIs.
- Node images follow `node_os_upgrade_channel` (`NodeImage` by default).

## Node OS

`os_sku = "AzureLinux"` runs Azure Linux 3.0 on every version in the table. Azure Linux 2.0 lost
support on 30 November 2025, and its node images were scheduled for removal on 31 October 2026, after
which those pools cannot scale. Upgrade any older pool before relying on the autoscaler.

## Ingress

This module does not install an ingress controller. For new clusters, avoid NGINX-based options:

- Upstream Ingress-NGINX maintenance ended in March 2026.
- Microsoft's support for managed NGINX in the application routing add-on ran through November 2026,
  limited to critical security patches.

The replacement is the add-on's Gateway API implementation, with `gatewayClassName: approuting-istio`:

```sh
az aks update --resource-group <rg> --name <cluster> --enable-gateway-api --enable-app-routing-istio
```

Check these limits first:

- It cannot run alongside the Istio service mesh add-on.
- It has no rate limiting, Lua scripts, or request header and body size limits.
- The azurerm 4.81 provider has no argument for it. Microsoft's Terraform example uses the `azapi` provider.

Sources: [Application routing with Gateway API](https://learn.microsoft.com/azure/aks/app-routing-gateway-api),
[Migration guide](https://learn.microsoft.com/azure/aks/app-routing-migration),
[AKS blog on Ingress-NGINX](https://blog.aks.azure.com/2025/11/13/ingress-nginx-update).

## Outbound access

From the network API version released after 31 March 2026, subnets in new VNets are private by default.
Terraform providers can pin an older API version, so the default is not dependable in code. The
workload and additional hub subnets here set `default_outbound_access_enabled = false` explicitly, and
AKS egress goes through the hub firewall.

Source: [Default outbound access in Azure](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access).
