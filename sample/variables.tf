# Variables del ejemplo
variable "region" {
  type        = string
  description = "Región AWS"
  default     = "us-east-1"
}

variable "client" {
  type        = string
  description = "Nombre del cliente"
}

variable "project" {
  type        = string
  description = "Nombre del proyecto"
}

variable "environment" {
  type        = string
  description = "Entorno de despliegue"
}

variable "common_tags" {
  type        = map(string)
  description = "Tags comunes (default_tags del provider)"
}

variable "deploy_role_arn" {
  type        = string
  description = "Rol IAM para el despliegue (vacío = credenciales actuales)"
  default     = ""
}

variable "iam_policy_config" {
  type = map(object({
    functionality = string
    application   = string
    service       = string
    path          = optional(string, "/")
    description   = string
    policy_statements = list(object({
      sid       = string
      effect    = optional(string, "Allow")
      actions   = list(string)
      resources = list(string)
      condition = optional(list(object({
        test     = string
        variable = string
        values   = list(string)
      })), [])
    }))
    attach_to_role_names = optional(list(string), [])
    additional_tags      = optional(map(string), {})
  }))
  description = "Políticas IAM a crear"
  default     = {}
}
