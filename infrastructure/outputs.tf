output "master_external_ip" {
  value = yandex_compute_instance.master.network_interface[0].nat_ip_address
}

resource "local_file" "kubespray_inv" {
  filename = "${path.module}/../kubespray-inv/inventory.ini"
  content  = <<-EOT
    [all]
    master ansible_host=${yandex_compute_instance.master.network_interface[0].nat_ip_address} ip=${yandex_compute_instance.master.network_interface[0].ip_address} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_ed25519 ansible_ssh_common_args='-o StrictHostKeyChecking=no'
    node-1 ansible_host=${yandex_compute_instance.node[0].network_interface[0].ip_address} ip=${yandex_compute_instance.node[0].network_interface[0].ip_address} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_ed25519 ansible_ssh_common_args='-o StrictHostKeyChecking=no -o ProxyJump=ubuntu@${yandex_compute_instance.master.network_interface[0].nat_ip_address}'
    node-2 ansible_host=${yandex_compute_instance.node[1].network_interface[0].ip_address} ip=${yandex_compute_instance.node[1].network_interface[0].ip_address} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_ed25519 ansible_ssh_common_args='-o StrictHostKeyChecking=no -o ProxyJump=ubuntu@${yandex_compute_instance.master.network_interface[0].nat_ip_address}'

    [kube_control_plane]
    master

    [etcd]
    master

    [kube_node]
    node-1
    node-2

    [calico_rr]

    [k8s_cluster:children]
    kube_control_plane
    kube_node
    calico_rr
  EOT
}

output "nlb_external_ip" {
  description = "External IP of Yandex Network Load Balancer"
  value       = one(tolist(yandex_lb_network_load_balancer.nlb.listener)[0].external_address_spec).address
}
