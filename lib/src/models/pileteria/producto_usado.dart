import '../stock/stock.dart';

/// Producto usado en un reporte (modelo para edición).
///
/// A diferencia de [ReporteItem] que es para lectura (con snapshots),
/// este modelo contiene las referencias completas a [Item] y [Marca]
/// para usar durante la creación/edición de reportes.
///
/// Usado por: GPG-Mobile (crear reportes), VPG-Web (ver/editar)
class ProductoUsado {
  ProductoUsado({
    required this.producto,
    required this.marca,
    required this.cantidad,
  });

  /// El producto/item seleccionado.
  final Item producto;

  /// La marca seleccionada.
  final Marca marca;

  /// Cantidad utilizada.
  final double cantidad;

  /// Descripción completa para mostrar en UI.
  String get descripcionCompleta =>
      '${producto.nombre} (${marca.nombre}): ${cantidad.toStringAsFixed(1)}';

  /// Crea una copia con campos actualizados.
  ProductoUsado copyWith({
    Item? producto,
    Marca? marca,
    double? cantidad,
  }) {
    return ProductoUsado(
      producto: producto ?? this.producto,
      marca: marca ?? this.marca,
      cantidad: cantidad ?? this.cantidad,
    );
  }

  /// Convierte a JSON para envío al servidor.
  Map<String, dynamic> toJson() {
    return {
      'item_id': producto.id,
      'marca_id': marca.id,
      'cantidad': cantidad,
    };
  }

  /// Convierte a ReporteItem para persistencia.
  /// Incluye snapshots de nombre y marca para historial.
  Map<String, dynamic> toReporteItemJson() {
    return {
      'item_id': producto.id,
      'cantidad_usada': cantidad,
      'nombre_snapshot': producto.nombre,
      'marca_snapshot': marca.nombre,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductoUsado &&
        other.producto.id == producto.id &&
        other.marca.id == marca.id;
  }

  @override
  int get hashCode => producto.id.hashCode ^ marca.id.hashCode;

  @override
  String toString() =>
      'ProductoUsado(${producto.nombre}, ${marca.nombre}, $cantidad)';
}
