# Variables de entrada del módulo

###########################################
########## Variables de gobernanza ########
###########################################

variable "client" {
  type        = string
  description = "Nombre del cliente (minúsculas, números y guiones; sin guion al inicio ni al final; máximo 10 caracteres)"

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,8}[a-z0-9])?$", var.client))
    error_message = "client debe contener solo minúsculas, números y guiones (sin guion al inicio ni al final), de 1 a 10 caracteres."
  }
}

variable "project" {
  type        = string
  description = "Nombre del proyecto (minúsculas, números y guiones; sin guion al inicio ni al final; máximo 15 caracteres)"

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,13}[a-z0-9])?$", var.project))
    error_message = "project debe contener solo minúsculas, números y guiones (sin guion al inicio ni al final), de 1 a 15 caracteres."
  }
}

variable "environment" {
  type        = string
  description = "Entorno de despliegue (dev, qa, staging, pdn, prod)"

  validation {
    condition     = contains(["dev", "qa", "staging", "pdn", "prod"], var.environment)
    error_message = "environment debe ser uno de: dev, qa, staging, pdn, prod."
  }
}

###########################################
########## Políticas IAM ##################
###########################################

variable "iam_policy_config" {
  type = map(object({
    functionality = string
    application   = string
    service       = string
    path          = optional(string, "/")
    description   = string
    policy_statements = list(object({
      sid       = string
      effect    = optional(string, "Allow")
      actions   = list(string)
      resources = list(string)
      condition = optional(list(object({
        test     = string
        variable = string
        values   = list(string)
      })), [])
    }))
    attach_to_role_names = optional(list(string), [])
    additional_tags      = optional(map(string), {})
  }))
  default     = {}
  description = <<EOF
    Mapa de políticas IAM independientes (no crea roles). La clave identifica la política dentro del módulo.

    - functionality, application, service: componentes del nombre (<client>-<project>-<environment>-policy-<service>-<application>-<functionality>).
    - path: ruta de la política (por defecto "/").
    - description: descripción de la política.
    - policy_statements: lista de sentencias.
        - sid: identificador alfanumérico de la sentencia.
        - effect: Allow o Deny (por defecto Allow).
        - actions: acciones permitidas o denegadas.
        - resources: ARN de los recursos. Con Allow, no se admite combinar acciones "*" con recursos "*".
        - condition: (opcional) condiciones (test, variable, values).
    - attach_to_role_names: (opcional) NOMBRES de roles existentes a los que se adjunta la política.
    - additional_tags: (opcional) tags adicionales.
  EOF

  validation {
    condition = alltrue([
      for k, p in var.iam_policy_config : length(p.policy_statements) > 0
    ])
    error_message = "Cada política debe tener al menos una sentencia en policy_statements."
  }

  validation {
    condition = alltrue(flatten([
      for k, p in var.iam_policy_config : [
        for s in p.policy_statements : contains(["Allow", "Deny"], s.effect)
      ]
    ]))
    error_message = "effect debe ser Allow o Deny."
  }

  validation {
    condition = alltrue(flatten([
      for k, p in var.iam_policy_config : [
        for s in p.policy_statements : can(regex("^[A-Za-z0-9]+$", s.sid))
      ]
    ]))
    error_message = "sid solo admite letras y números."
  }

  validation {
    condition = alltrue(flatten([
      for k, p in var.iam_policy_config : [
        for s in p.policy_statements : length(s.actions) > 0 && length(s.resources) > 0
      ]
    ]))
    error_message = "actions y resources no pueden estar vacíos."
  }

  # Mínimo privilegio (PC-IAC-020): no se permite Allow con acciones "*" sobre recursos "*".
  validation {
    condition = alltrue(flatten([
      for k, p in var.iam_policy_config : [
        for s in p.policy_statements :
        !(s.effect == "Allow" && contains(s.actions, "*") && contains(s.resources, "*"))
      ]
    ]))
    error_message = "No se permite Allow con actions = [\"*\"] sobre resources = [\"*\"] (acceso de administrador)."
  }

  validation {
    condition = alltrue([
      for k, p in var.iam_policy_config : can(regex("^/([A-Za-z0-9_+=,.@-]+/)*$", p.path))
    ])
    error_message = "path debe empezar y terminar con / (por ejemplo \"/\" o \"/service-role/\")."
  }
}
