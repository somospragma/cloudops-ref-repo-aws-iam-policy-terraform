# Funcionalidad nueva (v1.1.0): client y project aceptan guiones.

mock_provider "aws" {
  alias = "project"

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  client      = "pragma"
  project     = "challenge-gen"
  environment = "dev"

  iam_policy_config = {
    "waf-deploy" = {
      functionality = "deploy"
      application   = "wafcore"
      service       = "waf"
      description   = "Permisos de despliegue"
      policy_statements = [
        {
          sid       = "ManageWebAcls"
          actions   = ["wafv2:GetWebACL"]
          resources = ["*"]
        }
      ]
    }
  }
}

run "hyphen_in_project" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  assert {
    condition     = aws_iam_policy.this["waf-deploy"].name == "pragma-challenge-gen-dev-policy-waf-wafcore-deploy"
    error_message = "El guion en project debe conservarse en el nombre"
  }
}

run "hyphen_in_client_and_project_max_length" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    client  = "my-clien-1"
    project = "my-project-name"
  }

  assert {
    condition     = aws_iam_policy.this["waf-deploy"].name == "my-clien-1-my-project-name-dev-policy-waf-wafcore-deploy"
    error_message = "Nombre con guiones distinto al esperado"
  }
}

run "single_char_values_valid" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    client  = "a"
    project = "b"
  }

  assert {
    condition     = aws_iam_policy.this["waf-deploy"].name == "a-b-dev-policy-waf-wafcore-deploy"
    error_message = "Valores de un carácter deben seguir siendo válidos"
  }
}

run "leading_hyphen_rejected_client" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    client = "-pragma"
  }

  expect_failures = [var.client]
}

run "trailing_hyphen_rejected_project" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    project = "challenge-"
  }

  expect_failures = [var.project]
}

run "hyphen_only_rejected_client" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    client = "-"
  }

  expect_failures = [var.client]
}

run "too_long_with_hyphens_rejected_client" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    client = "my-client-12"
  }

  expect_failures = [var.client]
}

run "uppercase_rejected_project" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    project = "Challenge-gen"
  }

  expect_failures = [var.project]
}
