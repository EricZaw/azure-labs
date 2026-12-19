# Week 2: Terraform rebuild and Azure guardrails (AZ-900)

Eric Zaw · December 2026

## At a glance

This week you rebuild the Week 1 network as Terraform code, then add two guardrails in the portal: a policy that only allows Southeast Asia 3, and a read-only role assignment. You also finish the second AZ-900 domain on Learn. Budget about 7 hours in short sessions; expected Azure cost is a few US cents, because the VM runs for about an hour and is destroyed the same day.

The region policy is a direct fix for last week's Malaysia West mix-up: after this week, Azure itself refuses to create lab resources anywhere else.

| Session | Task | Time |
| --- | --- | --- |
| 1 | Step 1: close out Week 1 | 45 min |
| 2 | Step 2: Learn, compute and storage modules | 1.5 h |
| 3 | Step 2: Learn, identity and governance modules | 1.5 h |
| 4 | Step 3: install tools, write the Terraform files | 1.5 h |
| 5 | Step 3: plan, apply, verify, destroy | 1 h |
| 6 | Step 4: region policy and RBAC in the portal | 45 min |

**Done when:**

- [ ] Week 1 Cisco notes written, practice assessment taken once
- [ ] Learn modules in Step 2 complete
- [x] `terraform apply` builds the lab, IP flow verify gives the same 3 results as Week 1 (from the CLI this time), `terraform destroy` removes it
- [x] Lab code pushed to a GitHub repo `azure-labs` with a README and both lab guides
- [x] Region policy proven: a test resource in Malaysia West is refused
- [x] Reader role assigned, confirmed in Check access, then removed

## Results

