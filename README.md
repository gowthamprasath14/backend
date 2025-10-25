# Infrastructure Automation Backend

Backend automation system for multi-cloud infrastructure deployment using Terraform and Node.js.

## 📋 Prerequisites

- **Node.js** >= 18.0.0
- **Terraform** >= 1.0
- **Cloud Provider CLIs** (optional but recommended):
  - AWS CLI
  - gcloud CLI
  - Azure CLI

## 🚀 Setup Instructions

### 1. Install Dependencies

```bash
npm install
```

### 2. Configure Environment Variables

Copy the example environment file and fill in your credentials:

```bash
cp .env.example .env
```

Edit `.env` with your actual credentials:

```env
# Supabase Configuration
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

# AWS Credentials
AWS_ACCESS_KEY_ID=your-aws-access-key
AWS_SECRET_ACCESS_KEY=your-aws-secret-key

# GCP Credentials
GCP_CREDENTIALS_PATH=/path/to/gcp-credentials.json

# Azure Credentials
ARM_CLIENT_ID=your-azure-client-id
ARM_CLIENT_SECRET=your-azure-client-secret
ARM_TENANT_ID=your-azure-tenant-id
ARM_SUBSCRIPTION_ID=your-azure-subscription-id
```

### 3. Upload to EC2

**Option A: Using SCP**

```bash
# From your local machine
scp -r backend/ ec2-user@<EC2-PUBLIC-IP>:~/
```

**Option B: Using Git**

```bash
# On EC2 instance
git clone <your-repo-url>
cd backend
npm install
```

### 4. Install Terraform on EC2

```bash
# Install Terraform
wget https://releases.hashicorp.com/terraform/1.6.6/terraform_1.6.6_linux_amd64.zip
unzip terraform_1.6.6_linux_amd64.zip
sudo mv terraform /usr/local/bin/
terraform --version
```

### 5. Run the Backend

```bash
# Generate tfvars files only
npm run generate

# Deploy infrastructure only
npm run deploy

# Auto-deploy (generate + deploy)
npm run auto-deploy
```

## 📁 Project Structure

```
backend/
├── deploy/
│   ├── generateTfvars.js   # Fetches configs from Supabase → generates .tfvars
│   ├── deploy.js            # Runs Terraform apply
│   └── autoDeploy.js        # Orchestrates both steps
│
├── infra/
│   ├── provider.tf          # Provider configurations (AWS, GCP, Azure)
│   ├── variables.tf         # Variable definitions
│   ├── main.tf              # Main orchestration
│   ├── aws.tf               # AWS resources (EC2, S3, VPC)
│   ├── gcp.tf               # GCP resources (Compute, Storage, Network)
│   ├── azure.tf             # Azure resources (VM, Storage, VNet)
│   └── tfvars_files/        # Generated .tfvars files (auto-created)
│
├── package.json
├── .env.example
└── README.md
```

## 🔄 Workflow

1. **User creates configuration** in the frontend
2. **Configuration saved** to Supabase with status `pending`
3. **Backend fetches** pending configurations
4. **Generates** `.tfvars` files for each configuration
5. **Runs** `terraform apply` with the generated files
6. **Updates** status in Supabase to `deployed` or `failed`

## 🛠️ Scripts

| Script | Description |
|--------|-------------|
| `npm run generate` | Generate tfvars files from Supabase |
| `npm run deploy` | Deploy infrastructure using Terraform |
| `npm run auto-deploy` | Full automation (generate + deploy) |
| `npm start` | Alias for auto-deploy |

## 🔐 Security Considerations

1. **Never commit `.env` file** to version control
2. **Use IAM roles** on EC2 instead of access keys when possible
3. **Store GCP credentials** securely (use Secret Manager)
4. **Rotate credentials** regularly
5. **Enable MFA** on cloud provider accounts
6. **Use least privilege** IAM policies

## 🔍 Monitoring & Logs

All deployment logs are printed to stdout. To persist logs:

```bash
npm run auto-deploy > deployment.log 2>&1
```

## 🐛 Troubleshooting

### Terraform Init Fails
```bash
cd infra
terraform init -upgrade
```

### Permission Denied
```bash
chmod +x deploy/*.js
```

### Supabase Connection Issues
- Verify `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY`
- Check EC2 security group allows outbound HTTPS

### Provider Authentication Issues
- Verify all cloud credentials in `.env`
- Test credentials using provider CLIs

## 📊 Status Tracking

Infrastructure configurations have the following statuses:

- `pending` - Waiting for deployment
- `processing` - tfvars generated, deployment in progress
- `deployed` - Successfully deployed
- `failed` - Deployment failed (check logs)

## 🔄 Continuous Deployment

To run as a cron job:

```bash
# Edit crontab
crontab -e

# Run every 5 minutes
*/5 * * * * cd ~/backend && npm run auto-deploy >> ~/deployment.log 2>&1
```

## 📞 Support

For issues or questions, refer to the main project documentation.
