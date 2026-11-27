# Ejemplo de Uso del Módulo

Crea una política IAM de despliegue para el stack WAF (Web ACL y log groups `aws-waf-logs-*`) y no la adjunta a ningún rol.

```bash
cd sample
terraform init
terraform plan
```

Flujo (PC-IAC-026): `terraform.tfvars` -> `variables.tf` -> `locals.tf` -> `main.tf` -> módulo. En `locals.tf` se reemplaza el comodín de cuenta (`:*:`) de los ARN por la cuenta actual, obtenida en `data.tf`.
