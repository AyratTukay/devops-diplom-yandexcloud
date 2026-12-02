variable "image_name" {
  type = string
  default = "ubuntu-2204-lts"
}

variable "cloud_id" {
  type        = string
  description = "https://cloud.yandex.ru/docs/resource-manager/operations/cloud/get-id"
}

variable "folder_id" {
  type        = string
  description = "https://cloud.yandex.ru/docs/resource-manager/operations/folder/get-id"
}

variable "zone" {
  type        = string
  default     = "ru-central1-a"
  description = "https://cloud.yandex.ru/docs/overview/concepts/geo-scope"
}

variable "admin_cidr" {
  type        = string
  description = "CIDR администратора для SSH и k8s API, например 203.0.113.10/32"
}

variable "node_zones" {
  type        = list(string)
  default     = ["ru-central1-d", "ru-central1-e"]
}
