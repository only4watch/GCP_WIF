resource "google_compute_network" "vpc" {
  name                    = "${var.env}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "this" {
  for_each                 = var.subnets
  name                     = "${var.env}-${each.key}"
  network                  = google_compute_network.vpc.id
  region                   = var.region
  ip_cidr_range            = each.value.cidr
  private_ip_google_access = true
}

resource "google_compute_firewall" "allow_hc" {
  name          = "${var.env}-allow-hc"
  network       = google_compute_network.vpc.id
  source_ranges = ["35.191.0.0/16", "130.211.0.0/22"]
  target_tags   = ["web"]
  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
}

resource "google_compute_router" "router" {
  name    = "${var.env}-router"
  network = google_compute_network.vpc.id
  region  = var.region
}

resource "google_compute_router_nat" "nat" {
  name                               = "${var.env}-nat"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}
