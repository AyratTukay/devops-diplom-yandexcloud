variable "image_name" {
  type = string
  default = "ubuntu-2204-lts"
}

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

variable "zone" {
  type        = string
  default     = "ru-central1-a"
  description = "https://cloud.yandex.ru/docs/overview/concepts/geo-scope"
}

variable "bucket_name" {
  type = string
  default     = "bucket-terraform"
}

variable "node_zones" {
  type        = list(string)
  default     = ["ru-central1-d", "ru-central1-a"]
}
