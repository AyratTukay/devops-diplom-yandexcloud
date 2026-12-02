resource "yandex_vpc_security_group" "k8s" {
  name       = "k8s-sg"
  network_id = yandex_vpc_network.develop.id

  egress {
    protocol       = "ANY"
    description    = "исходящий: Container Registry, Object Storage, Docker Hub"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 0
    to_port        = 65535
  }
  ingress {
    protocol       = "TCP"
    v4_cidr_blocks = [var.admin_cidr]
    port      = 22
  }
  ingress {
    protocol       = "TCP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port      = 80
  }
  ingress {
    protocol       = "TCP"
    v4_cidr_blocks = [var.admin_cidr]
    port      = 6443
  }
  ingress {
    protocol       = "TCP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port      = 443
  }
  ingress {
    protocol       = "ANY"
    v4_cidr_blocks = ["10.10.0.0/16"]
    port      = 65535
  }
}