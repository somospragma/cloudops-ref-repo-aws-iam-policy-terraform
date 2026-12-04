# Changelog

## [Unreleased]

## [1.1.0]
### Changed
- Las validaciones de `client` y `project` aceptan guiones (por ejemplo `project = "challenge-gen"`), alineadas con los módulos hermanos (`cloudops-ref-repo-aws-cloudwatch-alarms-terraform`). No se admite guion al inicio ni al final; los límites de largo (10 y 15) no cambian.

### Compatibility
- Retrocompatible: la validación solo se relaja. Todo valor que era válido en v1.0.0 sigue siéndolo y produce exactamente los mismos nombres (`<client>-<project>-<environment>-policy-...`), claves de `for_each` y atributos.
- Se agregan pruebas con `terraform test` y `mock_provider` en `tests/`.

## [1.0.0]
### Added
- Políticas IAM independientes (sin crear roles), con varias sentencias y condiciones.
- Adjunto opcional a roles existentes por nombre.
- Validación de mínimo privilegio: no se permite Allow con acciones `*` sobre recursos `*`.