The lab and guardrails were completed on 19 December 2026, in **Southeast Asia 3** (`southeastasia3`, Johor, Malaysia) rather than Southeast Asia, on a Windows PC. Terraform built 13 resources, the three tests matched Week 1, and the lab was destroyed the same day. Code and both guides are in [github.com/EricZaw/azure-labs](https://github.com/EricZaw/azure-labs).

| Check | Result |
| --- | --- |
| `terraform apply` | 13 resources created; VM `vm-app01` at `10.10.2.4` |
| Test 1: web tier to app, TCP 8080 | Allow, `allow-web-to-app-8080` |
| Test 2: other VNet host to app, TCP 8080 | Deny, `deny-vnet-in` |
| Test 3: internet to app, TCP 443 | Deny, `DenyAllInBound` |
| `terraform destroy` | `az group exists -n rg-wk2-lab` returned `false` |
| Allowed locations policy | Resource outside Southeast Asia 3 refused |
| RBAC Reader on a resource group | Assigned, confirmed, removed |

What went differently from the plan, and the fix now written into the steps below:

- **VM auto-shutdown isn’t offered in Southeast Asia 3** (`Microsoft.DevTestLab/schedules`, error `LocationNotAvailableForResourceType`). The shutdown block was removed from `vm.tf`, so destroying the lab the same day is the only safety net there.
- **`terraform plan` said “No changes” on the first run** because the `.tf` files weren’t saved in the folder Terraform was run from. A real first plan shows `Installing hashicorp/azurerm` during `init` and **Plan: 13 to add**.
- **The `.gitignore` lines were typed as commands** in PowerShell. Step 3b now writes the file with one command.
- **Git took the example email** from the doc. Step 3b now uses a placeholder that must be replaced.
- **The Network Watcher is named `NetworkWatcher_southeastasia3`.** That name is the region’s, not a zone.

## Step 1: Close out Week 1

Three small jobs finish Week 1 before anything new.

1. **Cost check (5 min).** Portal search **Cost Management** > **Cost analysis**, scope your subscription, range **Last 7 days**. Expect USD 0.00 to a few cents. Cost data lags 8 to 24 hours, so check the day after your lab.
2. **Cisco mapping notes (30 min).** Rewrite the Week 1 table in your own words. Add what you saw yourself: the deny at 4000 beating AllowVnetInBound at 65000, and HTTPS allowed on `nsg-web` but denied into the app subnet because NSGs apply per subnet, like an ACL on one interface.
3. **Practice assessment (10 min).** Take the free official AZ-900 practice assessment once. Write every question you miss into your "missed" list; don't worry about the score yet.

## Step 2: Microsoft Learn modules

These finish the architecture and services domain and start management and governance, which together are well over half the exam ([AZ-900 study guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-900)). Microsoft now teaches compute and networking in one module; you covered the networking half in Week 1, so read its compute units and skim the rest.

| Order | Module | Why it matters for you |
| --- | --- | --- |
| 1 | [Describe Azure compute and networking services](https://learn.microsoft.com/en-us/training/modules/describe-azure-compute-networking-services/), compute units | VMs vs containers vs Functions, and public vs private endpoints |
| 2 | [Describe Azure storage services](https://learn.microsoft.com/en-us/training/modules/describe-azure-storage-services/) | Redundancy options (LRS, ZRS, GRS) are heavily tested |
| 3 | [Describe Azure identity, access, and security](https://learn.microsoft.com/en-us/training/modules/describe-azure-identity-access-security/) | Entra ID, RBAC, Zero Trust, defence in depth: Step 4 puts RBAC into practice |
| 4 | [Describe features and tools in Azure for governance and compliance](https://learn.microsoft.com/en-us/training/modules/describe-features-tools-azure-for-governance-compliance/) | Azure Policy and resource locks: Step 4 puts Policy into practice |
| 5 | [Describe features and tools for managing and deploying Azure resources](https://learn.microsoft.com/en-us/training/modules/describe-features-tools-manage-deploy-azure-resources/) | Infrastructure as code: Step 3 is this module done for real |
| Week 3 | Rest of [Describe Azure management and governance](https://learn.microsoft.com/en-us/training/paths/describe-azure-management-governance/): cost management, monitoring |  |

Keep adding missed knowledge-check questions to your "missed" list.

## Step 3: Rebuild the Week 1 lab as Terraform code

You build exactly the Week 1 lab again, but from code: same VNet, subnets, NSG rules and VM, in a new resource group `rg-wk2-lab`. Then you prove it with the same three IP flow tests, this time from the command line, and delete it all with one command. For a network engineer this is the step that matters most: the NSG rules become reviewable text, like a router config in Git.

The code uses Terraform's AzureRM provider 5.x, which went GA in July 2026 ([announcement](https://www.hashicorp.com/blog/terraform-azurerm-provider-50-now-generally-available)). Expected cost: a few US cents for the VM's hour, covered by the credit and the free VM hours.

All commands in this step are for **PowerShell on Windows 10 or 11**. Use your own PC, not a work one. Run them in Windows Terminal, or in VS Code’s built-in terminal (**Terminal** > **New Terminal**).

**3a. Install the tools** (20 min)

1. Install the four tools with `winget`:

```powershell
winget install -e --id Microsoft.AzureCLI
winget install -e --id Hashicorp.Terraform
winget install -e --id Git.Git
winget install -e --id Microsoft.VisualStudioCode
```

2. Close the terminal and open a new one, so it picks up the new programs. Check each one answers:

```powershell
az version; terraform version; git --version
```

3. In VS Code, open **Extensions** (Ctrl+Shift+X) and install **HashiCorp Terraform**, which colours and checks `.tf` files.
4. Sign in with your personal account (the same one as the portal) and point Terraform at your subscription:

```powershell
az login
az account show --query "{name:name, id:id}" -o table
$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)
```

The last line lasts only for that terminal window. To keep it for every new window, run `setx ARM_SUBSCRIPTION_ID (az account show --query id -o tsv)` once, then open a new terminal.

5. Register the three Azure services the code uses. AzureRM 5.x no longer registers them for you ([provider docs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs#resource-provider-registrations)). Each takes about a minute; run the last line until all three show `Registered`:

```powershell
az provider register --namespace Microsoft.Network
az provider register --namespace Microsoft.Compute
az provider register --namespace Microsoft.DevTestLab
az provider list --query "[?namespace=='Microsoft.Network' || namespace=='Microsoft.Compute' || namespace=='Microsoft.DevTestLab'].{ns:namespace, state:registrationState}" -o table
```

`Microsoft.DevTestLab` runs VM auto-shutdown. The Southeast Asia 3 code doesn’t use it, but registering it does no harm.

**3b. Make a folder, a Git repo and an SSH key** (10 min)

```powershell
mkdir -Force ~\azure-labs\wk2-terraform | Out-Null
cd ~\azure-labs
git init
git config --global user.name "Eric Zaw"
git config --global user.email "YOUR-GITHUB-EMAIL"   # replace with your GitHub email before running
git config --global core.autocrlf true
mkdir -Force ~\.ssh | Out-Null
ssh-keygen -t ed25519 -f $HOME\.ssh\azure_lab -C azure-lab
```

When `ssh-keygen` asks for a passphrase, press Enter twice. It creates `azure_lab` (private, keep it) and `azure_lab.pub` (public, goes to the VM) in `C:\Users\<you>\.ssh`.

Create the `.gitignore` before any Terraform run. The state file holds every detail of what you built, so it never goes to GitHub. Paste this whole block into PowerShell in `~\azure-labs`; it writes the file in one go (the lines inside are file contents, not commands):

```powershell
@"
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
*.tfplan
crash.log
"@ | Set-Content -Encoding ascii .gitignore
Get-Content .gitignore
```

The last line prints the file back so you can check it has the six lines.

**3c. Write the code** (45 min)

Type these in rather than pasting where you can; reading each block against the Week 1 portal steps is the learning. All five files go in `C:\Users\<you>\azure-labs\wk2-terraform`: in VS Code use **File** > **Open Folder**, pick that folder, and create each file with the **New File** icon.

`versions.tf` pins the tools:

```hcl
terraform {
  required_version = ">= 1.9"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}

provider "azurerm" {
  features {}
  # subscription_id comes from ARM_SUBSCRIPTION_ID (step 3a)
}
```

`variables.tf` holds what you might change:

```hcl
variable "location" {
  type    = string
  default = "southeastasia3" # Southeast Asia 3, Johor, Malaysia
}

variable "vm_size" {
  description = "Free-tier sizes to try in order: Standard_B2ats_v2, Standard_B1s"
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/azure_lab.pub"
}
```

`network.tf` is the Week 1 steps 3a to 3c. The NSG rules sit beside each NSG, like an ACL under an interface:

```hcl
resource "azurerm_resource_group" "lab" {
  name     = "rg-wk2-lab"
  location = var.location
}

resource "azurerm_virtual_network" "lab" {
  name                = "vnet-wk2"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = ["10.10.0.0/16"]
}

resource "azurerm_subnet" "web" {
  name                            = "snet-web"
  resource_group_name             = azurerm_resource_group.lab.name
  virtual_network_name            = azurerm_virtual_network.lab.name
  address_prefixes                = ["10.10.1.0/24"]
  default_outbound_access_enabled = false # private subnet, as in Week 1
}

resource "azurerm_subnet" "app" {
  name                            = "snet-app"
  resource_group_name             = azurerm_resource_group.lab.name
  virtual_network_name            = azurerm_virtual_network.lab.name
  address_prefixes                = ["10.10.2.0/24"]
  default_outbound_access_enabled = false
}

resource "azurerm_network_security_group" "web" {
  name                = "nsg-web"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
}

resource "azurerm_network_security_rule" "allow_https_internet" {
  name                        = "allow-https-internet"
  resource_group_name         = azurerm_resource_group.lab.name
  network_security_group_name = azurerm_network_security_group.web.name
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_address_prefix       = "Internet"
  source_port_range           = "*"
  destination_address_prefix  = "*"
  destination_port_range      = "443"
}

resource "azurerm_network_security_group" "app" {
  name                = "nsg-app"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
}

resource "azurerm_network_security_rule" "allow_web_to_app" {
  name                        = "allow-web-to-app-8080"
  resource_group_name         = azurerm_resource_group.lab.name
  network_security_group_name = azurerm_network_security_group.app.name
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_address_prefix       = "10.10.1.0/24"
  source_port_range           = "*"
  destination_address_prefix  = "*"
  destination_port_range      = "8080"
}

resource "azurerm_network_security_rule" "deny_vnet_in" {
  name                        = "deny-vnet-in"
  resource_group_name         = azurerm_resource_group.lab.name
  network_security_group_name = azurerm_network_security_group.app.name
  priority                    = 4000
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "*"
  source_address_prefix       = "VirtualNetwork"
  source_port_range           = "*"
  destination_address_prefix  = "*"
  destination_port_range      = "*"
}

resource "azurerm_subnet_network_security_group_association" "web" {
  subnet_id                 = azurerm_subnet.web.id
  network_security_group_id = azurerm_network_security_group.web.id
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}
```

`vm.tf` is Week 1 step 3d. The private IP is fixed at `10.10.2.4` so the tests below never need editing:

```hcl
resource "azurerm_network_interface" "app01" {
  name                = "nic-vm-app01"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.app.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.10.2.4"
  }
}

resource "azurerm_linux_virtual_machine" "app01" {
  name                  = "vm-app01"
  location              = azurerm_resource_group.lab.location
  resource_group_name   = azurerm_resource_group.lab.name
  size                  = var.vm_size
  admin_username        = "azureuser"
  network_interface_ids = [azurerm_network_interface.app01.id]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  boot_diagnostics {} # managed storage, as in Week 1
}

# No auto-shutdown: Microsoft.DevTestLab/schedules is not offered in southeastasia3.
# Destroy the lab the same day instead.
```

`outputs.tf` prints what the tests need:

```hcl
output "resource_group" {
  value = azurerm_resource_group.lab.name
}

output "vm_private_ip" {
  value = azurerm_network_interface.app01.private_ip_address
}
```

**3d. Plan, then apply** (15 min)

```bash
cd ~/azure-labs/wk2-terraform
terraform init       # downloads the AzureRM provider
terraform fmt        # tidies spacing
terraform validate   # catches typos before Azure sees anything
terraform plan -out wk2.tfplan
```

During `init` you should see `Installing hashicorp/azurerm v5...`. If you don’t, and `plan` says **No changes**, Terraform can’t see your code: run `dir` and check for the five `.tf` files with sizes above 0, saved in this folder (not `network.tf.txt`, not unsaved in VS Code).

Read the plan before you apply. It should end with **Plan: 13 to add, 0 to change, 0 to destroy**, and every `location` should say `southeastasia3`. If it wants to destroy anything, stop: you are pointed at the wrong folder or subscription.

```bash
terraform apply wk2.tfplan
```

It takes about 3 minutes, mostly the VM. If the VM fails with `NotAvailableForSubscription`, change the size and run plan and apply again; only the VM is retried:

```bash
terraform plan -var vm_size=Standard_B1s -out wk2.tfplan
terraform apply wk2.tfplan
```

**Auto-shutdown and Southeast Asia 3:** the code has no shutdown schedule because `Microsoft.DevTestLab/schedules` is not offered in `southeastasia3` (apply fails with `LocationNotAvailableForResourceType`). If you run this lab in `southeastasia` instead, you can add the schedule back to `vm.tf`:

```hcl
resource "azurerm_dev_test_global_vm_shutdown_schedule" "app01" {
  virtual_machine_id    = azurerm_linux_virtual_machine.app01.id
  location              = azurerm_resource_group.lab.location
  enabled               = true
  daily_recurrence_time = "2300"
  timezone              = "Singapore Standard Time"

  notification_settings {
    enabled = false
  }
}
```

**3e. Run the three tests from the CLI** (10 min)

Same tests as Week 1, same expected results. Network Watcher must exist in Southeast Asia 3; yours is `NetworkWatcher_southeastasia3`. Check with `az network watcher list -o table`.

```powershell
az network watcher test-ip-flow -g rg-wk2-lab --vm vm-app01 --direction Inbound --protocol TCP --local 10.10.2.4:8080 --remote 10.10.1.4:50000 -o table | Tee-Object wk2-ipflow.txt
az network watcher test-ip-flow -g rg-wk2-lab --vm vm-app01 --direction Inbound --protocol TCP --local 10.10.2.4:8080 --remote 10.10.3.10:50000 -o table | Tee-Object -Append wk2-ipflow.txt
az network watcher test-ip-flow -g rg-wk2-lab --vm vm-app01 --direction Inbound --protocol TCP --local 10.10.2.4:443 --remote 203.0.113.10:50000 -o table | Tee-Object -Append wk2-ipflow.txt
```

| Test | Expected access | Expected rule |
| --- | --- | --- |
| Web tier to app | Allow | `allow-web-to-app-8080` |
| Other VNet host to app | Deny | `deny-vnet-in` |
| Internet to app | Deny | `DenyAllInBound` |

Each test takes 10 to 30 seconds. `Tee-Object` shows the result and also saves it to `wk2-ipflow.txt`: text you can commit and diff later is better evidence than screenshots.

**3f. See drift, the reason teams use code** (10 min, optional but worth it)

1. In the portal, open `nsg-app` > `deny-vnet-in` and change its priority from 4000 to 4001. Save.
2. Run `terraform plan`. Terraform reports that the rule differs from the code and plans to set it back to 4000. That is a config compliance check, like comparing a running config to the golden config.
3. Run `terraform apply` to put it back.

**3g. Destroy and commit** (10 min, do not skip)

```bash
terraform destroy    # type yes; about 5 minutes
az group exists -n rg-wk2-lab    # should print false
```

Then save the code to GitHub. First create an empty repo on github.com: **+** > **New repository**, name `azure-labs`, and leave **Add a README** and **.gitignore** unticked (an extra file makes the first push fail). Check `git config --global user.email` shows your real GitHub email, then run these one at a time:

```bash
cd ~/azure-labs
git status           # must not list any .tfstate file
git add .gitignore wk2-terraform/*.tf wk2-terraform/wk2-ipflow.txt
git commit -m "Week 2: Week 1 two-tier VNet lab as Terraform"
git branch -M main
git remote add origin https://github.com/EricZaw/azure-labs.git
git push -u origin main
```

At `git push` a browser window from Git Credential Manager asks you to sign in to GitHub; approve it once and Windows remembers it. If you see `remote origin already exists`, run `git remote set-url origin https://github.com/EricZaw/azure-labs.git`; if the push is `rejected ... fetch first`, the repo was created with a README: `git pull origin main --allow-unrelated-histories`, then push again.

The repo now also holds a front-page `README.md` and both weekly guides under `week1/` and `week2/`. Run `git pull` in `~\azure-labs` before your next push.

## Step 4: Guardrails in the portal

Two exam topics, each done once by hand: Azure Policy stops resources being created in the wrong region, and RBAC gives someone read-only access. Both are free. Do this after Step 3 is destroyed, so the policy can't interfere with the Terraform lab.

**4a. Allow only Southeast Asia 3** (25 min, including the wait)

1. Portal search **Policy** > **Assignments**. First check what is already there: some subscriptions come with a Microsoft-assigned region policy. Note anything you see.
2. Select **Assign policy**. Scope = your subscription (leave Resource group empty).
3. **Policy definition**: click the **...**, search `Allowed locations` and pick the built-in **Allowed locations**. Be careful: **Allowed locations for resource groups** is a different policy.
4. Assignment name = `allowed-locations-sea`.
5. **Parameters** tab: Allowed locations = **Southeast Asia** 3 only.
6. **Non-compliance messages** tab: `Lab resources must be in Southeast Asia` 3.
7. **Review + create** > **Create**. New assignments can take up to about 30 minutes to start blocking. Meanwhile, create a resource group `rg-wk2-guardrails` in Southeast Asia 3, do 4b, then come back for the test.
8. The test: start creating a virtual network in `rg-wk2-guardrails` with Region = **(Asia Pacific) Malaysia West**. **Review + create** should fail validation with `RequestDisallowedByPolicy` and your message. Screenshot it, then cancel.

What this teaches: **Allowed locations** checks resources, not resource groups. A resource group in Malaysia West would still be allowed, which is why the second policy exists. Global resources such as DNS zones are exempt. This is the guardrail that would have stopped last week's Malaysia West mix-up.

**4b. Give someone read-only access with RBAC** (20 min)

1. Portal search **Microsoft Entra ID** > **Users** > **New user** > **Create new user**. User principal name `test-reader`, display name `Test Reader`, auto-generate the password. **Create**. You never sign in as this user; it only exists for the test.
2. Open `rg-wk2-guardrails` > **Access control (IAM)** > **Add** > **Add role assignment**.
3. **Role** tab: search and select **Reader**. **Members** tab: **+ Select members**, pick Test Reader. **Review + assign**.
4. Still in **Access control (IAM)**, open **Check access**, search Test Reader and open it. It should list **Reader** at this resource group scope and nothing at subscription scope. Screenshot it.
5. Clean up after the 4a test: remove the role assignment, delete `rg-wk2-guardrails`, then delete the Test Reader user in Entra ID.

What this teaches: RBAC is who can do what, at which scope, and it inherits downward from management group to subscription to resource group to resource. Policy is what can exist, whoever asks. The exam likes to test that difference.

**Keep or remove the policy?** Keep it. It costs nothing, and it protects every later lab. If a future week needs another region, edit the assignment's parameter rather than deleting it.

## Cost-safety

Only one thing this week costs money: the Terraform VM, for the hour it runs. Everything else (policy, RBAC, Entra users, empty resource groups, NSGs, VNets) is free.

- **Destroy the same day.** `terraform destroy` then `az group exists -n rg-wk2-lab` must print `false`. In Southeast Asia 3 there is no auto-shutdown, so this is the only safety net.
- **Never commit state.** The `.gitignore` in 3b keeps `.tfstate` out of GitHub; check `git status` before every push.
- **Free credit ends 30 days after sign-up.** Check the exact date at **Cost Management** > **Credits**, or the subscription's Overview page, and put it in your calendar. Week 3 starts with that decision: stay on the free services only, or upgrade to pay-as-you-go with the USD 5 budget as your alarm.
- **Cost check the day after the lab**, as in Week 1.

## All links

| Purpose | Link |
| --- | --- |
| Exam | [AZ-900 study guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-900) · [Official practice assessment](https://aka.ms/AZ900-PA) |
| Learn | [Compute and networking](https://learn.microsoft.com/en-us/training/modules/describe-azure-compute-networking-services/) · [Storage](https://learn.microsoft.com/en-us/training/modules/describe-azure-storage-services/) · [Identity, access, security](https://learn.microsoft.com/en-us/training/modules/describe-azure-identity-access-security/) |
| Learn | [Governance and compliance](https://learn.microsoft.com/en-us/training/modules/describe-features-tools-azure-for-governance-compliance/) · [Managing and deploying resources](https://learn.microsoft.com/en-us/training/modules/describe-features-tools-manage-deploy-azure-resources/) · [Management and governance path](https://learn.microsoft.com/en-us/training/paths/describe-azure-management-governance/) |
| Terraform | [AzureRM 5.0 announcement](https://www.hashicorp.com/blog/terraform-azurerm-provider-50-now-generally-available) · [AzureRM provider docs](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs) |
| Terraform resources | [azurerm\_subnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) · [azurerm\_network\_security\_rule](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) · [azurerm\_linux\_virtual\_machine](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/linux_virtual_machine) |
| CLI | [az network watcher test-ip-flow](https://learn.microsoft.com/en-us/cli/azure/network/watcher#az-network-watcher-test-ip-flow) |
| Policy | [Azure Policy overview](https://learn.microsoft.com/en-us/azure/governance/policy/overview) · [RequestDisallowedByPolicy error](https://learn.microsoft.com/en-us/azure/azure-resource-manager/troubleshooting/error-policy-requestdisallowedbypolicy) |
| RBAC | [What is Azure RBAC](https://learn.microsoft.com/en-us/azure/role-based-access-control/overview) |
| Week 1 | [Week 1: Azure setup and first VNet lab](../week1/README.md) |

Versions and module names checked on 15 December 2026. The Terraform code ran successfully on 19 December 2026 in Southeast Asia 3 with the AzureRM 5.x provider. Code and guides: [github.com/EricZaw/azure-labs](https://github.com/EricZaw/azure-labs).
