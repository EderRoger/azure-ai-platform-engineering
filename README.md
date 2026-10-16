This `README.md` documents the enterprise AI and Data infrastructure, establishing the secure networking and identity backbone required before deploying any data processing or AI models. Landing Zones create the underlying substrate for you to deploy applications. A Platform Landing Zone provides foundational Azure capabilities such as resource organization, governance, identity, networking, and management.

**Project Overview**
This repository (`azure-enterprise-ai-landing-zone`) contains the Terraform Infrastructure as Code (IaC) to deploy a production-grade, private Azure landing zone for Data & AI workloads. The project is deployed in three distinct phases (Quarters), progressing from a secure network foundation to data orchestration, and finally to an enterprise-grade AI platform.

**Architecture: Quarter 1 (Secure Foundation)**
The environment is built using a modular Terraform structure, enforcing separation of concerns across networking, identity, and data storage.

- **Networking (`modules/networking`)**
  - Creates a core Virtual Network (VNet) spanning the environment.
  - Segments traffic into two dedicated subnets: `snet-endpoints` for private API access and `snet-compute` for integration runtimes or VMs.
  - Deploys Azure Private DNS Zones for Data Lake (`privatelink.dfs.core.windows.net`) and Key Vault (`privatelink.vaultcore.azure.net`) to ensure internal name resolution.

- **Identity & Security (`modules/identity_security`)**
  - Provisions a User-Assigned Managed Identity to act as the central authentication principal for future AI and Data tools.
  - Deploys an Azure Key Vault configured with Azure RBAC (`rbac_authorization_enabled = true`).
  - Secures the Key Vault behind a Private Endpoint, ensuring secrets cannot be accessed via the public internet.

- **Data Lake (`modules/data_lake`)**
  - Deploys an Azure Storage Account with Hierarchical Namespace enabled (ADLS Gen2).
  - Assigns a System-Assigned Managed Identity to the storage account to ßadhere to zero-trust architecture.
  - Forces all data traffic through a Private Endpoint connected to the VNet.

**Architecture: Quarter 2 (Data Processing & Integration)**
Quarter 2 focuses on creating a secure data orchestration engine capable of moving and processing data without exposing traffic to the public internet.

- **Azure Data Factory (ADF) (`modules/data_factory`)**
  - Deployed with a **Managed Virtual Network** to ensure the Azure Integration Runtime (compute engine) runs in an isolated, Microsoft-managed sandbox rather than the public internet.
  - Uses a **System-Assigned Managed Identity** for passwordless authentication.
- **Secure Connectivity & Automation**
  - Establishes a **Managed Private Endpoint** bridging the ADF Managed VNet directly to the Quarter 1 Data Lake.
  - Utilizes a Terraform `local-exec` provisioner running an Azure CLI script to automatically locate and approve the pending Managed Private Endpoint connection upon deployment.
- **Identity & Access**
  - Grants the ADF Managed Identity the `Storage Blob Data Contributor` RBAC role, adhering to the principle of least privilege for data-plane access.

**Architecture: Quarter 3 (Enterprise AI Foundations)**
Quarter 3 transforms the secure infrastructure into a production-ready AI platform. It introduces LLMs and vector search capabilities while strictly enforcing enterprise guardrails and network isolation.

- **AI & Search Services (`modules/ai_foundations`)**
  - **Azure OpenAI:** Deploys the modern `gpt-4o` (version `2024-11-20`) model with token capacity limits for cost control.
  - **Azure AI Search:** Provisioned at the Standard SKU to support Semantic Ranker and future Retrieval-Augmented Generation (RAG) workloads.
- **Enterprise Guardrails (Responsible AI & Content Safety)**
  - Deploys an **Azure AI Content Safety** resource alongside the OpenAI service.
  - Binds a strict **Responsible AI (RAI) Policy** directly to the `gpt-4o` model deployment.
  - Enforces **Prompt Shields** at the infrastructure level to actively detect and block Direct Attacks (Jailbreaks) and Indirect Attacks (malicious instructions hidden in RAG documents).

**Security & Governance Guardrails**

- **Zero Public Access:** The Azure Key Vault, Data Lake, Azure OpenAI, AI Search, and Content Safety resources all have `public_network_access_enabled = false`. They are completely invisible to the public internet.
- **Private Link Integration:** All PaaS resources are strictly accessed via Private Endpoints inside the `snet-endpoints` subnet and resolve via Azure Private DNS Zones.
- **Identity-First Authentication:** Eradicates the use of connection strings, API keys, and storage keys in favor of Azure Managed Identities and Role-Based Access Control (RBAC). Local authentication is explicitly disabled for AI and Search components.
- **Cost-Optimized for Development:** Key Vault purge protection is temporarily disabled (`purge_protection_enabled = false`) with a 7-day retention limit to allow for clean `terraform destroy` cycles during the learning phase.

**Deployment Instructions & How to Run**

The standard deployment process follows the core Terraform CLI workflow. Execute these commands in your terminal from the root directory of this project:

1. **Authenticate:** Log into your Azure environment using the Azure CLI: `az login`
2. **Set Subscription:** Set your target subscription: `az account set --subscription "<YOUR_SUBSCRIPTION_ID>"`
3. **Configure Variables:** Update the `terraform.tfvars` file with your specific `tenant_id` and `subscription_id`.
4. **Initialize the Directory:** Run `terraform init`. This prepares the working directory, downloads the necessary provider plugins (such as AzureRM v4.x), creates the dependency lock file, and sets up the backend.
5. **Validate Syntax:** Run `terraform validate`. This checks your code for syntax errors and internal inconsistencies before you attempt to deploy.
6. **Preview Changes:** Run `terraform plan`. This creates an execution plan. Terraform compares the desired state defined in your configuration with the actual state of the infrastructure to determine what needs to be created, modified, or deleted.
7. **Deploy Infrastructure:** Run `terraform apply`. This command executes the planned changes to reach the new state of the infrastructure. It will generate a fresh plan, display the proposed changes, and pause to prompt you for confirmation. You must type "yes" to approve and deploy the secure foundation, data tools, and AI infrastructure.
8. **Tear Down:** Run `terraform destroy`. This command deletes everything the configuration manages. Use this when you are finished testing to prevent ongoing Azure costs.

**Validating the Environment**

Because this is a strict zero-trust, private environment, standard public internet testing will fail (403 Forbidden). To validate the deployments:
1. **Data Plane Validation:** Use the Data Factory Studio (backed by the Managed VNet Integration Runtime) to natively browse the secure Data Lake container.
2. **AI Guardrail Validation:** Temporarily whitelist your client IP address in the Azure Portal's OpenAI Networking settings, navigate to the **Azure AI Foundry** (`oai.azure.com`), and inject a Jailbreak prompt into the Chat Playground. The prompt shield will intercept and block the request, returning a Content Filtering error. *Ensure you remove your IP from the firewall after testing to restore the strict security posture.*