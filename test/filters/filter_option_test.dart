// test/filters/filter_option_test.dart
//
// Tests para modelos de filtros.

import 'package:flutter_test/flutter_test.dart';
import 'package:gustagua_core/gustagua_core.dart';

void main() {
  group('[FILTER] FilterOption', () {
    test('equality se basa en id', () {
      const option1 = FilterOption(
        id: 'ph_menor_7',
        label: 'pH menor a 7.0',
        type: FilterType.ph,
        value: 'menor_7',
      );
      
      const option2 = FilterOption(
        id: 'ph_menor_7',
        label: 'Etiqueta diferente',
        type: FilterType.ph,
        value: 'otro_valor',
      );
      
      const option3 = FilterOption(
        id: 'ph_mayor_8',
        label: 'pH mayor a 8.0',
        type: FilterType.ph,
        value: 'mayor_8',
      );

      expect(option1, equals(option2)); // Mismo id
      expect(option1, isNot(equals(option3))); // Diferente id
    });

    test('operator extrae operador de metadata', () {
      const optionLt = FilterOption(
        id: 'ph_menor_7',
        label: 'pH < 7',
        type: FilterType.ph,
        value: 'menor_7',
        metadata: {'threshold': 7.0, 'operator': '<'},
      );
      
      const optionGt = FilterOption(
        id: 'cloro_mayor_3',
        label: 'Cloro > 3',
        type: FilterType.cloro,
        value: 'mayor_3',
        metadata: {'threshold': 3.0, 'operator': '>'},
      );
      
      const optionNoMeta = FilterOption(
        id: 'estado_bueno',
        label: 'Bueno',
        type: FilterType.estado,
        value: 3,
      );

      expect(optionLt.operator, FilterOperator.lessThan);
      expect(optionGt.operator, FilterOperator.greaterThan);
      expect(optionNoMeta.operator, isNull);
    });

    test('threshold extrae valor de metadata', () {
      const option = FilterOption(
        id: 'sal_menor_3000',
        label: 'Sal < 3000',
        type: FilterType.sal,
        value: 'menor_3000',
        metadata: {'threshold': 3000.0, 'operator': '<'},
      );

      expect(option.threshold, 3000.0);
    });

    test('range extrae rango de metadata', () {
      const option = FilterOption(
        id: 'ph_range',
        label: 'pH 7.0 - 7.6',
        type: FilterType.ph,
        value: 'range',
        metadata: {'min': 7.0, 'max': 7.6, 'operator': 'between'},
      );

      expect(option.range, (7.0, 7.6));
    });

    test('copyWith crea copia con campos actualizados', () {
      const original = FilterOption(
        id: 'original',
        label: 'Original',
        type: FilterType.estado,
        value: 1,
      );

      final copy = original.copyWith(label: 'Modified', value: 2);

      expect(copy.id, 'original');
      expect(copy.label, 'Modified');
      expect(copy.value, 2);
      expect(copy.type, FilterType.estado);
    });
  });

  group('[FILTER] ActiveFilter', () {
    test('equality se basa en option.id', () {
      const option1 = FilterOption(
        id: 'test',
        label: 'Test',
        type: FilterType.estado,
        value: 1,
      );
      
      final filter1 = ActiveFilter(option: option1);
      final filter2 = ActiveFilter(option: option1);

      expect(filter1, equals(filter2));
    });

    test('appliedAt tiene valor por defecto', () {
      const option = FilterOption(
        id: 'test',
        label: 'Test',
        type: FilterType.estado,
        value: 1,
      );
      
      final before = DateTime.now();
      final filter = ActiveFilter(option: option);
      final after = DateTime.now();

      expect(filter.appliedAt.isAfter(before.subtract(const Duration(seconds: 1))), true);
      expect(filter.appliedAt.isBefore(after.add(const Duration(seconds: 1))), true);
    });
  });

  group('[FILTER] FilterOptions', () {
    test('estado tiene 5 opciones', () {
      expect(FilterOptions.estado.length, 5);
      expect(FilterOptions.estado.first.id, 'estado_excelente');
      expect(FilterOptions.estado.last.id, 'estado_muy_malo');
    });

    test('ph tiene opciones con metadata', () {
      expect(FilterOptions.ph.length, greaterThan(0));
      
      final phMenor = FilterOptions.ph.firstWhere((o) => o.id == 'ph_menor_7');
      expect(phMenor.threshold, 7.0);
      expect(phMenor.operator, FilterOperator.lessThan);
    });

    test('fecha tiene opciones predefinidas', () {
      expect(FilterOptions.fecha.length, greaterThan(0));
      
      final hoy = FilterOptions.fecha.firstWhere((o) => o.id == 'fecha_hoy');
      expect(hoy.value, 'hoy');
    });

    test('allFilters retorna mapa de todos los tipos', () {
      final all = FilterOptions.allFilters;

      expect(all.containsKey(FilterType.estado), true);
      expect(all.containsKey(FilterType.ph), true);
      expect(all.containsKey(FilterType.cloro), true);
      expect(all.containsKey(FilterType.fecha), true);
    });

    test('getOptionsForType retorna opciones correctas', () {
      final estadoOptions = FilterOptions.getOptionsForType(FilterType.estado);
      expect(estadoOptions, FilterOptions.estado);

      final phOptions = FilterOptions.getOptionsForType(FilterType.ph);
      expect(phOptions, FilterOptions.ph);
    });
  });
}
