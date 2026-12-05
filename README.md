# AWS IAM Policy Terraform Module

Crea políticas IAM independientes (sin crear roles) y, de forma opcional, las adjunta a roles ya existentes por nombre.

Para crear roles junto con sus políticas, use `cloudops-ref-repo-aws-iam-terraform`. Este módulo cubre el caso complementario: una política suelta, por ejemplo la que necesita un rol de despliegue que ya existe.

## Recursos

- `aws_iam_policy`
- `aws_iam_role_policy_attachment` (opcional)

## Uso

```hcl
module "iam_policy" {
  source = "git::https://github.com/somospragma/cloudops-ref-repo-aws-iam-policy-terraform.git?ref=v1.0.0"

  providers = {
    aws.project = aws.principal
  }

  client      = "pragma"
  project     = "sopp"
  environment = "dev"

  iam_policy_config = {
    "waf-deploy" = {
      functionality = "deploy"
      application   = "wafcore"
      service       = "waf"
      description   = "Permisos para desplegar los Web ACL"
      policy_statements = [
        {
          sid       = "ManageWebAcls"
          actions   = ["wafv2:GetWebACL", "wafv2:UpdateWebACL"]
          resources = ["arn:aws:wafv2:us-east-1:123456789012:*/webacl/*"]
        }
      ]
      attach_to_role_names = ["pragma-sopp-dev-role-deploy"]
    }
  }
}
```

Nombre de la política: `<client>-<project>-<environment>-policy-<service>-<application>-<functionality>`.

## Inputs

| Nombre | Descripción | Tipo | Por defecto |
|---|---|---|---|
| `client` | Cliente (minúsculas, números y guiones, sin guion al inicio ni al final, máx. 10) | `string` | requerido |
| `project` | Proyecto (minúsculas, números y guiones, sin guion al inicio ni al final, máx. 15) | `string` | requerido |
| `environment` | `dev`, `qa`, `staging`, `pdn`, `prod` | `string` | requerido |
| `iam_policy_config` | Mapa de políticas (ver campos abajo) | `map(object)` | `{}` |

Campos de `iam_policy_config`: `functionality`, `application`, `service`, `path` (`/`), `description`, `policy_statements` (`sid`, `effect` = Allow, `actions`, `resources`, `condition`), `attach_to_role_names` (`[]`), `additional_tags`.

## Outputs

| Nombre | Descripción |
|---|---|
| `policy_arns` | ARN por clave |
| `policy_names` | Nombre por clave |
| `policy_ids` | ID por clave |
| `all_policy_arns` | Lista de ARN |
| `role_attachments` | Adjuntos creados (`<política>/<rol>`) |

## Requisitos

| Nombre | Versión |
|---|---|
| terraform | >= 1.9.0 |
| aws (alias `aws.project`) | >= 6.20.0 |

## Cumplimiento (PC-IAC)

| Regla | Cómo se aplica |
|---|---|
| 001 | Estructura de archivos del módulo y de `sample/` |
| 002 | Variables tipadas con `description` y `validation`; `map(object)` |
| 003 | Nombre construido en `locals.tf` con el prefijo de gobernanza |
| 004 | `tags = merge({ Name = ... }, additional_tags)` |
| 005 / 006 | Alias consumidor `aws.project` y versiones en `versions.tf`; sin backend |
| 007 / 014 | Outputs granulares con splat; `dynamic` para sentencias y condiciones |
| 010 | `for_each` sobre mapas |
| 020 | Validación de mínimo privilegio: no se permite Allow con `*` sobre `*` |
| 023 | El módulo solo crea políticas y sus adjuntos; no crea roles |
| 026 | `sample/` con el flujo tfvars -> variables -> locals -> main |

## Decisiones de diseño

- **Módulo aparte del de roles.** `cloudops-ref-repo-aws-iam-terraform` crea el rol y sus políticas juntos. Mezclar ambos casos rompería la responsabilidad única y su compatibilidad.
- **Adjuntos por nombre de rol.** Las claves de `for_each` son estáticas (política y nombre de rol), conocidas en el plan. El rol debe existir antes de aplicar.
- **Sin administrador por accidente.** Una sentencia Allow con `"*"` en acciones y recursos se rechaza en la validación.
- **Tamaño.** Una política administrada admite hasta 6144 caracteres. Si se supera, dividir en varias políticas.
- **Nombres con guion.** `client` y `project` aceptan minúsculas, números y guiones; el guion no puede ir al inicio ni al final, y se admite el guion doble interno. El largo máximo no cambia (10 y 15). Todo valor válido en v1.0.0 sigue siéndolo y produce los mismos nombres. Como los componentes se unen con guion, `client = "a-b"` con `project = "c"` y `client = "a"` con `project = "b-c"` producen el mismo prefijo (`a-b-c`).
