require('dotenv').config();
const { createClient } = require('@supabase/supabase-js');
const fs = require('fs');
const path = require('path');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

const TFVARS_DIR = process.env.TFVARS_DIR || './infra/tfvars_files';

async function generateTfvars() {
  try {
    console.log('Fetching infrastructure configurations from Supabase...');
    
    const { data: configs, error } = await supabase
      .from('infrastructure_configs')
      .select('*')
      .eq('status', 'pending');

    if (error) throw error;

    if (!configs || configs.length === 0) {
      console.log('No pending configurations found.');
      return;
    }

    // Ensure tfvars directory exists
    if (!fs.existsSync(TFVARS_DIR)) {
      fs.mkdirSync(TFVARS_DIR, { recursive: true });
    }

    console.log(`Found ${configs.length} configurations to process.`);

    for (const config of configs) {
      const filename = `${config.id}.tfvars`;
      const filepath = path.join(TFVARS_DIR, filename);

      let tfvarsContent = generateTfvarsContent(config);

      fs.writeFileSync(filepath, tfvarsContent);
      console.log(`Generated: ${filepath}`);

      // Update status to 'processing'
      await supabase
        .from('infrastructure_configs')
        .update({ status: 'processing' })
        .eq('id', config.id);
    }

    console.log('All tfvars files generated successfully.');
  } catch (error) {
    console.error('Error generating tfvars:', error.message);
    throw error;
  }
}

function generateTfvarsContent(config) {
  let content = [];

  const { credentials, services, providers } = config;

  // AWS Variables
  if (providers.includes('aws') && credentials.aws) {
    content.push(`# AWS Configuration`);
    content.push(`aws_role_arn = "${credentials.aws.role_arn || ''}"`);
    content.push(`aws_region = "${services.aws?.ec2?.region || 'us-east-1'}"`);
    content.push(`aws_instance_type = "${services.aws?.ec2?.instance_type || 't3.micro'}"`);
    content.push(`aws_bucket_name = "${services.aws?.s3?.bucket_name || ''}"`);
    content.push(`aws_vpc_cidr = "${services.aws?.vpc?.vpc_cidr || '10.0.0.0/16'}"`);
    content.push('');
  }

  // GCP Variables
  if (providers.includes('gcp') && credentials.gcp) {
    content.push(`# GCP Configuration`);
    content.push(`gcp_project_id = "${credentials.gcp.project_id || ''}"`);
    content.push(`gcp_zone = "${services.gcp?.compute?.zone || 'us-central1-a'}"`);
    content.push(`gcp_machine_type = "${services.gcp?.compute?.machine_type || 'e2-medium'}"`);
    content.push(`gcp_bucket_name = "${services.gcp?.storage?.bucket_name || ''}"`);
    content.push(`gcp_network_name = "${services.gcp?.network?.network_name || 'default'}"`);
    content.push(`gcp_credentials_path = "${process.env.GCP_CREDENTIALS_PATH || ''}"`);
    content.push('');
  }

  // Azure Variables
  if (providers.includes('azure') && credentials.azure) {
    content.push(`# Azure Configuration`);
    content.push(`azure_client_id = "${credentials.azure.client_id || ''}"`);
    content.push(`azure_client_secret = "${credentials.azure.client_secret || ''}"`);
    content.push(`azure_tenant_id = "${credentials.azure.tenant_id || ''}"`);
    content.push(`azure_subscription_id = "${credentials.azure.subscription_id || ''}"`);
    content.push(`azure_vm_size = "${services.azure?.vm?.vm_size || 'Standard_B1s'}"`);
    content.push(`azure_storage_account = "${services.azure?.storage_account?.name || ''}"`);
    content.push(`azure_vnet_cidr = "${services.azure?.vnet?.cidr || '10.1.0.0/16'}"`);
    content.push('');
  }

  return content.join('\n');
}

if (require.main === module) {
  generateTfvars().catch(console.error);
}

module.exports = { generateTfvars };
