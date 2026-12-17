# SSM Secret Management Example - Database Password Configuration

# Call tencentcloud-ssm module to create database password secret
module "database_password_secret" {
  source = "../../../modules/ssm-secret"
  
  # Required parameters
  secret_name        = "database-password"
  secret_description = "Database password"
  
  # Optional parameters
  secret_enabled             = true
  encrypt_type               = 0 # KMS key encryption
  recovery_window_in_days    = 7
  secret_string              = "MySecureDatabasePassword123!"
  secret_version_id          = "v1"
  
  # Tags
  tags = {
    Environment = "production"
    Application = "web-app"
    Owner       = "devops-team"
  }
}

