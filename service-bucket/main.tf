# Сервисный аккаунт для управления инфраструктурой через Terraform
resource "yandex_iam_service_account" "tf_sa" {
  name        = var.sa_name
  description = "Service account for Terraform infrastructure management"
  folder_id   = var.folder_id
}

resource "yandex_resourcemanager_folder_iam_member" "tf_sa_roles" {
  for_each  = toset(var.sa_roles)
  folder_id = var.folder_id
  role      = each.key
  member    = "serviceAccount:${yandex_iam_service_account.tf_sa.id}"
}

resource "time_sleep" "wait_for_iam" {
  depends_on      = [yandex_resourcemanager_folder_iam_member.tf_sa_roles]
  create_duration = "15s"
}

# Статический ключ доступа для работы с Object Storage (S3)
resource "yandex_iam_service_account_static_access_key" "tf_sa_static_key" {
  service_account_id = yandex_iam_service_account.tf_sa.id
  description        = "Static access key for Terraform S3 backend"
}

# Авторизованный ключ для самого провайдера Yandex Cloud
resource "yandex_iam_service_account_key" "tf_sa_auth_key" {
  service_account_id = yandex_iam_service_account.tf_sa.id
  description        = "Authorized key for Terraform provider"
}

# S3 бакет для хранения terraform.tfstate
resource "yandex_storage_bucket" "tf_state" {
  access_key = yandex_iam_service_account_static_access_key.tf_sa_static_key.access_key
  secret_key = yandex_iam_service_account_static_access_key.tf_sa_static_key.secret_key
  bucket     = var.bucket_name

  # Включаем версионирование для защиты стейт-файла от случайного повреждения
  versioning {
    enabled = true
  }

  # Позволяет удалить бакет при terraform destroy, даже если в нем есть файлы
  force_destroy = true

  depends_on = [time_sleep.wait_for_iam]
}

# Автоматическая генерация файла ключа в папку infrastructure
resource "local_file" "sa_key_file" {
  content = jsonencode({
    id                 = yandex_iam_service_account_key.tf_sa_auth_key.id
    service_account_id = yandex_iam_service_account_key.tf_sa_auth_key.service_account_id
    created_at         = yandex_iam_service_account_key.tf_sa_auth_key.created_at
    key_algorithm      = yandex_iam_service_account_key.tf_sa_auth_key.key_algorithm
    public_key         = yandex_iam_service_account_key.tf_sa_auth_key.public_key
    private_key        = yandex_iam_service_account_key.tf_sa_auth_key.private_key
  })
  filename        = "${path.module}/../infrastructure/sa-key.json"
  file_permission = "0600"
}

resource "local_file" "backend_config" {
  content = <<-EOT
    bucket   = "${yandex_storage_bucket.tf_state.bucket}"
    key      = "infrastructure/terraform.tfstate"
    region   = "ru-central1"
    endpoints = { s3 = "https://storage.yandexcloud.net"}

    access_key = "${yandex_iam_service_account_static_access_key.tf_sa_static_key.access_key}"
    secret_key = "${yandex_iam_service_account_static_access_key.tf_sa_static_key.secret_key}"

    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
  EOT
  filename        = "${path.module}/../infrastructure/backend.tfvars"
  file_permission = "0600"
}