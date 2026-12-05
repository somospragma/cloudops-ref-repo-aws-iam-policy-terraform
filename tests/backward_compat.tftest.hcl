# Retrocompatibilidad: con valores de client/project sin guion (los únicos válidos en v1.0.0),
# los nombres físicos, las claves de for_each y los atributos son los de v1.0.0.
# Los valores esperados están escritos como literales a partir del código de v1.0.0.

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
  project     = "sopp"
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
      attach_to_role_names = ["role-a", "role-b"]
      additional_tags      = { team = "x" }
    }
  }
}

run "same_names_and_keys" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  assert {
    condition     = toset(keys(aws_iam_policy.this)) == toset(["waf-deploy"])
    error_message = "Claves de aws_iam_policy distintas a v1.0.0"
  }

  assert {
    condition     = aws_iam_policy.this["waf-deploy"].name == "pragma-sopp-dev-policy-waf-wafcore-deploy"
    error_message = "Nombre físico de la política distinto a v1.0.0"
  }

  assert {
    condition     = aws_iam_policy.this["waf-deploy"].path == "/" && aws_iam_policy.this["waf-deploy"].description == "Permisos de despliegue"
    error_message = "path/description distintos a v1.0.0"
  }

  assert {
    condition     = aws_iam_policy.this["waf-deploy"].tags == tomap({ Name = "pragma-sopp-dev-policy-waf-wafcore-deploy", team = "x" })
    error_message = "Tags distintos a v1.0.0"
  }

  assert {
    condition     = toset(keys(aws_iam_role_policy_attachment.this)) == toset(["waf-deploy/role-a", "waf-deploy/role-b"])
    error_message = "Claves de attachment distintas a v1.0.0"
  }
}

run "boundary_lengths_still_valid" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    client  = "abcdefghij"
    project = "abcdefghijklmno"
  }

  assert {
    condition     = aws_iam_policy.this["waf-deploy"].name == "abcdefghij-abcdefghijklmno-dev-policy-waf-wafcore-deploy"
    error_message = "Nombre con client de 10 y project de 15 caracteres distinto a v1.0.0"
  }
}

run "uppercase_still_rejected_client" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    client = "Pragma"
  }

  expect_failures = [var.client]
}

run "too_long_still_rejected_project" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    project = "abcdefghijklmnop"
  }

  expect_failures = [var.project]
}

run "empty_still_rejected_client" {
  command = plan

  providers = {
    aws.project = aws.project
  }

  variables {
    client = ""
  }

  expect_failures = [var.client]
}
