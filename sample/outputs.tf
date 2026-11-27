# Outputs del ejemplo
output "policy_arns" {
  description = "ARN de las políticas creadas"
  value       = module.iam_policy.policy_arns
}

output "role_attachments" {
  description = "Adjuntos a roles existentes"
  value       = module.iam_policy.role_attachments
}
