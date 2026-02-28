# Rede e Subnet em São Paulo
resource "google_compute_network" "vpc_temp" {
  name                    = var.vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet_temp" {
  name          = var.subnet_name
  network       = google_compute_network.vpc_temp.id
  region        = "southamerica-east1"
  ip_cidr_range = var.cidr_block
}

# Firewall: Público (HTTP/S), Interno e IAP [cite: 37]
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
  source_ranges = ["35.235.240.0/20"] # Range padrão do IAP [cite: 37]
}

# Disco e Instância GCE (Ubuntu 24.04) [cite: 16, 19]
resource "google_compute_disk" "data_disk" {
  name = "hub-saap-dev-data"
  type = "pd-standard"
  size = var.disk_size
  zone = "southamerica-east1-a"
}

resource "google_compute_instance" "dev_vm" {
  name         = "hub-saap-dev-vm"
  machine_type = var.machine_type
  zone         = "southamerica-east1-a"

  scheduling {
    provisioning_model = "SPOT" # Modelo de custo reduzido [cite: 16]
    preemptible        = true
    automatic_restart  = false
  }

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64" # Versão Noble Numbat [cite: 19]
    }
  }

  attached_disk {
    source      = google_compute_disk.data_disk.id
    device_name = "data-disk"
  }

  network_interface {
    network    = google_compute_network.vpc_temp.name
    subnetwork = google_compute_subnetwork.subnet_temp.name
    access_config {} # IP Efêmero [cite: 16]
  }
}