require('dotenv').config();
const { createClient } = require('@supabase/supabase-js');
const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

const TFVARS_DIR = process.env.TFVARS_DIR || './infra/tfvars_files';
const TERRAFORM_DIR = process.env.TERRAFORM_DIR || './infra';

async function deploy() {
  try {
    console.log('Starting Terraform deployment...');

    // Change to terraform directory
    process.chdir(TERRAFORM_DIR);

    // Initialize Terraform
    console.log('Running terraform init...');
    execSync('terraform init', { stdio: 'inherit' });

    // Get all tfvars files
    const tfvarsFiles = fs.readdirSync(TFVARS_DIR)
      .filter(file => file.endsWith('.tfvars'));

    if (tfvarsFiles.length === 0) {
      console.log('No tfvars files found to deploy.');
      return;
    }

    console.log(`Found ${tfvarsFiles.length} configurations to deploy.`);

    for (const tfvarsFile of tfvarsFiles) {
      const configId = path.basename(tfvarsFile, '.tfvars');
      const tfvarsPath = path.join('..', TFVARS_DIR, tfvarsFile);

      console.log(`\nDeploying configuration: ${configId}`);

      try {
        // Run terraform plan
        console.log('Running terraform plan...');
        execSync(`terraform plan -var-file=${tfvarsPath}`, { stdio: 'inherit' });

        // Run terraform apply
        console.log('Running terraform apply...');
        execSync(`terraform apply -var-file=${tfvarsPath} -auto-approve`, { stdio: 'inherit' });

        // Update status to 'deployed'
        await supabase
          .from('infrastructure_configs')
          .update({ status: 'deployed' })
          .eq('id', configId);

        console.log(`Successfully deployed configuration: ${configId}`);

      } catch (error) {
        console.error(`Failed to deploy configuration: ${configId}`);
        console.error(error.message);

        // Update status to 'failed'
        await supabase
          .from('infrastructure_configs')
          .update({ status: 'failed' })
          .eq('id', configId);
      }
    }

    console.log('\nDeployment process completed.');

  } catch (error) {
    console.error('Error during deployment:', error.message);
    throw error;
  }
}

if (require.main === module) {
  deploy().catch(console.error);
}

module.exports = { deploy };
