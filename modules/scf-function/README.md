# terraform-tencentcloud-scf-function

Terraform module which creates **one SCF function** (`tencentcloud_scf_function`) from a single `function` object, including code source, VPC/CLS settings, image deployment, intranet and instance concurrency configuration, CFS mounts, layer bindings and inline triggers.

The following resources are included.

* [Resource: SCF Function](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_function)

The resource ID is `<namespace>+<name>`; the API function ID is exposed as `function_id`.

## Usage

Zip package (or COS object) based function:

```hcl
module "scf_function" {
  source = "../../tc-modules/modules/scf-function"

  function = {
    name     = "my-func"
    handler  = "index.main_handler"
    runtime  = "Python3.6"
    zip_file = "./code.zip"

    mem_size    = 256
    timeout     = 30
    environment = { ENV = "prod" }

    vpc_id        = "vpc-xxxxxxxx"
    subnet_id     = "subnet-xxxxxxxx"
    cls_logset_id = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
    cls_topic_id  = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

    tags = { env = "prod" }
  }
}
```

Image based function with static instance concurrency and session configuration:

```hcl
module "scf_image_function" {
  source = "../../tc-modules/modules/scf-function"

  function = {
    name    = "my-image-func"
    runtime = "CustomImage" # mandatory with image_config

    image_config = {
      image_type  = "enterprise"
      image_uri   = "ccr.ccs.tencentyun.com/my-ns/my-repo:v1"
      registry_id = "tcr-xxxxxxxx" # mandatory for enterprise
      image_port  = 8080
    }

    intranet_config = {
      ip_fixed = "ENABLE"
    }

    instance_concurrency_config = {
      dynamic_enabled            = "FALSE"
      max_concurrency            = 10
      instance_isolation_enabled = "TRUE"
      type                       = "Session-Based"
      mix_node_config = [
        { node_spec = "GPU-1", num = 2 }
      ]
      session_config = {
        session_source                           = "HEADER"
        session_name                             = "session1"
        maximum_concurrency_session_per_instance = 5
        maximum_ttl_in_seconds                   = 3600
        maximum_idle_time_in_seconds             = 600
        session_path                             = "/chat"
        idle_timeout_strategy                    = "PAUSE"
      }
    }

    layers = [
      { layer_name = "my-layer", layer_version = 1 }
    ]

    triggers = [
      { name = "every-morning", type = "timer", trigger_desc = "0 0 8 * * * *" }
    ]
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| function | SCF function configuration (see below). | `object` | n/a | yes |

### `function` object structure

| Name | Description | Required |
|------|-------------|:--------:|
| name | Function name, 2-60 characters, ForceNew; must start with a letter and not end with `-` / `_`. | yes |
| namespace | Namespace, ForceNew. | no (`"default"`) |
| handler | `<filename>.<method_name>`, 2-60 characters; required unless `image_config` is set. | conditional |
| runtime | `Python2.7`, `Python3.6`, `Nodejs6.10`, `Nodejs8.9`, `Nodejs10.15`, `Nodejs12.16`, `Php5.2`, `Php7.4`, `Go1`, `Java8`, `CustomRuntime`, `CustomImage`, etc. Must be `CustomImage` for image functions. | conditional |
| description | Description, up to 1000 characters. | no |
| mem_size | Memory in MB, 128M ladder. | no (`128`) |
| timeout | Timeout in seconds, 1-900. | no (`3`) |
| environment | Environment variables. | no |
| role | CAM role. | no |
| func_type | `Event` or `HTTP`. | no (`"Event"`) |
| enable_public_net | Enable public network access. | no (`false`) |
| enable_eip_config | Set EIP config to `ENABLE`; requires `enable_public_net = true`. | no (`false`) |
| dns_cache | DNS caching, `Event` functions only. | no (`false`) |
| async_run_enable | `TRUE` / `FALSE`, ForceNew. | no |
| l5_enable | Enable L5. | no (`false`) |
| cls_logset_id / cls_topic_id | CLS logset / topic; must be set together. | no |
| cos_bucket_name / cos_object_name / cos_bucket_region | COS code source; all three must be set together, object name must end with `.zip` or `.jar`. | conditional |
| zip_file | Local zip file path, conflict with `cos_*` and `image_config`. | conditional |
| vpc_id / subnet_id | VPC and subnet; must be set together. | no |
| image_config | Image deployment; conflict with `cos_*` and `zip_file`. | conditional |
| intranet_config | Intranet access configuration. | no |
| instance_concurrency_config | Instance concurrency configuration. | no |
| cfs_config | List of CFS mounts. | no |
| layers | List of layer bindings. | no |
| triggers | List of inline triggers. | no |
| tags | Tags of the function. | no (`{}`) |

**Exactly one code source is required**: the three `cos_*` fields together, `zip_file`, or `image_config`. The provider returns `no function code set` on create otherwise.

### `image_config` object structure

| Name | Description | Required |
|------|-------------|:--------:|
| image_type | `personal` or `enterprise`. | yes |
| image_uri | Image URI; supports `registry/repo:tag`, `registry/repo@sha256:digest` and `registry/repo:tag@sha256:digest`. | yes |
| registry_id | TCR registry ID; required when `image_type` is `enterprise`. | conditional |
| command / args / entry_point | Container command, arguments and entrypoint. | no |
| image_port | Image function port, `-1` disables port mirroring, otherwise 0-65535. | no (`9000`) |
| container_image_accelerate | Image acceleration. | no (`false`) |

### `intranet_config` object structure

| Name | Description | Required |
|------|-------------|:--------:|
| ip_fixed | `ENABLE` or `DISABLE`. | yes |

### `instance_concurrency_config` object structure

| Name | Description | Required |
|------|-------------|:--------:|
| dynamic_enabled | `TRUE` / `FALSE`; `FALSE` means static concurrency. | no |
| max_concurrency | Maximum single-instance concurrency, 1-100. | no |
| instance_isolation_enabled | Security isolation switch, `TRUE` / `FALSE`. | no |
| type | `Session-Based` or `Request-Based`. | no |
| mix_node_config | List of `{ node_spec, num }` (GPU model name, number of concurrent instances). | no |
| session_config | `session_source` (`HEADER` / `COOKIE` / `QUERY_STRING`), `session_name` (5-40 characters, starts with a letter), `maximum_concurrency_session_per_instance`, `maximum_ttl_in_seconds`, `maximum_idle_time_in_seconds`, `session_path`, `idle_timeout_strategy` (`FATAL` / `PAUSE`). | no |

`idle_timeout_strategy` is only available when security isolation is enabled.

### `cfs_config`, `layers` and `triggers` list items

| List | Item attributes |
|------|-----------------|
| cfs_config | `cfs_id`, `mount_ins_id`, `local_mount_dir`, `remote_mount_dir`, `user_id`, `user_group_id` (all required) |
| layers | `layer_name` (string), `layer_version` (number) |
| triggers | `name` (1-100 characters), `type`, `trigger_desc`, `cos_region` (required for `cos`) |

`triggers.type` supports `timer`, `ckafka`, `custom_kafka`, `apigw`, `cmq`, `cos`, `mqtt`, `cls`, `clb`, `mps`, `vod`, `cm`, `eb`, `http`.

## Outputs

| Name | Description |
|:---:|:---|
| function_id | API function ID (`function_id` attribute). |
| id | Terraform resource ID, `<namespace>+<name>`, used for import. |
| function_name | Function name. |
| function_namespace | Namespace. |
| function_status | Function status. |
| function_status_desc | Status description. |
| function_modify_time | Last modified time. |
| function_trigger_info | Trigger details returned by the API (`trigger_info`). |
| function_code_size | Code size in M. |
| function_code_result | Code check result. |
| function_code_error | Code error message. |
| function_err_no | Code error code. |
| function_install_dependency | Whether dependencies are installed automatically. |
| function_eip_fixed | Whether EIP is a fixed IP. |
| function_eips | EIP list. |
| function_host | Function domain name. |
| function_vip | Function VIP. |
| function_intranet_config | Intranet access configuration (includes the computed `ip_address`). |
| function_instance_concurrency_config | Instance concurrency configuration as read back from the API. |

## Notes

* All nested blocks (`image_config`, `intranet_config`, `instance_concurrency_config`, `mix_node_config`, `session_config`, `cfs_config`, `layers`, `triggers`) are generated with `dynamic` blocks; omitting the corresponding object or list produces no blocks. `instance_concurrency_config` and `session_config` are `MaxItems: 1` in the provider, hence the single-object module API.
* `variables.tf` contains validations that mirror the provider schema and create-time checks: code-source exclusivity and COS triple/`cos_object_name` suffix, image type/registry/port/runtime, `mem_size` ladder, `timeout`, `description` length, `func_type`, `async_run_enable`, `enable_eip_config` vs `enable_public_net`, the `vpc_id`/`subnet_id` and `cls_logset_id`/`cls_topic_id` pairs, trigger types/names/`cos_region`, and instance concurrency values.
* The provider defines `ConflictsWith` between `cos_*`, `zip_file` and `image_config`; `main.tf` additionally suppresses `cos_*` and `zip_file` when `image_config` is set, and sets `handler = null` for image functions.
* `image_config.image_uri` has a provider `DiffSuppressFunc` (`normalizeImageUri`) that equates the API-returned `registry/repo:tag@sha256:digest` form with the user-supplied tag/digest form. The module therefore does **not** use `lifecycle.ignore_changes`: an `ignore_changes` on `image_config[0].image_uri` would silently prevent deploying a new image tag.
* `namespace`, `name` and `async_run_enable` are `ForceNew` in the provider; changing them recreates the function. `intranet_config` is `Optional + Computed`, so it shows as `(known after apply)` when omitted. `triggers` is a `TypeSet` in the provider and modifying the list deletes all existing triggers before creating the new ones.
* Standalone trigger management is available in [scf-trigger](../scf-trigger); layers in [scf-layer](../scf-layer), function versions in [scf-function-version](../scf-function-version), reserved/provisioned concurrency in [scf-reserved-concurrency-config](../scf-reserved-concurrency-config) and [scf-provisioned-concurrency-config](../scf-provisioned-concurrency-config).
* Verified with provider `v1.83.47`: `terraform fmt -check`, `terraform validate` and `terraform plan` for zip, COS and enterprise-image (with concurrency/session/trigger) configurations all succeed with `Plan: 1 to add`; negative variable validations fail with the intended error messages.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
