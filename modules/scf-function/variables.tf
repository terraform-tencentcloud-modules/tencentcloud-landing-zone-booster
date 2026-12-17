################################################################################
### SCF Function
################################################################################
variable "function" {
  description = "SCF function configuration"
  type = object({
    name      = string
    namespace = optional(string, "default") # ForceNew
    handler   = optional(string)            # <filename>.<method>, not needed for image
    runtime   = optional(string)            # Python2.7, Python3.6, Nodejs10.15, Go1, Java8, CustomRuntime, CustomImage, etc.

    # Basic settings
    description       = optional(string)
    mem_size          = optional(number, 128)     # MB, ladder 128M
    timeout           = optional(number, 3)       # seconds, 1-900
    environment       = optional(map(string))     # env vars
    role              = optional(string)          # CAM role
    func_type         = optional(string, "Event") # Event (default) or HTTP
    enable_public_net = optional(bool, false)
    enable_eip_config = optional(bool, false)
    dns_cache         = optional(bool, false) # EVENT functions only
    async_run_enable  = optional(string)      # TRUE or FALSE, ForceNew
    l5_enable         = optional(bool, false)

    # CLS logging (must be set together)
    cls_logset_id = optional(string)
    cls_topic_id  = optional(string)

    # Code source - COS (conflict with zip_file and image_config)
    cos_bucket_name   = optional(string)
    cos_object_name   = optional(string) # .zip or .jar
    cos_bucket_region = optional(string)

    # Code source - Zip file (conflict with cos_* and image_config)
    zip_file = optional(string)

    # VPC (must be set together)
    vpc_id    = optional(string)
    subnet_id = optional(string)

    # Image config (conflict with cos_* and zip_file)
    image_config = optional(object({
      image_type                 = string # personal or enterprise
      image_uri                  = string
      registry_id                = optional(string) # required for enterprise
      command                    = optional(string)
      args                       = optional(string)
      entry_point                = optional(string)
      image_port                 = optional(number, 9000) # -1 disables port mirroring
      container_image_accelerate = optional(bool, false)
    }))

    # Intranet config
    intranet_config = optional(object({
      ip_fixed = string # ENABLE or DISABLE
    }))

    # Instance concurrency config
    instance_concurrency_config = optional(object({
      dynamic_enabled            = optional(string) # TRUE or FALSE
      max_concurrency            = optional(number) # 1-100
      instance_isolation_enabled = optional(string) # TRUE or FALSE
      type                       = optional(string) # Session-Based or Request-Based
      mix_node_config = optional(list(object({
        node_spec = optional(string) # GPU model name
        num       = optional(number) # number of concurrent instances
      })))
      session_config = optional(object({
        session_source                           = optional(string) # HEADER, COOKIE, QUERY_STRING
        session_name                             = optional(string) # 5-40 chars, starts with a letter
        maximum_concurrency_session_per_instance = optional(number)
        maximum_ttl_in_seconds                   = optional(number)
        maximum_idle_time_in_seconds             = optional(number)
        session_path                             = optional(string)
        idle_timeout_strategy                    = optional(string) # FATAL or PAUSE
      }))
    }))

    # CFS mount
    cfs_config = optional(list(object({
      cfs_id           = string
      mount_ins_id     = string
      local_mount_dir  = string
      remote_mount_dir = string
      user_id          = string
      user_group_id    = string
    })))

    # Layer bindings
    layers = optional(list(object({
      layer_name    = string
      layer_version = number
    })))

    # Inline triggers
    triggers = optional(list(object({
      name         = string
      type         = string # timer, ckafka, custom_kafka, apigw, cmq, cos, mqtt, cls, clb, mps, vod, cm, eb, http
      trigger_desc = string
      cos_region   = optional(string) # required for cos
    })))

    tags = optional(map(string), {})
  })

  # Basic settings
  validation {
    condition     = length(var.function.name) >= 2 && length(var.function.name) <= 60
    error_message = "name must be 2-60 characters, start with a letter and not end with '-' or '_'."
  }

  validation {
    condition = (
      var.function.image_config != null ||
      (var.function.handler != null && length(var.function.handler) >= 2 && length(var.function.handler) <= 60)
    )
    error_message = "handler (2-60 characters) is required unless image_config is set."
  }

  validation {
    condition     = var.function.mem_size % 128 == 0
    error_message = "mem_size must be a multiple of 128 (128M ladder)."
  }

  validation {
    condition     = var.function.timeout >= 1 && var.function.timeout <= 900
    error_message = "timeout must be between 1 and 900 seconds."
  }

  validation {
    condition     = var.function.description == null || length(var.function.description) <= 1000
    error_message = "description must not exceed 1000 characters."
  }

  validation {
    condition     = contains(["Event", "HTTP"], var.function.func_type)
    error_message = "func_type must be Event or HTTP."
  }

  validation {
    condition     = var.function.async_run_enable == null || contains(["TRUE", "FALSE"], var.function.async_run_enable)
    error_message = "async_run_enable must be TRUE or FALSE."
  }

  validation {
    condition     = !var.function.enable_eip_config || var.function.enable_public_net
    error_message = "enable_eip_config requires enable_public_net to be true."
  }

  validation {
    condition = (
      (var.function.vpc_id == null && var.function.subnet_id == null) ||
      (var.function.vpc_id != null && var.function.subnet_id != null)
    )
    error_message = "vpc_id and subnet_id must be set together."
  }

  validation {
    condition = (
      (var.function.cls_logset_id == null && var.function.cls_topic_id == null) ||
      (var.function.cls_logset_id != null && var.function.cls_topic_id != null)
    )
    error_message = "cls_logset_id and cls_topic_id must be set together."
  }

  # Code source
  validation {
    condition = (
      (var.function.cos_bucket_name == null && var.function.cos_object_name == null && var.function.cos_bucket_region == null) ||
      (var.function.cos_bucket_name != null && var.function.cos_object_name != null && var.function.cos_bucket_region != null)
    )
    error_message = "cos_bucket_name, cos_object_name and cos_bucket_region must be set together."
  }

  validation {
    condition     = var.function.cos_object_name == null || can(regex("\\.(zip|jar)$", var.function.cos_object_name))
    error_message = "cos_object_name must end with .zip or .jar."
  }

  validation {
    condition = (
      (var.function.cos_bucket_name != null ? 1 : 0) +
      (var.function.zip_file != null ? 1 : 0) +
      (var.function.image_config != null ? 1 : 0)
    ) == 1
    error_message = "Exactly one code source must be set: cos_* (all three), zip_file, or image_config."
  }

  validation {
    condition     = var.function.image_config == null || contains(["personal", "enterprise"], var.function.image_config.image_type)
    error_message = "image_config.image_type must be personal or enterprise."
  }

  validation {
    condition = (
      var.function.image_config == null ||
      var.function.image_config.image_type != "enterprise" ||
      (var.function.image_config.registry_id != null && var.function.image_config.registry_id != "")
    )
    error_message = "image_config.registry_id is required when image_config.image_type is enterprise."
  }

  validation {
    condition = (
      var.function.image_config == null ||
      (var.function.image_config.image_port >= -1 && var.function.image_config.image_port <= 65535)
    )
    error_message = "image_config.image_port must be -1 or in the range 0-65535."
  }

  validation {
    condition     = var.function.image_config == null || var.function.runtime == "CustomImage"
    error_message = "runtime must be CustomImage when image_config is used."
  }

  # Intranet and instance concurrency
  validation {
    condition     = var.function.intranet_config == null || contains(["ENABLE", "DISABLE"], var.function.intranet_config.ip_fixed)
    error_message = "intranet_config.ip_fixed must be ENABLE or DISABLE."
  }

  validation {
    condition = (
      var.function.instance_concurrency_config == null ? true : (
        (var.function.instance_concurrency_config.dynamic_enabled == null || contains(["TRUE", "FALSE"], var.function.instance_concurrency_config.dynamic_enabled)) &&
        (var.function.instance_concurrency_config.instance_isolation_enabled == null || contains(["TRUE", "FALSE"], var.function.instance_concurrency_config.instance_isolation_enabled)) &&
        (var.function.instance_concurrency_config.type == null || contains(["Session-Based", "Request-Based"], var.function.instance_concurrency_config.type)) &&
        (var.function.instance_concurrency_config.max_concurrency == null || (var.function.instance_concurrency_config.max_concurrency >= 1 && var.function.instance_concurrency_config.max_concurrency <= 100))
      )
    )
    error_message = "instance_concurrency_config: dynamic_enabled/instance_isolation_enabled must be TRUE or FALSE, type must be Session-Based or Request-Based, max_concurrency must be 1-100."
  }

  validation {
    condition = (
      var.function.instance_concurrency_config == null ? true : (
        var.function.instance_concurrency_config.session_config == null ? true : (
          (var.function.instance_concurrency_config.session_config.session_source == null || contains(["HEADER", "COOKIE", "QUERY_STRING"], var.function.instance_concurrency_config.session_config.session_source)) &&
          (var.function.instance_concurrency_config.session_config.idle_timeout_strategy == null || contains(["FATAL", "PAUSE"], var.function.instance_concurrency_config.session_config.idle_timeout_strategy)) &&
          (var.function.instance_concurrency_config.session_config.session_name == null || can(regex("^[[:alpha:]][[:alnum:]_-]{4,39}$", var.function.instance_concurrency_config.session_config.session_name)))
        )
      )
    )
    error_message = "instance_concurrency_config.session_config: session_source must be HEADER/COOKIE/QUERY_STRING, idle_timeout_strategy must be FATAL/PAUSE, session_name must be 5-40 characters and start with a letter."
  }

  # Inline triggers
  validation {
    condition = var.function.triggers == null ? true : alltrue([
      for t in var.function.triggers :
      contains(["timer", "ckafka", "custom_kafka", "apigw", "cmq", "cos", "mqtt", "cls", "clb", "mps", "vod", "cm", "eb", "http"], t.type)
    ])
    error_message = "triggers.type must be one of timer, ckafka, custom_kafka, apigw, cmq, cos, mqtt, cls, clb, mps, vod, cm, eb, http."
  }

  validation {
    condition = var.function.triggers == null ? true : alltrue([
      for t in var.function.triggers : length(t.name) >= 1 && length(t.name) <= 100
    ])
    error_message = "triggers.name must be 1-100 characters."
  }

  validation {
    condition = var.function.triggers == null ? true : alltrue([
      for t in var.function.triggers : t.type != "cos" || (t.cos_region != null && t.cos_region != "")
    ])
    error_message = "triggers.cos_region is required when triggers.type is cos."
  }
}
