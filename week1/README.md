# Week 1: Azure setup & first VNet lab (AZ-900)

Eric Zaw · December 2026

## At a glance

This week you open a protected Azure account, cover the first AZ-900 domain, and build a two-tier VNet you then tear down. Total cost should be USD 0 if you delete the resource group the same day. Budget about 6 hours, split into short sessions to fit your shifts.

| Session | Task | Time |
| --- | --- | --- |
| 1 | Step 1: account, MFA, USD 5 budget | 45 min |
| 2 | Step 2: Learn path "Describe cloud concepts" (3 modules) | 1.5 h |
| 3 | Step 2: start "Describe Azure architecture and services" (modules 1 and 3) | 1.5 h |
| 4 | Step 3: portal lab, end to end in one sitting | 1.5 to 2 h |
| 5 | Step 4: Cisco mapping notes | 30 min |

**Done when:**

- [ ] Free account active, MFA on, budget alerts at 50% and 90% confirmed by email
- [ ] Cloud concepts path complete (all 3 modules ticked on Learn)
- [ ] Architecture path: core components and networking modules complete
- [x] IP flow verify results recorded (one Allow, two Deny)
- [x] Resource group `rg-wk1-lab` deleted and verified gone
- [ ] Azure-to-Cisco notes written in your own words

## Results

