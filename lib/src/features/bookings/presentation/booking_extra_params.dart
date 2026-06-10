import 'package:flutter/material.dart';

class BookingExtraField {
  const BookingExtraField({
    required this.key,
    required this.label,
    this.keyboardType = TextInputType.text,
  });

  final String key;
  final String label;
  final TextInputType keyboardType;
}

const _extraFieldLabels = <String, String>{
  'variantName': 'Вариант',
  'menu': 'Тип меню',
  'hall': 'Зал',
  'decoration': 'Декор',
  'route': 'Маршрут',
  'cars_count': 'Количество машин',
  'language': 'Язык',
  'style': 'Стиль',
  'duration_hours': 'Длительность (часы)',
  'format': 'Формат',
  'drone': 'Съёмка с дрона',
  'menu_type': 'Тип меню',
  'dishes_count': 'Количество блюд',
};

List<BookingExtraField> bookingExtraFieldsForCategory(String categoryName) {
  final category = categoryName.toLowerCase();
  if (category.contains('ресторан') || category.contains('restaurant')) {
    return const [
      BookingExtraField(key: 'menu', label: 'Тип меню'),
      BookingExtraField(key: 'hall', label: 'Зал'),
      BookingExtraField(key: 'decoration', label: 'Декор'),
    ];
  }
  if (category.contains('транспорт') ||
      category.contains('авто') ||
      category.contains('transport')) {
    return const [
      BookingExtraField(key: 'route', label: 'Маршрут'),
      BookingExtraField(
        key: 'cars_count',
        label: 'Количество машин',
        keyboardType: TextInputType.number,
      ),
    ];
  }
  if (category.contains('ведущ') ||
      category.contains('музык') ||
      category.contains('тамада') ||
      category.contains('host')) {
    return const [
      BookingExtraField(key: 'language', label: 'Язык'),
      BookingExtraField(key: 'style', label: 'Стиль'),
      BookingExtraField(
        key: 'duration_hours',
        label: 'Длительность (часы)',
        keyboardType: TextInputType.number,
      ),
    ];
  }
  if (category.contains('фото') ||
      category.contains('видео') ||
      category.contains('photo')) {
    return const [
      BookingExtraField(key: 'format', label: 'Формат'),
      BookingExtraField(
        key: 'duration_hours',
        label: 'Длительность (часы)',
        keyboardType: TextInputType.number,
      ),
      BookingExtraField(key: 'drone', label: 'Съёмка с дрона'),
    ];
  }
  if (category.contains('кейтер') || category.contains('catering')) {
    return const [
      BookingExtraField(key: 'menu_type', label: 'Тип меню'),
      BookingExtraField(
        key: 'dishes_count',
        label: 'Количество блюд',
        keyboardType: TextInputType.number,
      ),
    ];
  }
  return const [];
}

String bookingExtraParamLabel(String key) =>
    _extraFieldLabels[key] ?? _humanizeKey(key);

String _humanizeKey(String key) {
  return key
      .replaceAll('_', ' ')
      .split(' ')
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}

Map<String, String> collectBookingExtraParams(
  List<BookingExtraField> fields,
  Map<String, TextEditingController> controllers,
) {
  final result = <String, String>{};
  for (final field in fields) {
    final value = controllers[field.key]?.text.trim() ?? '';
    if (value.isNotEmpty) {
      result[field.key] = value;
    }
  }
  return result;
}

class BookingExtraParamsForm extends StatelessWidget {
  const BookingExtraParamsForm({
    super.key,
    required this.fields,
    required this.controllers,
  });

  final List<BookingExtraField> fields;
  final Map<String, TextEditingController> controllers;

  @override
  Widget build(BuildContext context) {
    if (fields.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Дополнительные параметры',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ...fields.map((field) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: controllers[field.key],
              keyboardType: field.keyboardType,
              decoration: InputDecoration(labelText: field.label),
            ),
          );
        }),
      ],
    );
  }
}

class BookingExtraParamsList extends StatelessWidget {
  const BookingExtraParamsList({super.key, required this.extraParams});

  final Map<String, String> extraParams;

  @override
  Widget build(BuildContext context) {
    if (extraParams.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Дополнительные параметры',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ...extraParams.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '${bookingExtraParamLabel(entry.key)}: ${entry.value}',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
          );
        }),
      ],
    );
  }
}
