resource "yandex_lb_target_group" "workers_tg" {
  name      = "workers-target-group"
  region_id = "ru-central1"

  dynamic "target" {
    for_each = yandex_compute_instance.node
    content {
      subnet_id = target.value.network_interface.0.subnet_id
      address   = target.value.network_interface.0.ip_address
    }
  }
}

resource "yandex_lb_network_load_balancer" "nlb" {
  name = "external-nlb"

  listener {
    name        = "test-app-listener"
    port        = 80
    target_port = 30080
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  listener {
    name        = "grafana-listener"
    port        = 3000
    target_port = 30300
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.workers_tg.id

    healthcheck {
      name = "http-app-check"
      http_options {
        port = 30080
        path = "/"
      }
    }
  }
}