The lab was completed on 14 December 2026 in **Southeast Asia** (Singapore), on the second attempt: the first build landed in Malaysia West by mistake and was deleted. All three tests matched the expected results, and `rg-wk1-lab` was deleted the same day. The same lab was rebuilt as Terraform code in [Week 2](../week2/README.md); both guides are in [github.com/EricZaw/azure-labs](https://github.com/EricZaw/azure-labs).

| Test (inbound to `vm-app01`, 10.10.2.4) | Result | Matching rule |
| --- | --- | --- |
| Web tier 10.10.1.4 to TCP 8080 | Access allowed | `allow-web-to-app-8080` (100) |
| Other VNet host 10.10.3.10 to TCP 8080 | Access denied | `deny-vnet-in` (4000) |
| Internet 203.0.113.10 to TCP 443 | Access denied | `DenyAllInBound` (65500) |

What went differently from the plan, and the fix now written into the steps below:

- **Wrong region.** Malaysia West sits next to Southeast Asia in the dropdown. A VM can only join a VNet in its own region, and existing VNets and NSGs can’t be moved, so the fix was deleting the resource group and rebuilding from 3a.
- **VM size blocked.** The free subscription returned `NotAvailableForSubscription` for some sizes; 3d now lists three free sizes to try in order.
- **The offer type isn’t in the Subscriptions list.** Open the subscription itself to see **Offer** (step 1a).
- **Portal warnings on `deny-vnet-in`** about blocking VirtualNetwork and AzureLoadBalancer traffic are expected for this design (step 3c).
- **IP flow verify did nothing** until every field, including Local IP, was filled; the result appears below the button.
- **Deleting every resource group also deleted `NetworkWatcherRG`.** Azure recreated Network Watcher automatically with a new name; it’s free and should be left alone.

## Step 1: Account, MFA and a USD 5 budget

The free account gives USD 200 credit for 30 days plus 12 months of free amounts on popular services, and it cannot charge your card unless you upgrade ([offer page](https://azure.microsoft.com/en-us/pricing/purchase-options/azure-account)). Use a personal Microsoft account, not a work identity.

**1a. Create the free account**

1. Open [Azure free account](https://azure.microsoft.com/en-us/pricing/purchase-options/azure-account) and select **Try Azure for free**.
2. Sign in with a personal Microsoft account (outlook.com or Gmail-backed). Create one if needed.
3. Verify by phone, then add a card for identity check. You are not charged under the free offer's spending protection.
4. When finished, open the [Azure portal](https://portal.azure.com). Search **Subscriptions** and click your subscription’s name (usually **Azure subscription 1**). On **Overview**, the **Offer** field in the Essentials box should say **Free Trial** (sometimes shown as Azure Free Account). The Subscriptions list itself doesn’t show the offer.
5. Note the date: the USD 200 credit ends 30 days from today. Do not click **Upgrade** unless you decide to later.

**1b. Turn on MFA**

Azure now enforces MFA for portal sign-in ([Microsoft's mandatory MFA page](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-mandatory-multifactor-authentication)), so set it up deliberately rather than at a random prompt.

1. Install **Microsoft Authenticator** on your phone.
2. Go to [account.microsoft.com/security](https://account.microsoft.com/security) and select **Manage how I sign in** (Advanced security options).
3. Under **Additional security**, turn **Two-step verification** ON and add the Authenticator app as a sign-in method.
4. Save the recovery code somewhere offline (password manager).
5. Sign out of the portal and back in to confirm you get an Authenticator prompt.

**1c. Create the USD 5 budget with 50% and 90% alerts**

Budgets only send alerts, they never stop resources. Cost data lags 8 to 24 hours, and a new subscription can take up to 48 hours before Budgets is available ([budget tutorial](https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/tutorial-acm-create-budgets)). If **Add** is greyed out, retry tomorrow before the lab.

1. Portal search bar: **Subscriptions** > select your subscription > left menu **Cost Management** > **Budgets** > **+ Add**.
2. **Create a budget** tab: Scope = your subscription. Name = `budget-usd5`. Reset period = **Monthly**. Expiration date = leave default (or set to end of March 2027). Budget amount = `5`. Select **Next**.
3. **Set alerts** tab, Alert conditions:
   - Row 1: Type **Actual**, % of budget `50` (USD 2.50)
   - Row 2: Type **Actual**, % of budget `90` (USD 4.50)
   - Optional row 3: Type **Forecasted**, % of budget `100`. This warns you before you actually hit USD 5.
4. **Alert recipients (email)**: your personal email. Language = English.
5. Select **Create**. Then add `azure-noreply@microsoft.com` to your mail safe senders so alerts don't land in junk.

Tip: also bookmark **Cost Management > Cost analysis** for the subscription. Check it the day after each lab.

## Step 2: Microsoft Learn study paths

Cloud concepts is 25 to 30% of the exam and architecture and services is 35 to 40%, so this week covers over half the blueprint ([AZ-900 study guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-900), skills as of 20 July 2026). Sign in to Learn with the same Microsoft account so progress is tracked.

| Order | Learning path / module | Why it matters for you |
| --- | --- | --- |
| 1 | [Describe cloud concepts](https://learn.microsoft.com/en-us/training/paths/microsoft-azure-fundamentals-describe-cloud-concepts/): Describe cloud computing | Shared responsibility, deployment models. Quick win. |
| 2 | Same path: Describe the benefits of using cloud services | HA, scalability, elasticity: exam wording matters here |
| 3 | Same path: Describe cloud service types | IaaS vs PaaS vs SaaS scenario questions |
| 4 | [Describe Azure architecture and services](https://learn.microsoft.com/en-us/training/paths/azure-fundamentals-describe-azure-architecture-services/): Describe the core architectural components of Azure | Regions, region pairs, availability zones, subscriptions, resource groups. Do before the lab. |
| 5 | Same path: Describe Azure networking services | VNet, peering, VPN Gateway, ExpressRoute, DNS. Your home turf, so skim fast and focus on Azure terms. |
| Next week | Same path: compute, storage, identity/access/security modules | Week 2 |

Tips:

- Each module ends with a short knowledge check. Write down any question you miss in a "missed" list.
- Skip the in-module sandbox exercises that need a Learn sandbox if your own subscription is busy, but do read them.
- End of week, take 10 minutes on the free [official practice assessment](https://aka.ms/AZ900-PA) just to see the question style. Don't worry about the score yet.
- Exam booking and details: [AZ-900 exam page](https://learn.microsoft.com/en-us/credentials/certifications/exams/az-900/). Try the [exam sandbox](https://aka.ms/examdemo) once before exam day.

## Step 3: Portal lab, two-tier VNet with NSGs

You build one VNet with a web and an app subnet, lock the app tier to web-only, and prove it with IP flow verify on a VM that has no public IP. Do it in one sitting and delete the resource group at the end: expected cost is a few US cents, covered by the credit.

```mermaid
flowchart LR
    internet((Internet))
    subgraph vnet["vnet-wk1 · 10.10.0.0/16 · Southeast Asia"]
        subgraph web["snet-web · 10.10.1.0/24 · nsg-web"]
            webhost["web tier (simulated 10.10.1.4)"]
        end
        subgraph app["snet-app · 10.10.2.0/24 · nsg-app"]
            vm["vm-app01 · 10.10.2.4 · no public IP"]
        end
        other["other VNet host (simulated 10.10.3.10)"]
    end
    internet -- "TCP 443 · allow-https-internet (100)" --> web
    webhost -- "TCP 8080 · allow-web-to-app-8080 (100) · ALLOW" --> vm
    other -. "deny-vnet-in (4000) · DENY" .-> vm
    internet -. "DenyAllInBound (65500) · DENY" .-> vm
```

*Only the web subnet can reach the app VM on 8080. 1 VNet, 2 subnets, 2 NSGs, 1 VM.*

The deny at priority 4000 is what overrides the default AllowVnetInBound, so other hosts in the VNet are blocked.

| Object | Name | Value |
| --- | --- | --- |
| Resource group | `rg-wk1-lab` | Region **(Asia Pacific) Southeast Asia** |
| Virtual network | `vnet-wk1` | 10.10.0.0/16 |
| Subnet | `snet-web` | 10.10.1.0/24, NSG `nsg-web` |
| Subnet | `snet-app` | 10.10.2.0/24, NSG `nsg-app` |
| VM | `vm-app01` | Ubuntu, Standard\_B2ats\_v2, no public IP, in `snet-app` |

**3a. Resource group** (5 min)

1. Portal search: **Resource groups** > **+ Create**.
2. Subscription = yours. Resource group = `rg-wk1-lab`. Region = **(Asia Pacific) Southeast Asia**.
3. **Review + create** > **Create**.

**Region check:** choose **(Asia Pacific) Southeast Asia** for every resource from 3a to 3d. **Malaysia West** sits next to it in the dropdown, and the portal may remember your last choice. A VNet or NSG can't be moved to another region, so if one lands in the wrong region, delete `rg-wk1-lab` and restart from 3a. Nothing billable exists before the VM, so a restart costs nothing.

**3b. VNet and subnets** (10 min)

1. Portal search: **Virtual networks** > **+ Create**.
2. **Basics**: Resource group `rg-wk1-lab`, Name `vnet-wk1`, Region **Southeast Asia**. **Next**.
3. **Security**: leave Bastion, Firewall and DDoS Network Protection all **off** (these are the expensive ones). **Next**.
4. **IP addresses**: change the address space to `10.10.0.0/16` (click the 10.0.0.0/16 value and edit, or delete it and **Add IPv4 address space**).
5. Select the **default** subnet to edit it: Name `snet-web`, Starting address `10.10.1.0`, Size `/24`. Leave **Private subnet** ticked (new VNets are private by default since 31 March 2026, meaning no implicit internet egress, which this lab doesn't need; [details](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access)). **Save**.
6. **+ Add a subnet**: Name `snet-app`, Starting address `10.10.2.0`, Size `/24`. **Add**.
7. **Review + create** > **Create**. Reference: [VNet portal quickstart](https://learn.microsoft.com/en-us/azure/virtual-network/quick-create-portal).

**3c. NSGs and rules** (20 min)

Key gotcha for a Cisco person: every NSG has a default rule **AllowVnetInBound** (priority 65000) that permits any source inside the VNet. To make "app only from web" true, you must add an explicit deny for the VirtualNetwork tag above it. Lower priority number wins, first match stops processing, just like ACL sequence numbers.

1. Portal search: **Network security groups** > **+ Create**. Resource group `rg-wk1-lab`, Name `nsg-web`, Region **Southeast Asia**. **Review + create** > **Create**. Repeat for `nsg-app`.
2. Open `nsg-web` > **Settings** > **Inbound security rules** > **+ Add**:

   | Field | Value |
   | --- | --- |
   | Source | Service Tag, **Internet** |
   | Source port ranges | `*` |
   | Destination | Any |
   | Service | **HTTPS** (fills TCP 443) |
   | Action | Allow |
   | Priority | `100` |
   | Name | `allow-https-internet` |
3. `nsg-web` > **Settings** > **Subnets** > **+ Associate** > Virtual network `vnet-wk1`, Subnet `snet-web` > **OK**.
4. Open `nsg-app` > **Inbound security rules** > **+ Add** two rules:

   | Field | Rule 1 | Rule 2 |
   | --- | --- | --- |
   | Source | IP Addresses, `1``0.10.1``.0/``24` | Service Tag, **VirtualNetwork** |
   | Source port ranges | `*` | `*` |
   | Destination | Any | Any |
   | Service / port | Custom, TCP `8080` | Custom, Any protocol, `*` |
   | Action | Allow | **Deny** |
   | Priority | `100` | `4000` |
   | Name | `allow-web-to-app-8080` | `deny-vnet-in` |

   When you save `deny-vnet-in`, the portal warns that it denies VirtualNetwork and AzureLoadBalancer traffic. Both are expected: blocking other VNet hosts is the point, and this lab has no load balancer. Click **Add**.
5. `nsg-app` > **Subnets** > **+ Associate** > `vnet-wk1` / `snet-app` > **OK**.
6. Look at the **Inbound security rules** list on each NSG and note the three defaults: AllowVnetInBound 65000, AllowAzureLoadBalancerInBound 65001, DenyAllInBound 65500. Also note there is no rule for return traffic: NSGs are stateful. Reference: [NSG portal tutorial](https://learn.microsoft.com/en-us/azure/virtual-network/tutorial-filter-network-traffic).

**3d. Smallest Linux VM** (15 min plus about 3 min deploy)

1. Portal search: **Virtual machines** > **+ Create** > **Azure virtual machine**.
2. **Basics**:
   - Resource group `rg-wk1-lab`, Name `vm-app01`, Region **(Asia Pacific) Southeast Asia**. It must match the region of `vnet-wk1`, or the VNet won't appear on the Networking tab.
   - Availability options: **No infrastructure redundancy required** (no zone needed)
   - Security type: leave default
   - Image: **Ubuntu Server 24.04 LTS - x64 Gen2**
   - Size: **See all sizes**, then try the three free-tier sizes in this order. Each gives 750 hours a month free for 12 months ([free VM offer](https://azure.microsoft.com/en-us/free/virtual-machines/)). A size greyed out as "NotAvailableForSubscription" is blocked for your subscription in that region, so move to the next one:
     1. **Standard\_B2ats\_v2** (2 vCPU, 1 GiB), about USD 0.01 per hour at list price
     2. **Standard\_B1s** (1 vCPU, 1 GiB)
     3. **Standard\_B2pts\_v2** (2 vCPU, 1 GiB, Arm): change Image to **Ubuntu Server 24.04 LTS - Arm64 Gen2** first
   - Authentication: **SSH public key**, user `azureuser`, **Generate new key pair** (download the key when prompted)
   - Public inbound ports: **None**
3. **Disks**: OS disk type **Standard SSD**, tick **Delete with VM**.
4. **Networking**: Virtual network `vnet-wk1`, Subnet `snet-app`, Public IP **None**, NIC network security group **None** (the subnet NSG does the filtering), tick **Delete NIC when VM is deleted**.
5. **Management**: tick **Enable auto-shutdown**, time `23:00`, time zone **(UTC+08:00) Kuala Lumpur, Singapore**. Safety net if you get called away mid-lab.
6. **Monitoring**: Boot diagnostics **Enable with managed storage account** (default).
7. **Review + create**: check the price line shows the B2ats\_v2 (or B1s) size, then **Create**. Download the private key.

**3e. Prove it with IP flow verify** (15 min)

Network Watcher is turned on automatically in a region when you create the VNet, inside a resource group called `NetworkWatcherRG`. Leave that group alone, it costs nothing. If it ever gets deleted, check **Network Watcher** > **Overview** that your region shows as enabled; Azure may recreate it with a numbered name, which is fine. The VM must be **Running** to appear in the list ([IP flow verify quickstart](https://learn.microsoft.com/en-us/azure/network-watcher/diagnose-vm-network-traffic-filtering-problem)).

1. Portal search: **Network Watcher** > under **Network diagnostic tools** select **IP flow verify**.
2. Target: Virtual machine `vm-app01`, Network interface `vm-app01xxx`.

   Local IP is the VM's private IP: check `vm-app01` > **Overview** > **Private IP address** (usually `10.10.2.4`). Every field is required; if one is empty, **Verify IP flow** does nothing. The result appears below the button after 10 to 30 seconds.
3. Run these three tests, one at a time, with **Verify IP flow**:

   | Test | Protocol | Direction | Local IP | Local port | Remote IP | Remote port | Expected result |
   | --- | --- | --- | --- | --- | --- | --- | --- |
   | Web tier to app | TCP | Inbound | `10.10.2.4` | `8080` | `10.10.1.4` | `50000` | Allowed, `allow-web-to-app-8080` |
   | Other VNet host to app | TCP | Inbound | `10.10.2.4` | `8080` | `10.10.3.10` | `50000` | Denied, `deny-vnet-in` |
   | Internet to app | TCP | Inbound | `10.10.2.4` | `443` | `203.0.113.10` | `50000` | Denied, `DenyAllInBound` |
4. Screenshot each result showing the rule name (Windows: Win+Shift+S, Mac: Cmd+Shift+4). Save them in a folder `azure-wk1` for your future GitHub portfolio.
5. Bonus 5 minutes: on the VM blade go to **Networking** > **Network settings** (or **Help** > **Effective security rules**) and compare the effective rules view with your rule list. That is your `show ip access-lists` equivalent.

Optional stretch: temporarily delete `deny-vnet-in`, re-run test 2, and watch it flip to Allowed by AllowVnetInBound. Put the rule back afterwards (or just delete the lab).

**3f. Delete everything** (5 min, do not skip)

1. Portal search: **Resource groups** > `rg-wk1-lab` > **Delete resource group**.
2. Tick **Apply force delete for selected Virtual machines and Virtual machine scale sets**, type `rg-wk1-lab` to confirm, **Delete**.
3. After about 5 minutes, check **All resources** shows nothing from `rg-wk1-lab`. Only `NetworkWatcherRG` should remain, and it is free.
4. Next day, check **Cost Management > Cost analysis** to confirm the spend stayed in cents.

Can’t see **Delete resource group**? On a narrow window it hides under **...** at the end of the toolbar; you can also use **...** at the end of the row in the Resource groups list. Delete only `rg-wk1-lab`, not `NetworkWatcherRG`.

## Step 4: Azure-to-Cisco mapping notes

Use this as a starter, then rewrite each row in your own words after the lab. Writing the "where it breaks" column yourself is what makes it stick for the exam and for interviews.

| Azure | Closest Cisco idea | Where the analogy breaks |
| --- | --- | --- |
| Virtual network (VNet) | VRF with its own routing table | No VLANs, no L2 broadcast, no ARP you control. Address space can be several non-contiguous prefixes. |
| Subnet | SVI / connected subnet in the VRF | Azure reserves 5 IPs per subnet (first 4 and last). Gateway is the .1, run by the platform. |
| System routes | Connected and default routes | Created automatically between all subnets in a VNet. You can't see a router. |
| User-defined route (UDR) / route table | Static routes, often to a firewall next hop | Applied per subnet. Next hop types are fixed: virtual appliance, VNet gateway, Internet, None. |
| Network security group (NSG) | Stateful ACL (closer to a zone-based firewall policy) | Attached to subnet and/or NIC. Priority 100 to 4096, lowest wins. Default allow-VNet rule at 65000 surprises people. |
| Service tag (Internet, VirtualNetwork) | Object-group maintained by Microsoft | Contents change without you editing them. |
| Application security group (ASG) | Object-group of hosts by role | Membership is by NIC, not IP. |
| VNet peering | Route leaking between VRFs | Non-transitive: A-B and B-C does not give A-C without a hub NVA or Virtual WAN. |
| VPN Gateway | IPsec tunnel to an ASA/router | Managed, priced per hour even when idle. Don't deploy it in a lab and forget it. |
| ExpressRoute | MPLS / private circuit to provider | BGP to Microsoft edge routers. Exam asks: private, not over the internet. |
| Azure Firewall / NVA | ASA or FTD at the perimeter | Costly per hour. Not needed until later. |
| Network Watcher: IP flow verify | packet-tracer on an ASA | Only checks NSG rules, not the guest OS firewall. |
| Network Watcher: Effective security rules | `show access-lists` on the interface | Shows subnet and NIC NSGs merged. |
| Region / availability zone | Data centre / separate rooms with own power | Region pairs matter for DR questions on AZ-900. |

## Cost-safety rules

The biggest risk is not this lab, it is forgetting something that bills by the hour. Follow these every week:

- **One resource group per lab, delete it the same day.** Deleting the group removes everything inside it in one step.
- **Never deploy these in a lab unless the guide says so:** Azure Bastion (Basic or Standard), VPN Gateway, Azure Firewall, NAT Gateway, Application Gateway, DDoS Network Protection. They bill hourly even when idle. Bastion **Developer** tier is the free option if you ever need console access.
- **No public IP on lab VMs.** Static public IPs bill hourly and attract scans within minutes.
- **Auto-shutdown on every VM.** A stopped-from-the-OS VM still bills; only **Stop (deallocate)** in the portal or auto-shutdown stops compute billing. Disks still bill until deleted.
- **Stay on the free account until the credit expires.** It has a spending limit, so it cannot run up a card bill. If you upgrade to pay-as-you-go later, the USD 5 budget becomes your only warning, so keep it.
- **Check Cost analysis the day after each lab,** because cost data lags 8 to 24 hours.
- **Mark your calendar for day 30** (the credit end date). Decide then whether to upgrade before Week 2 Terraform labs.

End-of-lab checklist:

- [ ] `rg-wk1-lab` deleted
- [ ] All resources shows only NetworkWatcherRG items
- [ ] Downloaded SSH key deleted from your Downloads folder (or stored safely)
- [ ] Next-day Cost analysis checked

## All links

Links checked on 1 December 2026.

| Purpose | Link |
| --- | --- |
| Sign up | [Azure free account offer](https://azure.microsoft.com/en-us/pricing/purchase-options/azure-account) |
| Portal | [portal.azure.com](https://portal.azure.com) |
| MFA | [Microsoft account security](https://account.microsoft.com/security) · [Azure mandatory MFA](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-mandatory-multifactor-authentication) |
| Budget | [Tutorial: create and manage budgets](https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/tutorial-acm-create-budgets) |
| Free VM sizes | [Azure free virtual machines](https://azure.microsoft.com/en-us/free/virtual-machines/) |
| Exam | [AZ-900 exam page](https://learn.microsoft.com/en-us/credentials/certifications/exams/az-900/) · [Study guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-900) |
| Learn path 1 | [Describe cloud concepts](https://learn.microsoft.com/en-us/training/paths/microsoft-azure-fundamentals-describe-cloud-concepts/) |
| Learn path 2 | [Describe Azure architecture and services](https://learn.microsoft.com/en-us/training/paths/azure-fundamentals-describe-azure-architecture-services/) |
| Practice | [Official practice assessment](https://aka.ms/AZ900-PA) · [Exam sandbox](https://aka.ms/examdemo) |
| Lab: VNet | [Create a VNet in the portal](https://learn.microsoft.com/en-us/azure/virtual-network/quick-create-portal) |
| Lab: NSG | [Filter traffic with an NSG](https://learn.microsoft.com/en-us/azure/virtual-network/tutorial-filter-network-traffic) |
| Lab: private subnets | [Default outbound access](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access) |
| Lab: IP flow verify | [Diagnose a VM traffic filter problem](https://learn.microsoft.com/en-us/azure/network-watcher/diagnose-vm-network-traffic-filtering-problem) · [IP flow verify overview](https://learn.microsoft.com/en-us/azure/network-watcher/ip-flow-verify-overview) |
| Reading | [How NSGs work](https://learn.microsoft.com/en-us/azure/virtual-network/network-security-group-how-it-works) |
