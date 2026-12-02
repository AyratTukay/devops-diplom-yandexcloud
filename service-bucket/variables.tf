variable "cloud_id" {
  type        = string
  default     = "b1gph1m6av09n0f8h06f"
  description = "https://cloud.yandex.ru/docs/resource-manager/operations/cloud/get-id"
}

variable "folder_id" {
  type        = string
  default     = "b1ga4hft0j50mk1sm7nq"
  description = "https://cloud.yandex.ru/docs/resource-manager/operations/folder/get-id"
}

variable "yc_token" {
  type      = string
  sensitive = true
}

variable "zone" {
  type        = string
  default     = "ru-central1-a"
  description = "https://cloud.yandex.ru/docs/overview/concepts/geo-scope"
}

variable "bucket_name" {
  default     = "bucket-terraform"
  type        = string
}

variable "sa_name" {
  description = "Service account name for Terraform"
  type        = string
  default     = "terraform-sa"
}

variable "sa_roles" {
  description = "Minimal required roles for infrastructure management"
  type        = list(string)
  default = [
    "vpc.admin",
    "vpc.publicAdmin",
    "compute.admin",
    "k8s.admin",
    "k8s.clusters.agent",
    "load-balancer.admin",
    "iam.serviceAccounts.user",
    "storage.admin",
    "container-registry.admin",
    "resource-manager.viewer",
    "dns.admin"
  ]
}