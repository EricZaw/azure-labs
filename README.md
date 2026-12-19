# azure-labs

Hands-on Azure networking labs while preparing for **AZ-900**, written from a Cisco network engineer's point of view. Each week has a lab guide and, from Week 2, the infrastructure as Terraform code.

| Week | What it covers | Guide | Code |
| --- | --- | --- | --- |
| 1 | Free account, MFA and a USD 5 budget; two-tier VNet with NSGs built in the portal; proved with Network Watcher IP flow verify; Azure-to-Cisco mapping notes | [week1](week1/README.md) | portal only |
| 2 | The Week 1 lab rebuilt as Terraform (AzureRM 5.x); same tests from the CLI; config drift demo; Azure Policy (allowed locations) and RBAC | [week2](week2/README.md) | [wk2-terraform](wk2-terraform/) |

## The lab network

One VNet with a web and an app subnet. The app subnet only accepts TCP 8080 from the web subnet: an explicit deny at priority 4000 overrides Azure's default `AllowVnetInBound` (65000), the same idea as ACL sequence numbers.

| Test (IP flow verify, inbound to `vm-app01` 10.10.2.4) | Result | Matching rule |
| --- | --- | --- |
| Web tier 10.10.1.4 → TCP 8080 | Allow | `allow-web-to-app-8080` (100) |
| Other VNet host 10.10.3.10 → TCP 8080 | Deny | `deny-vnet-in` (4000) |
| Internet 203.0.113.10 → TCP 443 | Deny | `DenyAllInBound` (65500) |

Week 1 ran in Southeast Asia (Singapore); Week 2 in Southeast Asia 3 (Johor, Malaysia). Week 2 also added an **Allowed locations** policy (only Southeast Asia 3; a resource elsewhere was refused) and an **RBAC Reader** assignment on a resource group, confirmed with Check access and removed.

## Run the Week 2 code

```powershell
cd wk2-terraform
az login
$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)
terraform init
terraform plan -out wk2.tfplan
terraform apply wk2.tfplan
# ...test...
terraform destroy
```

Needs an SSH public key at `~/.ssh/azure_lab.pub`. The VM is free-tier sized; destroy the lab the same day.

## Lessons learned

- Check the **Region** field on every resource: a VM can only join a VNet in the same region.
- Free accounts can block specific VM sizes per region (`NotAvailableForSubscription`); try another free-tier size.
- VM auto-shutdown (`Microsoft.DevTestLab/schedules`) is not yet offered in Southeast Asia 3, so the Week 2 code leaves it out.
- `terraform plan` saying "No changes" on a first run means Terraform can't see your `.tf` files.
- Azure Policy **Allowed locations** checks resources, not resource groups; RBAC controls who can act, Policy controls what can exist.
- Terraform state is never committed (see `.gitignore`).
