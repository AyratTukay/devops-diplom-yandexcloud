# Дипломный практикум в Yandex.Cloud. Тукаев Айрат.
  * [Цели:](#цели)
  * [Этапы выполнения:](#этапы-выполнения)
     * [Создание облачной инфраструктуры](#создание-облачной-инфраструктуры)
     * [Создание Kubernetes кластера](#создание-kubernetes-кластера)
     * [Создание тестового приложения](#создание-тестового-приложения)
     * [Подготовка cистемы мониторинга и деплой приложения](#подготовка-cистемы-мониторинга-и-деплой-приложения)
     * [Установка и настройка CI/CD](#установка-и-настройка-cicd)
  * [Что необходимо для сдачи задания?](#что-необходимо-для-сдачи-задания)
  * [Как правильно задавать вопросы дипломному руководителю?](#как-правильно-задавать-вопросы-дипломному-руководителю)

**Перед началом работы над дипломным заданием изучите [Инструкция по экономии облачных ресурсов](https://github.com/netology-code/devops-materials/blob/master/cloudwork.MD).**

---
## Цели:

1. Подготовить облачную инфраструктуру на базе облачного провайдера Яндекс.Облако.
2. Запустить и сконфигурировать Kubernetes кластер.
3. Установить и настроить систему мониторинга.
4. Настроить и автоматизировать сборку тестового приложения с использованием Docker-контейнеров.
5. Настроить CI для автоматической сборки и тестирования.
6. Настроить CD для автоматического развёртывания приложения.

---
## Этапы выполнения:


### Создание облачной инфраструктуры

Для начала необходимо подготовить облачную инфраструктуру в ЯО при помощи [Terraform](https://www.terraform.io/).

Особенности выполнения:

- Бюджет купона ограничен, что следует иметь в виду при проектировании инфраструктуры и использовании ресурсов;
Для облачного k8s используйте региональный мастер(неотказоустойчивый). Для self-hosted k8s минимизируйте ресурсы ВМ и долю ЦПУ. В обоих вариантах используйте прерываемые ВМ для worker nodes.

Предварительная подготовка к установке и запуску Kubernetes кластера.

1. Создайте сервисный аккаунт, который будет в дальнейшем использоваться Terraform для работы с инфраструктурой с необходимыми и достаточными правами. Не стоит использовать права суперпользователя
2. Подготовьте [backend](https://developer.hashicorp.com/terraform/language/backend) для Terraform:  
   а. Рекомендуемый вариант: S3 bucket в созданном ЯО аккаунте(создание бакета через TF)
   б. Альтернативный вариант:  [Terraform Cloud](https://app.terraform.io/)
3. Создайте конфигурацию Terrafrom, используя созданный бакет ранее как бекенд для хранения стейт файла. Конфигурации Terraform для создания сервисного аккаунта и бакета и основной инфраструктуры следует сохранить в разных папках.
4. Создайте VPC с подсетями в разных зонах доступности.
5. Убедитесь, что теперь вы можете выполнить команды `terraform destroy` и `terraform apply` без дополнительных ручных действий.
6. В случае использования [Terraform Cloud](https://app.terraform.io/) в качестве [backend](https://developer.hashicorp.com/terraform/language/backend) убедитесь, что применение изменений успешно проходит, используя web-интерфейс Terraform cloud.

Ожидаемые результаты:

1. Terraform сконфигурирован и создание инфраструктуры посредством Terraform возможно без дополнительных ручных действий, стейт основной конфигурации сохраняется в бакете или Terraform Cloud
2. Полученная конфигурация инфраструктуры является предварительной, поэтому в ходе дальнейшего выполнения задания возможны изменения.

---
### Создание Kubernetes кластера

На этом этапе необходимо создать [Kubernetes](https://kubernetes.io/ru/docs/concepts/overview/what-is-kubernetes/) кластер на базе предварительно созданной инфраструктуры.   Требуется обеспечить доступ к ресурсам из Интернета.

Это можно сделать двумя способами:

1. Рекомендуемый вариант: самостоятельная установка Kubernetes кластера.  
   а. При помощи Terraform подготовить как минимум 3 виртуальных машины Compute Cloud для создания Kubernetes-кластера. Тип виртуальной машины следует выбрать самостоятельно с учётом требовании к производительности и стоимости. Если в дальнейшем поймете, что необходимо сменить тип инстанса, используйте Terraform для внесения изменений.  
   б. Подготовить [ansible](https://www.ansible.com/) конфигурации, можно воспользоваться, например [Kubespray](https://kubernetes.io/docs/setup/production-environment/tools/kubespray/)  
   в. Задеплоить Kubernetes на подготовленные ранее инстансы, в случае нехватки каких-либо ресурсов вы всегда можете создать их при помощи Terraform.
2. Альтернативный вариант: воспользуйтесь сервисом [Yandex Managed Service for Kubernetes](https://cloud.yandex.ru/services/managed-kubernetes)  
  а. С помощью terraform resource для [kubernetes](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/kubernetes_cluster) создать **региональный** мастер kubernetes с размещением нод в разных 3 подсетях      
  б. С помощью terraform resource для [kubernetes node group](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/kubernetes_node_group)
  
Ожидаемый результат:

1. Работоспособный Kubernetes кластер.
2. В файле `~/.kube/config` находятся данные для доступа к кластеру.
3. Команда `kubectl get pods --all-namespaces` отрабатывает без ошибок.

---
### Создание тестового приложения

Для перехода к следующему этапу необходимо подготовить тестовое приложение, эмулирующее основное приложение разрабатываемое вашей компанией.

Способ подготовки:

1. Рекомендуемый вариант:  
   а. Создайте отдельный git репозиторий с простым nginx конфигом, который будет отдавать статические данные.  
   б. Подготовьте Dockerfile для создания образа приложения.  
2. Альтернативный вариант:  
   а. Используйте любой другой код, главное, чтобы был самостоятельно создан Dockerfile.

Ожидаемый результат:

1. Git репозиторий с тестовым приложением и Dockerfile.
2. Регистри с собранным docker image. В качестве регистри может быть DockerHub или [Yandex Container Registry](https://cloud.yandex.ru/services/container-registry), созданный также с помощью terraform.

---
### Подготовка cистемы мониторинга и деплой приложения

Уже должны быть готовы конфигурации для автоматического создания облачной инфраструктуры и поднятия Kubernetes кластера.  
Теперь необходимо подготовить конфигурационные файлы для настройки нашего Kubernetes кластера.

Цель:
1. Задеплоить в кластер [prometheus](https://prometheus.io/), [grafana](https://grafana.com/), [alertmanager](https://github.com/prometheus/alertmanager), [экспортер](https://github.com/prometheus/node_exporter) основных метрик Kubernetes.
2. Задеплоить тестовое приложение, например, [nginx](https://www.nginx.com/) сервер отдающий статическую страницу.

Способ выполнения:
1. Воспользоваться пакетом [kube-prometheus](https://github.com/prometheus-operator/kube-prometheus), который уже включает в себя [Kubernetes оператор](https://operatorhub.io/) для [grafana](https://grafana.com/), [prometheus](https://prometheus.io/), [alertmanager](https://github.com/prometheus/alertmanager) и [node_exporter](https://github.com/prometheus/node_exporter). Альтернативный вариант - использовать набор helm чартов от [bitnami](https://github.com/bitnami/charts/tree/main/bitnami).

### Деплой инфраструктуры в terraform pipeline

1. Если на первом этапе вы не воспользовались [Terraform Cloud](https://app.terraform.io/), то задеплойте и настройте в кластере [atlantis](https://www.runatlantis.io/) для отслеживания изменений инфраструктуры. Альтернативный вариант 3 задания: вместо Terraform Cloud или atlantis настройте на автоматический запуск и применение конфигурации terraform из вашего git-репозитория в выбранной вами CI-CD системе при любом комите в main ветку. Предоставьте скриншоты работы пайплайна из CI/CD системы.

Ожидаемый результат:
1. Git репозиторий с конфигурационными файлами для настройки Kubernetes.
2. Http доступ на 80 порту к web интерфейсу grafana.
3. Дашборды в grafana отображающие состояние Kubernetes кластера.
4. Http доступ на 80 порту к тестовому приложению.
5. Atlantis или terraform cloud или ci/cd-terraform
---
### Установка и настройка CI/CD

Осталось настроить ci/cd систему для автоматической сборки docker image и деплоя приложения при изменении кода.

Цель:

1. Автоматическая сборка docker образа при коммите в репозиторий с тестовым приложением.
2. Автоматический деплой нового docker образа.

Можно использовать [teamcity](https://www.jetbrains.com/ru-ru/teamcity/), [jenkins](https://www.jenkins.io/), [GitLab CI](https://about.gitlab.com/stages-devops-lifecycle/continuous-integration/) или GitHub Actions.

Ожидаемый результат:

1. Интерфейс ci/cd сервиса доступен по http.
2. При любом коммите в репозиторие с тестовым приложением происходит сборка и отправка в регистр Docker образа.
3. При создании тега (например, v1.0.0) происходит сборка и отправка с соответствующим label в регистри, а также деплой соответствующего Docker образа в кластер Kubernetes.

---
## Что необходимо для сдачи задания?

1. Репозиторий с конфигурационными файлами Terraform и готовность продемонстрировать создание всех ресурсов с нуля.
2. Пример pull request с комментариями созданными atlantis'ом или снимки экрана из Terraform Cloud или вашего CI-CD-terraform pipeline.
3. Репозиторий с конфигурацией ansible, если был выбран способ создания Kubernetes кластера при помощи ansible.
4. Репозиторий с Dockerfile тестового приложения и ссылка на собранный docker image.
5. Репозиторий с конфигурацией Kubernetes кластера.
6. Ссылка на тестовое приложение и веб интерфейс Grafana с данными доступа.
7. Все репозитории рекомендуется хранить на одном ресурсе (github, gitlab)
  
  
  
  
---
## Выполнение дипломного задания:  

---
### Создание облачной инфраструктуры

  Для выполнения данного пункта задания в корне папки с дипломной работой создаю две папки **service-bucket** и **infrastructure**.  
**Service-bucket** будет использоваться для создания сервичного аккаунта и S3 bucket.  
**Infrastructure** будет использоваться для создания конфигурацию Terrafrom и VPC с подсетями в разных зонах доступности.  

 В папке service-bucket создаю файлы. Структура имеет следующий вид:  
```
.
├── diplom.md
├── img
├── infrastructure
│   └── providers.tf
└── service-bucket
    ├── main.tf
    ├── outputs.tf
    ├── providers.tf
    └── variables.tf
```
Базовый блок конфигурации Terraform для провайдера Yandex Cloud (**providers.tf**):  
```
terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
      version = "~> 0.100"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.9.0"
    }
  }
  required_version = ">=1.5.0"
}

provider "yandex" {
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  token = var.yc_token
}
```
Блок переменных Terraform в Яндекс Облаке (**variables.tf**):  
```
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
```
Блок создания сервисного аккаунта и выдачи ему минимально необходимой роли, создание S3 бакета (**main.tf**):  
```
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
```
Файл **outputs.tf**.  
```
output "service_account_id" {
  value = yandex_iam_service_account.tf_sa.id
}
```
Конфигурация первой папки готова можем запустить.  
```
export TF_VAR_yc_token=$(yc iam create-token)
cd service-bucket
terraform init
terraform apply
```
Необходимые ресурсы созданы:  

  ![Скрин 1](img/img1.png)  

  ![Скрин 2](img/img2.png)  


Перехожу в папку **infrastructure** для создания конфигурации Terraform для настройки S3-бэкенда и создания сети VPC с тремя подсетями в разных зонах доступности.  
Пока структура дипломного задания следующая:  
```
.
├── diplom.md
├── img
│   ├── img1.png
│   └── img2.png
├── infrastructure
│   ├── backend.tfvars
│   ├── providers.tf
│   └── sa-key.json
└── service-bucket
    ├── main.tf
    ├── outputs.tf
    ├── providers.tf
    ├── terraform.tfstate
    ├── terraform.tfstate.backup
    └── variables.tf
```
Как видим конфигурация main.tf отработала, созданы файлы с секретами для дальнейшего использования.  
Создал файл **providers.tf**.  
```
terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
      version = "~> 0.100"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.9.0"
    }
  }
  required_version = ">=1.5.0"


  backend "s3" {
    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }
    region = "ru-central1"
    key    = "infrastructure/terraform.tfstate"

    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}

provider "yandex" {
  service_account_key_file = "${path.module}/sa-key.json"
  cloud_id                 = var.cloud_id
  folder_id                = var.folder_id
  zone                     = var.zone
}
```
Файл **variables.tf**.  
```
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
```
Файл **network.tf**.  
```
resource "yandex_vpc_network" "develop" {
  name = "develop-network"
}

resource "yandex_vpc_subnet" "subnet_a" {
  name           = "develop-subnet-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.develop.id
  v4_cidr_blocks = ["10.10.1.0/24"]
}

resource "yandex_vpc_subnet" "subnet_d" {
  name           = "develop-subnet-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.develop.id
  v4_cidr_blocks = ["10.10.2.0/24"]
}

resource "yandex_vpc_subnet" "subnet_e" {
  name           = "develop-subnet-e"
  zone           = "ru-central1-e"
  network_id     = yandex_vpc_network.develop.id
  v4_cidr_blocks = ["10.10.3.0/24"]
}
```
Конфигурации готовы, запускаем.  
```
terraform init -backend-config=backend.tfvars
terraform apply
```
 
  ![Скрин 3](img/img3.png)  

```
.
├── diplom.md
├── img
│   ├── img1.png
│   ├── img2.png
│   └── img3.png
├── infrastructure
│   ├── backend.tfvars
│   ├── network.tf
│   ├── providers.tf
│   ├── sa-key.json
│   └── variables.tf
└── service-bucket
    ├── main.tf
    ├── outputs.tf
    ├── providers.tf
    ├── terraform.tfstate
    ├── terraform.tfstate.backup
    └── variables.tf
```
Также видим что стейт основной конфигурации сохраняется в бакете.  

  ![Скрин 4](img/img4.png)  


---
### Создание Kubernetes кластера
При помощи Terraform подготовил 3 виртуальных машины Compute Cloud для создания Kubernetes-кластера. 
Конфигурация **vm.tf**:  
```
data "yandex_compute_image" "ubuntu" {
  family = var.image_name
}

resource "yandex_compute_instance" "master" {
  name                      = "master"
  hostname                  = "master"
  platform_id               = "standard-v2"
  allow_stopping_for_update = true
  zone                      = var.zone

  resources {
    cores         = 2
    memory        = 4
    core_fraction = 50
   }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      type     = "network-hdd"
      size     = 30
    }
  }

  metadata = {
    ssh-keys = "ubuntu:${file("~/.ssh/id_ed25519.pub")}"
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.subnet_a.id
    nat       = true
  }
  scheduling_policy {
    preemptible = false
  }
}

resource "yandex_compute_instance" "node" {
  name        = "node-${count.index + 1}"
  hostname    = "node-${count.index + 1}"
  count       = 2
  platform_id = "standard-v2"
  zone        = element(var.node_zones, count.index)
  resources {
    cores         = 2
    memory        = 4
    core_fraction = 50
   }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
      type     = "network-hdd"
      size     = 20
    }
  }

  metadata = {
    ssh-keys = "ubuntu:${file("~/.ssh/id_ed25519.pub")}"
  }

  network_interface {
    subnet_id = element([yandex_vpc_subnet.subnet_d.id, yandex_vpc_subnet.subnet_e.id], count.index)
    nat       = true
  }
  scheduling_policy {
    preemptible = true
  }
}

```
Ansible будет подключаться по внутренним IP. Создаю файл **outputs.tf** для автоматического создания файла inventory.ini.  
```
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

output "Ingress_Load_Balancer_Address" {
  value       = yandex_lb_network_load_balancer.lb-ingress.listener.*.external_address_spec[0].*.address
  description = "Адрес сетевого балансировщика для Ingress"
}
```


```
terraform init -reconfigure -backend-config=backend.tfvars
```
Создаю директорию kubespray-inv и запускаю терраформ, получаем 3 виртуальных машины на Compute Cloud.  

  ![Скрин 5](img/img5.png)  

Устанавливаю балансировщик. Создаю файл **lb.tf**.  
```
resource "yandex_lb_target_group" "lb-group" {
  name      = "lb-group"
  region_id = "ru-central1"

  dynamic "target" {
    for_each = yandex_compute_instance.node
    content {
      subnet_id = target.value.network_interface[0].subnet_id
      address   = target.value.network_interface[0].ip_address
    }
  }
}

resource "yandex_lb_network_load_balancer" "lb-ingress" {
  name = "lb-ingress"

  listener {
    name        = "lb-ingress"
    port        = 80
    target_port = 30080
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.lb-group.id

    healthcheck {
      name = "http-healthcheck"
      tcp_options {
        port = 30080
      }
    }
  }
  depends_on = [yandex_lb_target_group.lb-group]
}
```
  ![Скрин 5.1](img/img5.1.png)  


При ProxyJump подключениие с master на nodы использует мой локальный приватный ключ id_ed25519, перед запуском ansible-playbook добавляю ключ в ssh-agent. Он автоматически выполнит аутентификацию на приватных нодах без копирования приватного ключа на master.   
```
eval $(ssh-agent -s)
ssh-add ~/.ssh/id_ed25519

```
Подготовливаю Kubespray и запускаю установку кластера:
```
cd ..
git clone https://github.com/kubernetes-sigs/kubespray.git
cd kubespray
python3 -m venv venv
source venv/bin/activate
pip install -U pip
pip install -r requirements.txt

cp -rfp inventory/sample inventory/mycluster
cp ../kubespray-inv/inventory.ini inventory/mycluster/inventory.ini

# Добавляю внешний IP мастера в сертификат API-сервера
echo "supplementary_addresses_in_ssl_keys: [51.250.93.28]" >> inventory/mycluster/group_vars/k8s_cluster/k8s-cluster.yml
echo "local_path_provisioner_enabled: true" >> inventory/mycluster/group_vars/k8s_cluster/k8s-cluster.yml

# Запускаю установку Kubernetes
ansible-playbook -i inventory/mycluster/inventory.ini -b -v cluster.yml
```
  ![Скрин 6](img/img6.png)  

Копирую свежий конфиг кластера с мастер-ноды.
```
mkdir -p ~/.kube
ssh -i ~/.ssh/id_ed25519 ubuntu@51.250.93.28 "sudo cat /etc/kubernetes/admin.conf" > ~/.kube/config
chmod 600 ~/.kube/config
```
В конфигурационном файле меняю внутренний IP на публичный IP мастера.
В результате мы получили:  
1. Работоспособный Kubernetes кластер.  
2. В файле `~/.kube/config` находятся данные для доступа к кластеру.  

  ![Скрин 7](img/img7.png)  

3. Команда `kubectl get pods --all-namespaces` отрабатывает без ошибок.  

  ![Скрин 8](img/img8.png)  
  
  

---
### Создание тестового приложения
Создаю git репозиторий **test-app** для тестового приложения. Заполняю его следующим содержимым:  
```
.
├── Dockerfile
├── html
│   └── index.html
└── nginx.conf
```
Простая html страница (**index.html**).  
```
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <title>Test App</title>
</head>
<body>
    <h1>Тестовое приложение дипломной работы</h1>
    <h1>Тукаев Айрат</h1>
    <p>Версия: 1.0.0</p>
</body>
</html>
```
Конфигурация для nginx (**nginx.conf**).  
```
server {
    listen 80;
    server_name localhost;

    location / {
        root /usr/share/nginx/html;
        index index.html;
    }
}
```
**Dockerfile** для создания образа приложения.  
```
FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY html/ /usr/share/nginx/html/
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```
Отправляю репозиторий в [GitHub](https://github.com/AyratTukay/test-app).  
Образ буду загружать в Yandex Container Registry. Создаю реестр в Yandex Cloud.  
```
yc container registry create --name my-registry --folder-id b1ga4hft0j50mk1sm7nq
```
Авторизирую Docker и загружаю образ: 
```
yc container registry configure-docker
docker tag tukay72/test-app:v1.0.0 cr.yandex/<REGISTRY_ID>/test-app:v1.0.0
docker push cr.yandex/<REGISTRY_ID>/test-app:v1.0.0
```
  ![Скрин 9](img/img9.png)  

  ![Скрин 10](img/img10.png)  


---
### Подготовка cистемы мониторинга и деплой приложения
Воспользуюсь предложенным пакетом **kube-prometheus**. Проверяю свою версию кубернетес на мастер ноде командой ```kubectl version```. И клонирую свою версию kube-prometheus в папку с проектом.  
```
cd ~/devops-diplom-yandexcloud
git clone https://github.com/prometheus-operator/kube-prometheus.git
cd kube-prometheus
```
Установливаю CRD и компоненты мониторинга согласно инструкции на гитхаб.  
```
kubectl apply --server-side -f manifests/setup
kubectl wait \
	--for condition=Established \
	--all CustomResourceDefinition \
	--namespace=monitoring
kubectl apply -f manifests/
```
Проверяю статус запуска подов: 
```
kubectl get pods -n monitoring
```
  ![Скрин 12](img/img12.png)  


  ![Скрин 13](img/img13.png)  

Видим что поды и сервисы запущены. Только grafana имеет формат Cluster IP и недоступен по внешему IP. Поэтому меняю тип сервиса на NodePort. Также удаляю ограничивающую NetworkPolicy для Grafana. Он запрещает внешний трафик к подам мониторинга.  
```
kubectl delete networkpolicy grafana -n monitoring
# сервис на NodePort
kubectl patch svc grafana -n monitoring -p '{"spec": {"type": "NodePort", "ports": [{"name": "http", "port": 3000, "targetPort": "http", "nodePort": 30300}]}}'
```
   ![Скрин 14](img/img14.png)  

Проверяю работу Grafana. Перехожу на страницу http://51.250.93.28:30300/. Страница открывается, но prometheus показывает ошибку "Data source not found". Удалось достичь работоспособности путём замены образа в grafana на стабильный релиз.  
```
kubectl set image deployment/grafana grafana=grafana/grafana:11.2.2 -n monitoring
kubectl rollout status deployment grafana -n monitoring
```
В итоге дашборды заработали.  
   ![Скрин 15](img/img15.png)  

Разверну тестовое приложение. Для этого создаю конфигурацию **app.yaml**.  
```
apiVersion: v1
kind: Namespace
metadata:
  name: test-app
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: test-nginx-app
  namespace: test-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: test-nginx-app
  template:
    metadata:
      labels:
        app: test-nginx-app
    spec:
      imagePullSecrets:
        - name: ycr-secret
      affinity:
        podAntiAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
            - weight: 100
              podAffinityTerm:
                labelSelector:
                  matchLabels:
                    app: test-nginx-app
                topologyKey: kubernetes.io/hostname
      containers:
        - name: nginx
          image: cr.yandex/crpdtjg2rugtfvocd2ft/test-app:v1.0.0
          ports:
            - containerPort: 80
          resources:
            requests:
              cpu: "50m"
              memory: "64Mi"
            limits:
              cpu: "200m"
              memory: "128Mi"
---
apiVersion: v1
kind: Service
metadata:
  name: test-nginx-service
  namespace: test-app
spec:
  type: NodePort
  selector:
    app: test-nginx-app
  ports:
    - protocol: TCP
      port: 80
      nodePort: 30080
```
Создаю namespace test-app и IAM-токен:  
```
kubectl create namespace test-app
kubectl create secret docker-registry ycr-secret \
  --namespace=test-app \
  --docker-server=cr.yandex \
  --docker-username=iam \
  --docker-password="$(yc iam create-token)"
```
Разворачиваю приложение:
```
kubectl apply -f app.yaml
```
   ![Скрин 16](img/img16.png)  

   ![Скрин 17](img/img17.png)  

Приложение доступно по публичному IP мастера и по IP балансировщика.   

### Деплой инфраструктуры в terraform pipeline
В результате выполнения этого задания я должен получить http доступ на 80 порту к web интерфейсу grafana и http доступ на 80 порту к тестовому приложению. Для этого буду использовать Ingress NGINX Controller. Устанавливаю Ingress и переключаю порты.  
```
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.9.6/deploy/static/provider/cloud/deploy.yaml

# Освобождаем NodePort 30080 и 30300
kubectl patch svc test-nginx-service -n test-app -p '{"spec": {"type": "ClusterIP"}}'
kubectl patch svc grafana -n monitoring -p '{"spec": {"type": "ClusterIP"}}'

# Назначаем NodePort 30080 на Ingress NGINX
kubectl patch svc ingress-nginx-controller -n ingress-nginx -p '{"spec": {"type": "NodePort", "ports": [{"name": "http", "port": 80, "targetPort": "http", "nodePort": 30080}, {"name": "https", "port": 443, "targetPort": "https", "nodePort": 30443}]}}'
```
Проверяю под контроллера:  
```
kubectl get pods -n ingress-nginx
```
   ![Скрин 19](img/img19.png)  

Nginx-controller установился только на node1. Увеличиваю количество реплик.  

```
kubectl scale deployment ingress-nginx-controller -n ingress-nginx --replicas=2
kubectl patch deployment ingress-nginx-controller -n ingress-nginx --type=strategic -p '
{
  "spec": {
    "template": {
      "spec": {
        "affinity": {
          "podAntiAffinity": {
            "requiredDuringSchedulingIgnoredDuringExecution": [
              {
                "labelSelector": {
                  "matchLabels": {
                    "app.kubernetes.io/component": "controller",
                    "app.kubernetes.io/instance": "ingress-nginx"
                  }
                },
                "topologyKey": "kubernetes.io/hostname"
              }
            ]
          }
        }
      }
    }
  }
}'
```
Проверяю:
```
kubectl get pods -n ingress-nginx -o wide
kubectl get endpointslices -n ingress-nginx -l kubernetes.io/service-name=ingress-nginx-controller
```
   ![Скрин 22](img/img22.png)  

Обновляю код **lb.tf**. Оставляю один listener на 80 порту и меняю healthcheck.  
```
resource "yandex_lb_network_load_balancer" "lb-ingress" {
  name = "lb-ingress"

  listener {
    name        = "lb-ingress"
    port        = 80
    target_port = 30080
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.lb-group.id

    healthcheck {
      name = "http-healthcheck"
      tcp_options {
        port = 30080
      }
    }
  }
  depends_on = [yandex_lb_target_group.lb-group]
}
```
Применяю изменения.  
Создаю Ingress-ресурсы для приложения и Grafana (**ingress.yaml**).  
```
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: test-app-ingress
  namespace: test-app
spec:
  ingressClassName: nginx
  rules:
    - host: app.51.250.77.177.nip.io
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: test-nginx-service
                port:
                  number: 80
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: grafana-ingress
  namespace: monitoring
spec:
  ingressClassName: nginx
  rules:
    - host: grafana.51.250.77.177.nip.io
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: grafana
                port:
                  number: 3000
```
Применяю манифест.  
```
cd ~/devops-diplom-yandexcloud/manifest
kubectl apply -f ingress.yaml
```
   ![Скрин 20](img/img20.png)  

   ![Скрин 21](img/img21.png)  

Получили:  
1. Http доступ на 80 порту к web интерфейсу grafana.
3. Дашборды в grafana отображающие состояние Kubernetes кластера.
4. Http доступ на 80 порту к тестовому приложению.

### Установка и настройка CI/CD

CI/CD буду настраивать с использованием GitHub Actions.  
Создаю отдельный сервисный аккаунт на Yandex Cloud для CI с правами container-registry.images.pusher и container-registry.images.puller. Также создам ключ который нужен будет для GitHub Secrets.   
```
mkdir -p ~/yc-secrets
chmod 700 ~/yc-secrets
FOLDER_ID="b1ga4hft0j50mk1sm7nq"
CI_SA_ID=$(yc iam service-account create --name ci-sa --folder-id "$FOLDER_ID" --format json | jq -r .id)
yc resource-manager folder add-access-binding --folder-id "$FOLDER_ID" --role container-registry.images.pusher --service-account-id "$CI_SA_ID"
yc resource-manager folder add-access-binding --folder-id "$FOLDER_ID" --role container-registry.images.puller --service-account-id "$CI_SA_ID"
yc iam key create --service-account-id "$CI_SA_ID" --output ~/yc-secrets/ci-sa-key.json
```
   ![Скрин 23](img/img23.png)  

Загружаю ключ в каталог проекта test-app.  
```
cd ~/test-app
gh secret set YC_SA_KEY < ~/yc-secrets/ci-sa-key.json
```

Создаю workflow из двух частей: часть для CI - сборка и отправка в регистр Docker образа при любом коммите в репозитории с тестовым приложением;  
                                часть для CD - сборка и отправка с соответствующим label в регистри, а также деплой соответствующего Docker образа в кластер Kubernetes при создании тега.  

Часть для CI **ci-cd.yaml**  
```
name: Build and Push
on:
  push:
    branches:
      - main
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Get IAM token
        id: iam
        uses: yc-actions/yc-iam-token@v1
        with:
          yc-sa-json-credentials: ${{ secrets.YC_SA_KEY }}

      - name: Login to Yandex Container Registry
        uses: docker/login-action@v3
        with:
          registry: cr.yandex
          username: iam
          password: ${{ steps.iam.outputs.token }}

      - name: Build and Push Docker image
        env:
          REGISTRY_ID: crpdtjg2rugtfvocd2ft
          IMAGE_TAG: ${{ github.sha }}
        run: |
          docker build -t cr.yandex/$REGISTRY_ID/test-app:$IMAGE_TAG .
          docker push cr.yandex/$REGISTRY_ID/test-app:$IMAGE_TAG
```

Проверяю работу сборки и отправки образа на Container Registry яндекса. На тестовую страницу добавляю изображение. Всё работает, образ обновился. 
```
git add .
git commit -m "добавил изображение"
git push origin
```


   ![Скрин 25](img/img25.png)  

   ![Скрин 26](img/img26.png)    

   ![Скрин 27](img/img27.png)   

Переходим к настройке CD.  
Создаю папку k8s и в ней конфигурацию **deployment.yaml**.  
```
name: Build and Deploy
on:
  push:
    branches:
      - main
    tags:
      - 'v*.*.*'
  workflow_dispatch:
  
env:
  REGISTRY_ID: crpdtjg2rugtfvocd2ft
  IMAGE_NAME: test-app
  K8S_NAMESPACE: test-app
  K8S_DEPLOYMENT: test-nginx-app
  K8S_CONTAINER: nginx
  KUBECONFIG: /home/runner/.kube/config

jobs:
  build-and-push:
    name: Build & Push Docker image
    runs-on: ubuntu-latest
    outputs:
      image_tag: ${{ steps.vars.outputs.IMAGE_TAG }}
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Determine image tag
        id: vars
        run: |
          if [[ "${GITHUB_REF_TYPE}" == "tag" ]]; then
            echo "IMAGE_TAG=${GITHUB_REF_NAME}" >> "$GITHUB_OUTPUT"
          else
            echo "IMAGE_TAG=${GITHUB_SHA::7}" >> "$GITHUB_OUTPUT"
          fi
      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Get IAM token
        id: iam
        uses: yc-actions/yc-iam-token@v1
        with:
          yc-sa-json-credentials: ${{ secrets.YC_SA_KEY }}

      - name: Login to Yandex Container Registry
        uses: docker/login-action@v3
        with:
          registry: cr.yandex
          username: iam
          password: ${{ steps.iam.outputs.token }}

      - name: Build and Push Docker image
        uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          provenance: false
          tags: |
            cr.yandex/${{ env.REGISTRY_ID }}/${{ env.IMAGE_NAME }}:${{ steps.vars.outputs.IMAGE_TAG }}
            ${{ github.ref_type == 'branch' && format('cr.yandex/{0}/{1}:latest', env.REGISTRY_ID, env.IMAGE_NAME) || '' }}
```
 
Получаю сертификат kubernetes.  
```
sudo kubectl --kubeconfig=/etc/kubernetes/admin.conf config view --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}'
```
Добавляю адрес Kubernetes API.  
```
gh secret set K8S_SERVER --body 'https://51.250.93.28:6443'
```
Добавляю полученный сертификат.  
```
gh secret set K8S_CA
```
Обновляю содержание конфигурации **ci-cd.yaml**.  
```
name: Build and Deploy
on:
  push:
    branches:
      - main
    tags:
      - 'v*.*.*'
  workflow_dispatch:

env:
  REGISTRY_ID: crpdtjg2rugtfvocd2ft
  IMAGE_NAME: test-app
  K8S_NAMESPACE: test-app
  K8S_DEPLOYMENT: test-nginx-app
  K8S_CONTAINER: nginx
  KUBECONFIG: /home/runner/.kube/config

jobs:
  build-and-push:
    name: Build & Push Docker image
    runs-on: ubuntu-latest
    outputs:
      image_tag: ${{ steps.vars.outputs.IMAGE_TAG }}
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Determine image tag
        id: vars
        run: |
          if [[ "${GITHUB_REF_TYPE}" == "tag" ]]; then
            echo "IMAGE_TAG=${GITHUB_REF_NAME}" >> "$GITHUB_OUTPUT"
          else
            echo "IMAGE_TAG=${GITHUB_SHA::7}" >> "$GITHUB_OUTPUT"
          fi
      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Get IAM token
        id: iam
        uses: yc-actions/yc-iam-token@v1
        with:
          yc-sa-json-credentials: ${{ secrets.YC_SA_KEY }}

      - name: Login to Yandex Container Registry
        uses: docker/login-action@v3
        with:
          registry: cr.yandex
          username: iam
          password: ${{ steps.iam.outputs.token }}

      - name: Build and Push Docker image
        uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          provenance: false
          tags: |
            cr.yandex/${{ env.REGISTRY_ID }}/${{ env.IMAGE_NAME }}:${{ steps.vars.outputs.IMAGE_TAG }}
            ${{ github.ref_type == 'branch' && format('cr.yandex/{0}/{1}:latest', env.REGISTRY_ID, env.IMAGE_NAME) || '' }}

  deploy:
    name: Deploy to Kubernetes
    needs: build-and-push
    if: github.ref_type == 'tag'
    runs-on: ubuntu-latest

    steps:
      - name: Prepare kubeconfig
        run: |
          mkdir -p /home/runner/.kube
          printf '%s\n' "${{ secrets.KUBECONFIG }}" > $KUBECONFIG
          chmod 600 $KUBECONFIG

      - name: Install kubectl
        uses: azure/setup-kubectl@v4
        with:
          version: 'v1.29.0'

      - name: Verify cluster access
        run: kubectl get nodes

      - name: Create/Update Registry Secret
        env:
          YC_SA_KEY: ${{ secrets.YC_SA_KEY }}
        run: |
          echo "$YC_SA_KEY" > key.json
          # Создаем секрет с именем ycr-secret (как в deployment.yaml)
          kubectl create secret docker-registry ycr-secret \
            --docker-server=cr.yandex \
            --docker-username=json_key \
            --docker-password="$(cat key.json)" \
            -n ${{ env.K8S_NAMESPACE }} \
            --dry-run=client -o yaml | kubectl apply -f -
          rm key.json

      - name: Update deployment image
        env:
          IMAGE_TAG: ${{ needs.build-and-push.outputs.image_tag }}
        run: |
          kubectl -n "${{ env.K8S_NAMESPACE }}" set image \
            deployment/"${{ env.K8S_DEPLOYMENT }}" \
            "${{ env.K8S_CONTAINER }}=cr.yandex/${{ env.REGISTRY_ID }}/${{ env.IMAGE_NAME }}:${IMAGE_TAG}"

      - name: Wait for rollout
        run: |
          kubectl -n "${{ env.K8S_NAMESPACE }}" rollout status \
            deployment/"${{ env.K8S_DEPLOYMENT }}" --timeout=180s
```
Отправляю изменения в репозиторий.  
```
git add .
git commit -m "добавил этап cd в ci-cd.yaml"
git push origin
```
   ![Скрин 28](img/img28.png)  

Как видим обновление образа на Container Registry выполнилось, а деплой образа в кластер Kubernetes не было.  
Добавляю новый тег и пушу в гитхаб.  
```
git add .
git commit -m 'v1.0.4'
git tag v1.0.4
git push origin main --tags
```
   ![Скрин 29](img/img29.png)  

   ![Скрин 30](img/img30.png)  

Оба этапа прошли успешно. Тестовая страница обновилась, появилось изображение.  


Все ожидаемые результаты по дипломному проекту выполнены. Инфраструктура развёрнута, Kubernetes кластер работает, система могиторинга настроена. Сборка тестового приложения с использованием Docker-контейнеров работает. Настроены CI для автоматической сборки и тестирования, CD для автоматического развёртывания приложения.   
Ссылка на [тестовую страницу](http://app.51.250.77.177.nip.io).  
Ссылка на [страницу grafana](http://grafana.51.250.77.177.nip.io). Логин: admin, пароль:1976.  
Ссылка на [репозиторий test-app](https://github.com/AyratTukay/test-app).  
Для оперативной связи: +79172722290, макс или телеграмм (вдруг ноды отключатся).  
