# Transformaciones del ejemplo (PC-IAC-026): tfvars -> variables -> locals -> main -> module
locals {
  # Sustituye el comodín de cuenta por la cuenta actual (mínimo privilegio).
  iam_policy_config_transformed = {
    for key, p in var.iam_policy_config : key => merge(p, {
      policy_statements = [
        for s in p.policy_statements : merge(s, {
          resources = [for r in s.resources : replace(r, ":*:", ":${data.aws_caller_identity.current.account_id}:")]
        })
      ]
    })
  }
}
