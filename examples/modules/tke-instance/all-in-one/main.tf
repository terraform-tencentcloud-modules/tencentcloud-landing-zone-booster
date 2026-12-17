locals {
  region = "ap-singapore"
  short_region = "sg"
  dependency = {
    tcr_id = "tcr-xxxxxxx" // tcr.outputs.tcr_id
    tcr_name = "test-tcr-random-xxxxxx" // tcr.outputs.tcr_name
    user_name = "2000000000" // tcr.outputs.user_name
    token = "xx.xx.xx-xx-xx-xx" // tcr.outputs.token
    internal_ip = "10.0.2.7" // tcr.output.access_ips[0]
  }
}

module "tke-all-in-one" {
  source = "../../../../modules/tke-instance"

  create_cam_strategy = false

  # cluster
  cluster_name              = "test-tke-cluster"
  cluster_version           = "1.28.3"
  cluster_level             = "L5"
  container_runtime         = "containerd"
  network_type              = "VPC-CNI" // Cluster network type, GR or VPC-CNI. Default is GR
  vpc_id                    = "vpc-xxxxxx"
  eni_subnet_ids            = ["subnet-xxxxxx", "subnet-xxxxxx", "subnet-xxxxxx"]
  cluster_service_cidr      = "192.168.128.0/17"
  cluster_max_service_num   = 32768 # this number must equal to the ip number of cluster_service_cidr
  cluster_max_pod_num       = 64
  cluster_cidr              = ""
  deletion_protection       = false

  cluster_os = "tlinux2.2(tkernel3)x86_64"
  claim_expired_seconds = 300

  auto_upgrade_cluster_level = false
  is_non_static_ip_mode = false
  node_name_type = "lan-ip"
  cluster_deploy_type = "MANAGED_CLUSTER"
  cluster_desc = "test cluster"
  cluster_ipvs = true
  ignore_cluster_cidr_conflict = false
  ignore_service_cidr_conflict = false
  upgrade_instances_follow_cluster = false
  vpc_cni_type = "tke-route-eni"
  kube_proxy_mode = null

  runtime_version = "1.6.9"

  # workers
  node_pool_global_config = {
    is_scale_in_enabled            = true
    expander                       = "random"
    ignore_daemon_sets_utilization = true
    max_concurrent_scale_in        = 5
    scale_in_delay                 = 15
    scale_in_unneeded_time         = 15
    scale_in_utilization_threshold = 30
    skip_nodes_with_local_storage  = false
    skip_nodes_with_system_pods    = true
  }

  # pod identity
  enable_pod_identity = true

  # self healing policies
  health_check_policies = {
    policy1 = {
      name = "all"
      rules = [
        {
          name                = "OOMKilling"
          auto_repair_enabled = true
          enabled             = true
        },
        {
          name                = "KubeletUnhealthy"
          auto_repair_enabled = true
          enabled             = true
        }
      ]
    }

  }


  # tags
  tags = {
    create: "terraform"
  }
  # labels
  labels = {
    "label1" = "value1",
    "label2" = "value2"
  }
}


output "all" {
  value = module.tke-all-in-one
}