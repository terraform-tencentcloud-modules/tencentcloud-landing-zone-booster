# terraform-tencentcloud-scf-custom-domain

Terraform module which creates **SCF custom domains** (`tencentcloud_scf_custom_domain`) that route HTTP requests to a single SCF function.

The following resources are included.

* [Resource: SCF Custom Domain](https://registry.terraform.io/providers/tencentcloudstack/tencentcloud/latest/docs/resources/scf_custom_domain)

Multiple domains can be created from one module call via `custom_domains` (keyed by `domain`). All `endpoints_config` entries share the module-level `function_name` and `namespace`. Pan-domain names are not supported, and `cert_config` is required when `protocol` is `HTTPS` or `HTTP&HTTPS`.

## Usage

```hcl
module "scf_custom_domain" {
  source = "../../tc-modules/modules/scf-custom-domain"

  function_name = "my-func"
  namespace     = "default"

  custom_domains = [
    {
      domain   = "example.com"
      protocol = "HTTPS"
      endpoints_config = [
        {
          qualifier  = "$LATEST"
          path_match = "/*"
          path_rewrite = [
            {
              path    = "/test/*"
              type    = "WildcardRules"
              rewrite = "/$"
            }
          ]
        }
      ]
      cert_config = {
        certificate_id = "cert-xxxxxxxx"
      }
      waf_config = {
        waf_open        = "OPEN"
        waf_instance_id = "waf-xxxxxxxx"
      }
    }
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| function_name | SCF function name used by every `endpoints_config` entry. | string | n/a | yes |
| namespace | SCF function namespace used by every `endpoints_config` entry. | string | `null` | no |
| custom_domains | List of custom domain configurations (see below). | `list(object)` | n/a | yes |

### `custom_domains` object structure

| Name | Description | Required |
|------|-------------|:--------:|
| domain | Domain name; pan-domain names are not supported. Used as the `for_each` key. | yes |
| protocol | `HTTP`, `HTTPS` or `HTTP&HTTPS`. | yes |
| endpoints_config | List of routing configurations for the domain. | yes |
| endpoints_config.qualifier | Function alias or version (e.g. `$LATEST`). | yes |
| endpoints_config.path_match | Path specification: `/`, `/*`, `/xxx`, `/xxx/a`, `/xxx/*`. | yes |
| endpoints_config.path_rewrite | Optional list of path rewriting policies, each with `path`, `type` (`WildcardRules` / `ExactRules`) and `rewrite`. | no |
| cert_config | Optional `{ certificate_id = ... }`, required for HTTPS protocols. | no |
| waf_config | Optional `{ waf_open = ..., waf_instance_id = ... }` Web Application Firewall configuration. `waf_open` accepts `OPEN` / `CLOSE`. | no |

## Outputs

| Name | Description |
|:---:|:---|
| custom_domain_ids | Map of domain name => custom domain ID (`tencentcloud_scf_custom_domain.domains`). |

## Notes

* `custom_domains` is converted to a map with `for_each = { for d in var.custom_domains : d.domain => d }`, so each domain can appear only once; removing a domain from the list destroys that custom domain.
* `endpoints_config`, `cert_config`, `waf_config` and `path_rewrite` are emitted with `dynamic` blocks; omitted optional objects produce no block at all.
* `function_name` and `namespace` are module-level inputs applied to all endpoints, not per-endpoint attributes. Although `namespace` defaults to `null`, the provider requires `endpoints_config.namespace`, so set it explicitly (use `"default"` for the default namespace) or the plan fails with `Missing required argument`.
* This module configures an existing function's domain; the function itself is created by [scf-function](../scf-function).

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| tencentcloud | >= 1.81.0 |
