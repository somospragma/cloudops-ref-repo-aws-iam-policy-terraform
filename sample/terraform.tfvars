# Valores de variables para el ejemplo (sin secretos)
region      = "us-east-1"
client      = "pragma"
project     = "sopp"
environment = "dev"

common_tags = {
  Client      = "pragma"
  Project     = "sopp"
  Environment = "dev"
  Owner       = "cloudops"
  CostCenter  = "9952"
}

iam_policy_config = {
  # Permisos de despliegue del stack WAF (mínimo privilegio por servicio)
  "waf-deploy" = {
    functionality = "deploy"
    application   = "wafcore"
    service       = "waf"
    description   = "Permisos para desplegar los Web ACL y sus logs"

    policy_statements = [
      {
        sid       = "ManageWebAcls"
        actions   = ["wafv2:CreateWebACL", "wafv2:UpdateWebACL", "wafv2:DeleteWebACL", "wafv2:GetWebACL", "wafv2:ListWebACLs", "wafv2:TagResource", "wafv2:ListTagsForResource"]
        resources = ["arn:aws:wafv2:us-east-1:*:*/webacl/*", "arn:aws:wafv2:us-east-1:*:*/ipset/*"]
      },
      {
        sid       = "ManageWafLogGroups"
        actions   = ["logs:CreateLogGroup", "logs:PutRetentionPolicy", "logs:DeleteLogGroup", "logs:TagResource"]
        resources = ["arn:aws:logs:us-east-1:*:log-group:aws-waf-logs-*"]
      },
    ]

    # Nombres de roles existentes (vacío = solo crea la política)
    attach_to_role_names = []
  }
}
