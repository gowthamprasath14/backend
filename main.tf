# Main Terraform configuration
# This file orchestrates the multi-cloud infrastructure deployment

output "deployment_summary" {
  description = "Summary of deployed resources"
  value = {
    aws_resources = {
      ec2_instance_id = try(aws_instance.vm[0].id, null)
      s3_bucket_name  = try(aws_s3_bucket.bucket[0].id, null)
      vpc_id          = try(aws_vpc.main[0].id, null)
    }
    gcp_resources = {
      compute_instance_name = try(google_compute_instance.vm[0].name, null)
      storage_bucket_name   = try(google_storage_bucket.bucket[0].name, null)
    }
    azure_resources = {
      resource_group_name = try(azurerm_resource_group.rg[0].name, null)
      vnet_name          = try(azurerm_virtual_network.vnet[0].name, null)
      vm_name            = try(azurerm_linux_virtual_machine.vm[0].name, null)
    }
  }
}
