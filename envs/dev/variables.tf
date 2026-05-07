variable "region" {
  type    = string
  default = "ap-northeast-2"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "owner" {
  type        = string
  description = "Person or team responsible. Shows up in tags."
}

variable "foundation_state_bucket" {
  type    = string
  default = "strak-tfstate-333323340430"
}

variable "foundation_state_key" {
  type    = string
  default = "infra-foundation/dev/terraform.tfstate"
}
