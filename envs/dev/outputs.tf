output "ecr_service_api_url" {
  value = module.ecr_service_api.repository_url
}

output "service_api_deploy_role_arn" {
  value = module.service_api_deploy_role.role_arn
}
