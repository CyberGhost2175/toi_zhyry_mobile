import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';

Future<void> showPartnerServiceVariantsSheet({
  required BuildContext context,
  required AppScope scope,
  required ServiceItem service,
  required VoidCallback onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return _PartnerServiceVariantsSheet(
        scope: scope,
        service: service,
        onChanged: onChanged,
      );
    },
  );
}

class _PartnerServiceVariantsSheet extends StatefulWidget {
  const _PartnerServiceVariantsSheet({
    required this.scope,
    required this.service,
    required this.onChanged,
  });

  final AppScope scope;
  final ServiceItem service;
  final VoidCallback onChanged;

  @override
  State<_PartnerServiceVariantsSheet> createState() =>
      _PartnerServiceVariantsSheetState();
}

class _PartnerServiceVariantsSheetState
    extends State<_PartnerServiceVariantsSheet> {
  bool _loading = true;
  List<ServiceVariant> _variants = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final variants = await widget.scope.partnerServicesUseCases
          .getServiceVariants(widget.service.id);
      if (!mounted) {
        return;
      }
      setState(() => _variants = variants);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _showCreateVariant() async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final priceController = TextEditingController(text: '0');
    var saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Новый вариант'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Название',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Описание',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Цена'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Отмена'),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (nameController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Укажите название варианта'),
                              ),
                            );
                            return;
                          }
                          setDialogState(() => saving = true);
                          try {
                            await widget.scope.partnerServicesUseCases
                                .createVariant(
                                  serviceId: widget.service.id,
                                  name: nameController.text,
                                  description: descriptionController.text,
                                  price:
                                      double.tryParse(priceController.text) ??
                                      0,
                                );
                            if (!dialogContext.mounted) {
                              return;
                            }
                            Navigator.of(dialogContext).pop();
                            widget.onChanged();
                            await _load();
                          } catch (error) {
                            if (!mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$error')),
                            );
                          } finally {
                            if (mounted) {
                              setDialogState(() => saving = false);
                            }
                          }
                        },
                  child: Text(saving ? 'Сохраняем...' : 'Создать'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
  }

  Future<void> _deleteVariant(ServiceVariant variant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить вариант?'),
        content: Text(
          'Вариант «${variant.name}» будет удалён. Удаление запрещено при активных бронированиях.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      await widget.scope.partnerServicesUseCases.deleteVariant(
        serviceId: widget.service.id,
        variantId: variant.id,
      );
      widget.onChanged();
      await _load();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Вариант удалён')));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'Варианты услуги',
            subtitle: widget.service.name,
            action: ElevatedButton.icon(
              onPressed: _showCreateVariant,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Добавить'),
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_variants.isEmpty)
            const Text(
              'Вариантов пока нет. Добавьте зал, тариф или другую опцию — клиенту нужно будет выбрать вариант при бронировании.',
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: _variants.map((variant) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text(variant.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (variant.description.isNotEmpty)
                            Text(variant.description),
                          Text(
                            '${formatPrice(variant.price)} • ${variant.isActive ? 'Активен' : 'Неактивен'}',
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => _deleteVariant(variant),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
