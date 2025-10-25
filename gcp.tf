# GCP Resources

# Compute Instance
resource "google_compute_instance" "vm" {
  count = var.gcp_project_id != "" && var.gcp_machine_type != "" ? 1 : 0
  
  name         = "infra-automation-vm"
  machine_type = var.gcp_machine_type
  zone         = var.gcp_zone

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = var.gcp_network_name
    
    access_config {
      // Ephemeral IP
    }
  }

  metadata = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }

  labels = {
    environment = "production"
    managed_by  = "terraform"
  }
}

# Storage Bucket
resource "google_storage_bucket" "bucket" {
  count = var.gcp_project_id != "" && var.gcp_bucket_name != "" ? 1 : 0
  
  name     = var.gcp_bucket_name
  location = "US"
  
  uniform_bucket_level_access = true
  
  labels = {
    environment = "production"
    managed_by  = "terraform"
  }
}

# VPC Network (optional custom network)
resource "google_compute_network" "custom" {
  count = var.gcp_project_id != "" && var.gcp_network_name != "default" ? 1 : 0
  
  name                    = var.gcp_network_name
  auto_create_subnetworks = false
  
  description = "Custom VPC network managed by Terraform"
}

resource "google_compute_subnetwork" "custom" {
  count = var.gcp_project_id != "" && var.gcp_network_name != "default" ? 1 : 0
  
  name          = "${var.gcp_network_name}-subnet"
  ip_cidr_range = "10.2.0.0/16"
  region        = substr(var.gcp_zone, 0, length(var.gcp_zone) - 2)
  network       = google_compute_network.custom[0].id
}
