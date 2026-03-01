#cloud provider
provider "google" {
  project = var.project_id
  region  = var.region
}

# Rede e Subnet (Foco em Always Free Tier - Iowa)
resource "google_compute_network" "vpc_temp" {
  name                    = var.vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet_temp" {
  name          = var.subnet_name
  network       = google_compute_network.vpc_temp.id
  region        = var.region
  ip_cidr_range = var.cidr_block
}

# Regras de Firewall
resource "google_compute_firewall" "allow_http_s" {
  name    = "allow-http-s"
  network = google_compute_network.vpc_temp.name
  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }
  source_ranges = ["0.0.0.0/0"]
}

resource "google_compute_firewall" "allow_internal" {
  name    = "allow-internal"
  network = google_compute_network.vpc_temp.name
  allow {
    protocol = "tcp"
    ports    = ["5432", "9000", "61616"]
  }
  source_ranges = [var.cidr_block]
}

resource "google_compute_firewall" "allow_iap_ssh" {
  name    = "allow-iap-ssh"
  network = google_compute_network.vpc_temp.name
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
  source_ranges = ["35.235.240.0/20"]
}

# Recursos de Computação
resource "google_compute_disk" "data_disk" {
  name = "hub-saap-dev-data"
  type = "pd-standard"
  size = var.disk_size
  zone = var.zone
}

resource "google_compute_instance" "dev_vm" {
  name         = "hub-saap-dev-vm"
  machine_type = var.machine_type
  zone         = var.zone

  scheduling {
    provisioning_model = "SPOT"
    preemptible        = true
    automatic_restart  = false
  }

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
    }
  }

  attached_disk {
    source      = google_compute_disk.data_disk.id
    device_name = "data-disk"
  }

  network_interface {
    network    = google_compute_network.vpc_temp.name
    subnetwork = google_compute_subnetwork.subnet_temp.name
    access_config {
      # Mantém IP Efêmero para validação
    }
  }
}