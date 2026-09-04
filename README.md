This `README.md` documents the first phase of the enterprise AI and Data infrastructure, establishing the secure networking and identity backbone required before deploying any data processing or AI models. Landing Zones create the underlying substrate for you to deploy applications. A Platform Landing Zone provides foundational Azure capabilities such as resource organization, governance, identity, networking, and management.

**Project Overview**
This repository (`azure-enterprise-ai-landing-zone`) contains the Terraform Infrastructure as Code (IaC) to deploy a production-grade, private Azure landing zone for Data & AI workloads. Quarter 1 focuses exclusively on the Secure Foundation: establishing isolated networking, secure storage at rest, and passwordless authentication mechanisms.

**Architecture: Quarter 1 (Secure Foundation)**
The environment is built using a modular Terraform structure, enforcing separation of concerns across networking, identity, and data storage.

* **Networking (`modules/networking`)**
* Creates a core Virtual Network (VNet) spanning the environment.
* Segments traffic into two dedicated subnets: `snet-endpoints` for private API access and `snet-compute` for integration runtimes or VMs.
* Deploys Azure Private DNS Zones for Data Lake (`privatelink.dfs.core.windows.net`) and Key Vault (`privatelink.vaultcore.azure.net`) to ensure internal name resolution.


* **Identity & Security (`modules/identity_security`)**
* Provisions a User-Assigned Managed Identity to act as the central authentication principal for future AI and Data tools.
* Deploys an Azure Key Vault configured with Azure RBAC (`rbac_authorization_enabled = true`).
* Secures the Key Vault behind a Private Endpoint, ensuring secrets cannot be accessed via the public internet.


* **Data Lake (`modules/data_lake`)**
* Deploys an Azure Storage Account with Hierarchical Namespace enabled (ADLS Gen2).
* Assigns a System-Assigned Managed Identity to the storage account to adhere to zero-trust architecture.
* Forces all data traffic through a Private Endpoint connected to the VNet.



**Security & Governance Guardrails**

* **Zero Public Access:** Both the Azure Key Vault and the Data Lake have `public_network_access_enabled = false`. They are completely invisible to the internet.
* **Private Link Integration:** All PaaS resources are strictly accessed via Private Endpoints inside the `snet-endpoints` subnet.
* **Identity-First Authentication:** Eradicates the use of connection strings and storage keys in favor of Azure Managed Identities and Role-Based Access Control (RBAC).
* **Cost-Optimized for Development:** Key Vault purge protection is temporarily disabled (`purge_protection_enabled = false`) with a 7-day retention limit to allow for clean `terraform destroy` cycles during the learning phase.

**Deployment Instructions**

1. Log into your Azure environment using the Azure CLI: `az login`
2. Set your target subscription: `az account set --subscription "<YOUR_SUBSCRIPTION_ID>"`
3. Update the `terraform.tfvars` file with your specific `tenant_id` and `subscription_id`.
4. Initialize the Terraform modules and download the AzureRM v4.x provider: `terraform init`
5. Review the deployment plan: `terraform plan`
6. Deploy the secure foundation: `terraform apply`