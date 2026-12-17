################################################################################
### SCF Functions
################################################################################
resource "tencentcloud_scf_function" "function" {
  name              = var.function.name
  namespace         = var.function.namespace
  handler           = var.function.image_config != null ? null : var.function.handler
  runtime           = var.function.runtime
  description       = var.function.description
  mem_size          = var.function.mem_size
  timeout           = var.function.timeout
  environment       = var.function.environment
  role              = var.function.role
  cls_logset_id     = var.function.cls_logset_id
  cls_topic_id      = var.function.cls_topic_id
  func_type         = var.function.func_type
  enable_public_net = var.function.enable_public_net
  enable_eip_config = var.function.enable_eip_config
  dns_cache         = var.function.dns_cache
  async_run_enable  = var.function.async_run_enable
  l5_enable         = var.function.l5_enable

  # Code source - COS (only when not using image)
  cos_bucket_name   = var.function.image_config == null ? var.function.cos_bucket_name : null
  cos_object_name   = var.function.image_config == null ? var.function.cos_object_name : null
  cos_bucket_region = var.function.image_config == null ? var.function.cos_bucket_region : null

  # Code source - Zip (only when not using image)
  zip_file = var.function.image_config == null ? var.function.zip_file : null

  # VPC
  vpc_id    = var.function.vpc_id
  subnet_id = var.function.subnet_id

  # Image config
  dynamic "image_config" {
    for_each = var.function.image_config != null ? [var.function.image_config] : []
    content {
      image_type                 = image_config.value.image_type
      image_uri                  = image_config.value.image_uri
      registry_id                = image_config.value.registry_id
      command                    = image_config.value.command
      args                       = image_config.value.args
      entry_point                = image_config.value.entry_point
      image_port                 = image_config.value.image_port
      container_image_accelerate = image_config.value.container_image_accelerate
    }
  }

  # Intranet config
  dynamic "intranet_config" {
    for_each = var.function.intranet_config != null ? [var.function.intranet_config] : []
    content {
      ip_fixed = intranet_config.value.ip_fixed
    }
  }

  # Instance concurrency config
  dynamic "instance_concurrency_config" {
    for_each = var.function.instance_concurrency_config != null ? [var.function.instance_concurrency_config] : []
    content {
      dynamic_enabled            = instance_concurrency_config.value.dynamic_enabled
      max_concurrency            = instance_concurrency_config.value.max_concurrency
      instance_isolation_enabled = instance_concurrency_config.value.instance_isolation_enabled
      type                       = instance_concurrency_config.value.type

      dynamic "mix_node_config" {
        for_each = instance_concurrency_config.value.mix_node_config != null ? instance_concurrency_config.value.mix_node_config : []
        content {
          node_spec = mix_node_config.value.node_spec
          num       = mix_node_config.value.num
        }
      }

      dynamic "session_config" {
        for_each = instance_concurrency_config.value.session_config != null ? [instance_concurrency_config.value.session_config] : []
        content {
          session_source                           = session_config.value.session_source
          session_name                             = session_config.value.session_name
          maximum_concurrency_session_per_instance = session_config.value.maximum_concurrency_session_per_instance
          maximum_ttl_in_seconds                   = session_config.value.maximum_ttl_in_seconds
          maximum_idle_time_in_seconds             = session_config.value.maximum_idle_time_in_seconds
          session_path                             = session_config.value.session_path
          idle_timeout_strategy                    = session_config.value.idle_timeout_strategy
        }
      }
    }
  }

  # CFS config
  dynamic "cfs_config" {
    for_each = var.function.cfs_config != null ? var.function.cfs_config : []
    content {
      cfs_id           = cfs_config.value.cfs_id
      mount_ins_id     = cfs_config.value.mount_ins_id
      local_mount_dir  = cfs_config.value.local_mount_dir
      remote_mount_dir = cfs_config.value.remote_mount_dir
      user_id          = cfs_config.value.user_id
      user_group_id    = cfs_config.value.user_group_id
    }
  }

  # Layers
  dynamic "layers" {
    for_each = var.function.layers != null ? var.function.layers : []
    content {
      layer_name    = layers.value.layer_name
      layer_version = layers.value.layer_version
    }
  }

  # Inline triggers
  dynamic "triggers" {
    for_each = var.function.triggers != null ? var.function.triggers : []
    content {
      name         = triggers.value.name
      type         = triggers.value.type
      trigger_desc = triggers.value.trigger_desc
      cos_region   = triggers.value.cos_region
    }
  }

  tags = var.function.tags
}