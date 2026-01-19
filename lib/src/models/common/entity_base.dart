/// Base class para entidades con timestamps comunes.
///
/// Todas las entidades de Supabase tienen estos campos por convención.
abstract class EntityBase {
  /// Fecha de creación en el servidor.
  DateTime get createdAt;

  /// Fecha de última actualización.
  DateTime get updatedAt;
}

/// Mixin para entidades con soft delete (campo activo).
mixin Activatable {
  /// Si la entidad está activa (soft delete = false cuando inactivo).
  bool get activo;
}
