# Valores locales y transformaciones
locals {
  governance_prefix = "${var.client}-${var.project}-${var.environment}"

  # Nombre final de cada política
  policy_names = {
    for key, p in var.iam_policy_config : key => join("-", [
      local.governance_prefix, "policy", p.service, p.application, p.functionality
    ])
  }

  # Adjuntos aplanados: una entrada por (política, rol). Las claves son estáticas (nombres de rol del tfvars).
  attachments = merge([
    for key, p in var.iam_policy_config : {
      for role in p.attach_to_role_names : "${key}/${role}" => {
        policy_key = key
        role_name  = role
      }
    }
  ]...)
}
