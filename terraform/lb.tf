resource "google_compute_instance_template" "web" {
  name_prefix  = "${var.env}-web-"
  machine_type = "e2-small"
  tags         = ["web"]
  disk {
    source_image = "debian-cloud/debian-12"
    boot         = true
    auto_delete  = true
  }
  network_interface {
    subnetwork = google_compute_subnetwork.this["web"].id
  }
  metadata_startup_script = "apt-get update && apt-get install -y nginx"
  lifecycle { create_before_destroy = true }
}

resource "google_compute_instance_group_manager" "web" {
  name               = "${var.env}-web-mig"
  zone               = "${var.region}-a"
  base_instance_name = "${var.env}-web"
  target_size        = var.web_size
  version { instance_template = google_compute_instance_template.web.id }
  named_port {
    name = "http"
    port = 80
  }
}

resource "google_compute_health_check" "web" {
  name = "${var.env}-web-hc"
  http_health_check {
    port         = 80
    request_path = "/"
  }
}

resource "google_compute_backend_service" "web" {
  name                  = "${var.env}-web-bes"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  health_checks         = [google_compute_health_check.web.id]
  backend { group = google_compute_instance_group_manager.web.instance_group }
}

resource "google_compute_url_map" "web" {
  name            = "${var.env}-web-urlmap"
  default_service = google_compute_backend_service.web.id
}

resource "google_compute_target_http_proxy" "web" {
  name    = "${var.env}-web-proxy"
  url_map = google_compute_url_map.web.id
}

resource "google_compute_global_address" "web" {
  name = "${var.env}-web-ip"
}

resource "google_compute_global_forwarding_rule" "web" {
  name                  = "${var.env}-web-fr"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.web.address
  port_range            = "80"
  target                = google_compute_target_http_proxy.web.id
}
