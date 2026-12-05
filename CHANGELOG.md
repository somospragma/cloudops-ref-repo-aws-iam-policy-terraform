# Changelog

## [Unreleased]

## [1.1.0]
### Changed
- Las validaciones de `client` y `project` aceptan guiones (por ejemplo `project = "my-project"`), con el mismo juego de caracteres que los módulos hermanos (por ejemplo `cloudops-ref-repo-aws-cloudwatch-alarms-terraform`). La regex acepta guiones internos (incluido el doble, `a--b`) y no admite guion al inicio ni al final; los límites de largo (10 y 15) no cambian.

### Added
- Se agregan pruebas con `terraform test` y `mock_provider` en `tests/`.

### Compatibility
- Retrocompatible: la validación solo se relaja. Todo valor que era válido en v1.0.0 sigue siéndolo y produce exactamente los mismos nombres (`<client>-<project>-<environment>-policy-...`), claves de `for_each` y atributos.

## [1.0.0]
### Added
- Políticas IAM independientes (sin crear roles), con varias sentencias y condiciones.
- Adjunto opcional a roles existentes por nombre.
- Validación de mínimo privilegio: no se permite Allow con acciones `*` sobre recursos `*`.
