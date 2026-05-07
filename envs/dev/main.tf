data "terraform_remote_state" "foundation" {
  backend = "s3"
  config = {
    bucket = var.foundation_state_bucket
    key    = var.foundation_state_key
    region = var.region
  }
}

module "ecr_service_api" {
  source = "../../modules/ecr"
  name   = "service-api"
}

module "service_api_deploy_role" {
  source              = "../../modules/iam-deploy-role"
  role_name           = "github-actions-service-api"
  oidc_provider_arn   = data.terraform_remote_state.foundation.outputs.oidc_provider_arn
  github_repo         = "{{GITHUB_USER}}-platform/service-api"
  ecr_repository_arns = [module.ecr_service_api.repository_arn]
}
