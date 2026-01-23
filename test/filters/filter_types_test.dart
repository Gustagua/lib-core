// test/filters/filter_types_test.dart
//
// Tests para los tipos de filtros.

import 'package:flutter_test/flutter_test.dart';
import 'package:gustagua_core/gustagua_core.dart';

void main() {
  group('[FILTER] FilterType', () {
    test('label retorna etiqueta legible para cada tipo', () {
      expect(FilterType.estado.label, 'Estado de la pileta');
      expect(FilterType.ph.label, 'Nivel de pH');
      expect(FilterType.cloro.label, 'Nivel de cloro');
      expect(FilterType.sal.label, 'Nivel de sal');
      expect(FilterType.fecha.label, 'Fecha');
      expect(FilterType.revision.label, 'Estado de revisión');
      expect(FilterType.piletero.label, 'Piletero');
      expect(FilterType.hotel.label, 'Hotel');
      expect(FilterType.productos.label, 'Uso de productos');
    });

    test('shortLabel retorna etiqueta corta para cada tipo', () {
      expect(FilterType.estado.shortLabel, 'Estado');
      expect(FilterType.ph.shortLabel, 'pH');
      expect(FilterType.cloro.shortLabel, 'Cloro');
    });

    test('supportsCustomValue es true para tipos numéricos y fecha', () {
      expect(FilterType.ph.supportsCustomValue, true);
      expect(FilterType.cloro.supportsCustomValue, true);
      expect(FilterType.sal.supportsCustomValue, true);
      expect(FilterType.fecha.supportsCustomValue, true);
      
      expect(FilterType.estado.supportsCustomValue, false);
      expect(FilterType.piletero.supportsCustomValue, false);
      expect(FilterType.hotel.supportsCustomValue, false);
    });
  });

  group('[FILTER] SortOption', () {
    test('label retorna descripción completa', () {
      expect(SortOption.idAsc.label, 'ID reporte (menor a mayor)');
      expect(SortOption.idDesc.label, 'ID reporte (mayor a menor)');
      expect(SortOption.fechaAsc.label, 'Fecha (más antigua)');
      expect(SortOption.fechaDesc.label, 'Fecha (más reciente)');
    });

    test('shortLabel retorna etiqueta corta', () {
      expect(SortOption.idAsc.shortLabel, 'ID reporte');
      expect(SortOption.fechaDesc.shortLabel, 'Fecha');
    });

    test('isAscending es correcto', () {
      expect(SortOption.idAsc.isAscending, true);
      expect(SortOption.fechaAsc.isAscending, true);
      expect(SortOption.idDesc.isAscending, false);
      expect(SortOption.fechaDesc.isAscending, false);
    });

    test('isByDate es correcto', () {
      expect(SortOption.fechaAsc.isByDate, true);
      expect(SortOption.fechaDesc.isByDate, true);
      expect(SortOption.idAsc.isByDate, false);
      expect(SortOption.idDesc.isByDate, false);
    });

    test('orderByField retorna campo de BD correcto', () {
      expect(SortOption.idAsc.orderByField, 'idreporte');
      expect(SortOption.idDesc.orderByField, 'idreporte');
      expect(SortOption.fechaAsc.orderByField, 'fecha_creado');
      expect(SortOption.fechaDesc.orderByField, 'fecha_creado');
    });
  });
}
