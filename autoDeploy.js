require('dotenv').config();
const { generateTfvars } = require('./generateTfvars');
const { deploy } = require('./deploy');

async function autoDeploy() {
  console.log('=================================');
  console.log('Starting Auto-Deployment Process');
  console.log('=================================\n');

  try {
    // Step 1: Generate tfvars files
    console.log('Step 1: Generating tfvars files...');
    await generateTfvars();

    // Step 2: Deploy infrastructure
    console.log('\nStep 2: Deploying infrastructure...');
    await deploy();

    console.log('\n=================================');
    console.log('Auto-Deployment Completed Successfully');
    console.log('=================================');

  } catch (error) {
    console.error('\n=================================');
    console.error('Auto-Deployment Failed');
    console.error('=================================');
    console.error(error);
    process.exit(1);
  }
}

if (require.main === module) {
  autoDeploy();
}

module.exports = { autoDeploy };
