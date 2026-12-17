terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.0.0"
    }
    tencentcloud = {
      source  = "tencentcloudstack/tencentcloud"
      version = ">=1.79.2"
    }
  }
}

provider "tencentcloud" {
  region = var.region
}

# It is recommended to use the vpc module to create vpc and subnets

resource "tencentcloud_vpc" "this" {
  name       = "guagua-ci-temp-test"
  cidr_block = "172.17.0.0/16"
}

resource "tencentcloud_subnet" "intranet" {
  availability_zone = var.available_zone
  name              = "guagua-ci-temp-test"
  vpc_id            = tencentcloud_vpc.this.id
  cidr_block        = "172.17.0.0/16"
  is_multicast      = false
}

resource "tencentcloud_eni" "eni" {
  name        = "ci-test-eni"
  vpc_id      = tencentcloud_vpc.this.id
  subnet_id   = tencentcloud_subnet.intranet.id
  description = "eni desc"
  ipv4_count  = 1
}

# It is recommended to use the security group module to create security group and rules
resource "tencentcloud_security_group" "this" {
  name = "tke-security-group"
}

resource "tencentcloud_security_group_lite_rule" "this" {
  security_group_id = tencentcloud_security_group.this.id

  ingress = [
    "ACCEPT#${var.accept_ip}#ALL#ALL",
    "DROP#0.0.0.0/0#ALL#ALL"
  ]

  egress = [
    "ACCEPT#0.0.0.0/0#ALL#ALL",
  ]
}

module "tencentcloud_tke" {
  source = "../../../../modules/tke-instance"

  vpc_id                   = tencentcloud_vpc.this.id
  intranet_subnet_id       = tencentcloud_subnet.intranet.id
  enhanced_monitor_service = true

  enable_event_persistence = true
  enable_cluster_audit_log = true

  tags = {
    module = "tke"
  }
  ###Critical configuration start###
  network_type   = "VPC-CNI"
  eni_subnet_ids = [tencentcloud_subnet.intranet.id]
  ### If you do not know how to choose cidr, you can refer to the process created in the console
  ##  https://console.tencentcloud.com/tke2/cluster/create?rid=1
  cluster_service_cidr = "10.0.0.0/22"
  cluster_cidr         = ""
  ##the cluster_max_service_num is determined according to cluster_service_cidr.Its default value is 256####
  cluster_max_service_num = 1024
}

provider "kubernetes" {
  host                   = module.tencentcloud_tke.cluster_endpoint
  cluster_ca_certificate = module.tencentcloud_tke.cluster_ca_certificate
  client_key             = base64decode(module.tencentcloud_tke.client_key)
  client_certificate     = base64decode(module.tencentcloud_tke.client_certificate)
}
