# Invocación del módulo
module "iam_policy" {
  source = "../"

  providers = {
    aws.project = aws.principal
  }

  client      = var.client
  project     = var.project
  environment = var.environment

  iam_policy_config = local.iam_policy_config_transformed
}
