# Outputs del módulo

output "policy_arns" {
  description = "ARN de cada política, por clave de iam_policy_config"
  value       = { for key, p in aws_iam_policy.this : key => p.arn }
}

output "policy_names" {
  description = "Nombre de cada política, por clave de iam_policy_config"
  value       = { for key, p in aws_iam_policy.this : key => p.name }
}

output "policy_ids" {
  description = "ID de cada política, por clave de iam_policy_config"
  value       = { for key, p in aws_iam_policy.this : key => p.policy_id }
}

output "all_policy_arns" {
  description = "Lista de ARN de todas las políticas creadas"
  value       = values(aws_iam_policy.this)[*].arn
}

output "role_attachments" {
  description = "Adjuntos creados (clave: <política>/<rol>)"
  value       = { for key, a in aws_iam_role_policy_attachment.this : key => a.policy_arn }
}
