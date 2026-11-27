# Recursos principales del módulo

# Documento de política generado por Terraform (no consulta AWS)
data "aws_iam_policy_document" "this" {
  provider = aws.project
  for_each = var.iam_policy_config

  dynamic "statement" {
    for_each = each.value.policy_statements
    content {
      sid       = statement.value.sid
      effect    = statement.value.effect
      actions   = statement.value.actions
      resources = statement.value.resources

      dynamic "condition" {
        for_each = statement.value.condition
        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }
}

resource "aws_iam_policy" "this" {
  provider = aws.project
  for_each = var.iam_policy_config

  name        = local.policy_names[each.key]
  path        = each.value.path
  description = each.value.description
  policy      = data.aws_iam_policy_document.this[each.key].json

  tags = merge(
    { Name = local.policy_names[each.key] },
    each.value.additional_tags
  )
}

# Adjunta la política a roles YA existentes (por nombre). El módulo no crea ni modifica roles.
resource "aws_iam_role_policy_attachment" "this" {
  provider = aws.project
  for_each = local.attachments

  role       = each.value.role_name
  policy_arn = aws_iam_policy.this[each.value.policy_key].arn
}
