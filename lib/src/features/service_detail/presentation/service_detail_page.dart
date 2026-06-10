import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';
import '../../bookings/presentation/booking_extra_params.dart';
import '../../chats/presentation/chats_page.dart';
import 'service_variant_picker.dart';

class ServiceDetailPage extends StatefulWidget {
  const ServiceDetailPage({
    super.key,
    required this.scope,
    required this.serviceId,
  });

  final AppScope scope;
  final String serviceId;

  @override
  State<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends State<ServiceDetailPage> {
  bool _loading = true;
  ServiceItem? _service;
  ReviewSummary? _summary;
  List<ReviewItem> _reviews = const [];
  List<ServiceVariant> _variants = const [];
  int _galleryIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final service = await widget.scope.catalogUseCases.getServiceDetail(
        widget.serviceId,
      );
      final summary = await widget.scope.reviewsUseCases.getServiceSummary(
        widget.serviceId,
      );
      final reviews = await widget.scope.reviewsUseCases.getServiceReviews(
        widget.serviceId,
        size: 8,
      );
      final variants = await widget.scope.catalogUseCases.getServiceVariants(
        widget.serviceId,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _service = service;
        _summary = summary;
        _reviews = reviews;
        _variants = variants.where((variant) => variant.isActive).toList();
      });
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

  Future<void> _toggleFavorite() async {
    final service = _service;
    if (service == null) {
      return;
    }
    try {
      if (service.isFavorite) {
        await widget.scope.favoritesUseCases.remove(service.id);
      } else {
        await widget.scope.favoritesUseCases.add(service.id);
      }
      if (!mounted) {
        return;
      }
      setState(
        () => _service = service.copyWith(isFavorite: !service.isFavorite),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            service.isFavorite
                ? 'Удалено из избранного'
                : 'Добавлено в избранное',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _showOrderSheet({required bool addToCart}) async {
    final service = _service;
    if (service == null) {
      return;
    }

    List<ServiceVariant> sheetVariants = _variants;
    if (sheetVariants.isEmpty && !addToCart) {
      try {
        final loaded = await widget.scope.catalogUseCases.getServiceVariants(
          service.id,
        );
        sheetVariants = loaded.where((variant) => variant.isActive).toList();
      } catch (_) {
        sheetVariants = const [];
      }
    }

    if (!mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OrderSheet(
        scope: widget.scope,
        service: service,
        variants: sheetVariants,
        addToCart: addToCart,
      ),
    );

    if (created == true && mounted) {
      Navigator.of(context).pop(true);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            addToCart ? 'Услуга добавлена в корзину' : 'Бронирование создано',
          ),
        ),
      );
    }
  }

  Future<void> _openChat() async {
    final service = _service;
    if (service == null) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ChatsPage(scope: widget.scope, initialPartnerId: service.partnerId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = _service;
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : service == null
          ? const Center(child: Text('Не удалось загрузить услугу'))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 120),
                children: [
                  SizedBox(
                    height: 340,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (service.galleryImages.length <= 1)
                          NetworkImageBox(
                            imageUrl: service.primaryImage,
                            placeholderLabel: service.categoryName,
                          )
                        else
                          PageView.builder(
                            itemCount: service.galleryImages.length,
                            onPageChanged: (index) {
                              setState(() => _galleryIndex = index);
                            },
                            itemBuilder: (context, index) {
                              return NetworkImageBox(
                                imageUrl: service.galleryImages[index],
                                placeholderLabel: service.categoryName,
                              );
                            },
                          ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.08),
                                Colors.black.withValues(alpha: 0.7),
                              ],
                            ),
                          ),
                        ),
                        if (service.galleryImages.length > 1)
                          Positioned(
                            bottom: 72,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                service.galleryImages.length,
                                (index) {
                                  final active = index == _galleryIndex;
                                  return Container(
                                    width: active ? 10 : 7,
                                    height: active ? 10 : 7,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: active
                                          ? Colors.white
                                          : Colors.white.withValues(
                                              alpha: 0.45,
                                            ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    _TopActionButton(
                                      icon: Icons.arrow_back_rounded,
                                      onTap: () => Navigator.of(
                                        context,
                                      ).pop(service.isFavorite),
                                    ),
                                    const Spacer(),
                                    _TopActionButton(
                                      icon: service.isFavorite
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      onTap: _toggleFavorite,
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  service.categoryName,
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  service.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 8,
                                  children: [
                                    _HeroMeta(
                                      icon: Icons.location_on_rounded,
                                      label: service.city,
                                    ),
                                    _HeroMeta(
                                      icon: Icons.star_rounded,
                                      label:
                                          '${(_summary?.averageRating ?? service.rating).toStringAsFixed(1)} · ${_summary?.totalReviews ?? service.reviewsCount}',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formatServicePrice(service),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: AppPalette.teal,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  service.shortDescription.isNotEmpty
                                      ? service.shortDescription
                                      : service.fullDescription,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodyLarge?.copyWith(height: 1.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_variants.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          const SectionTitle(
                            title: 'Варианты услуги',
                            subtitle:
                                'Залы, тарифы и другие опции — выберите при бронировании',
                          ),
                          const SizedBox(height: 12),
                          ..._variants.map(
                            (variant) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              variant.name,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                            if (variant.description
                                                .isNotEmpty) ...[
                                              const SizedBox(height: 6),
                                              Text(
                                                variant.description,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(height: 1.4),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        formatPrice(variant.price),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              color: AppPalette.teal,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        const SectionTitle(
                          title: 'Описание услуги',
                          subtitle:
                              'Контент и условия сервиса, адаптированные под мобильный экран',
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              service.fullDescription.isNotEmpty
                                  ? service.fullDescription
                                  : 'Подробное описание пока не заполнено.',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyLarge?.copyWith(height: 1.6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const SectionTitle(title: 'О партнере'),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: AppPalette.gold,
                                  child: Text(
                                    service.partnerName.isNotEmpty
                                        ? service.partnerName[0].toUpperCase()
                                        : 'P',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        service.partnerName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        service.address.isNotEmpty
                                            ? service.address
                                            : service.city,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(color: Colors.black54),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const SectionTitle(title: 'Отзывы'),
                        const SizedBox(height: 12),
                        if (_reviews.isEmpty)
                          const EmptyStateCard(
                            icon: Icons.chat_bubble_outline_rounded,
                            title: 'Отзывов пока нет',
                            message:
                                'Первые оценки клиентов появятся здесь после завершенных заказов.',
                          )
                        else
                          ..._reviews.map(
                            (review) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              review.userFullName.isNotEmpty
                                                  ? review.userFullName
                                                  : 'Пользователь',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          Text('★ ${review.rating}'),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        review.comment.isNotEmpty
                                            ? review.comment
                                            : 'Без комментария',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(height: 1.5),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: service == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openChat,
                      icon: const Icon(Icons.forum_outlined),
                      label: const Text('Написать'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showOrderSheet(addToCart: true),
                      icon: const Icon(Icons.shopping_cart_checkout_rounded),
                      label: const Text('В корзину'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showOrderSheet(addToCart: false),
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: const Text('Забронировать'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _TopActionButton extends StatelessWidget {
  const _TopActionButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

class _HeroMeta extends StatelessWidget {
  const _HeroMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderSheet extends StatefulWidget {
  const _OrderSheet({
    required this.scope,
    required this.service,
    required this.variants,
    required this.addToCart,
  });

  final AppScope scope;
  final ServiceItem service;
  final List<ServiceVariant> variants;
  final bool addToCart;

  @override
  State<_OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends State<_OrderSheet> {
  late final TextEditingController _guestsController;
  late final TextEditingController _notesController;
  late final bool _hasVariants;
  late final List<BookingExtraField> _extraFields;
  late final Map<String, TextEditingController> _extraControllers;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  String? _selectedVariantId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _guestsController = TextEditingController(text: '80');
    _notesController = TextEditingController();
    _hasVariants = !widget.addToCart && widget.variants.isNotEmpty;
    _extraFields = _hasVariants
        ? const <BookingExtraField>[]
        : bookingExtraFieldsForCategory(widget.service.categoryName);
    _extraControllers = <String, TextEditingController>{
      for (final field in _extraFields) field.key: TextEditingController(),
    };
    _selectedVariantId = widget.variants.length == 1
        ? widget.variants.first.id
        : null;
  }

  @override
  void dispose() {
    _guestsController.dispose();
    _notesController.dispose();
    for (final controller in _extraControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final service = widget.service;
    setState(() => _saving = true);
    final hh = _selectedTime.hour.toString().padLeft(2, '0');
    final mm = _selectedTime.minute.toString().padLeft(2, '0');
    try {
      if (_hasVariants &&
          (_selectedVariantId == null || _selectedVariantId!.isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Выберите вариант услуги')),
        );
        setState(() => _saving = false);
        return;
      }
      if (widget.addToCart) {
        await widget.scope.cartUseCases.add(
          serviceId: service.id,
          eventDate: _selectedDate,
          quantity: int.tryParse(_guestsController.text) ?? 1,
          notes: _notesController.text,
        );
      } else {
        final extraParams = collectBookingExtraParams(
          _extraFields,
          _extraControllers,
        );
        if (_selectedVariantId != null) {
          final variant = widget.variants.firstWhere(
            (item) => item.id == _selectedVariantId,
          );
          extraParams['variantName'] = variant.name;
        }
        await widget.scope.bookingsUseCases.createBooking(
          serviceId: service.id,
          eventDate: _selectedDate,
          eventTime: '$hh:$mm',
          guestsCount: int.tryParse(_guestsController.text) ?? 1,
          notes: _notesController.text,
          variantId: _selectedVariantId,
          extraParams: extraParams.isEmpty ? null : extraParams,
        );
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxSheetHeight = MediaQuery.of(context).size.height * 0.92;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle(
                    title: widget.addToCart
                        ? 'Добавить в корзину'
                        : 'Забронировать услугу',
                    subtitle:
                        'Укажите детали мероприятия, чтобы продолжить оформление.',
                  ),
                  const SizedBox(height: 18),
                  if (_hasVariants) ...[
                    ServiceVariantPicker(
                      variants: widget.variants,
                      selectedVariantId: _selectedVariantId,
                      onSelected: (value) {
                        setState(() => _selectedVariantId = value);
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Дата мероприятия'),
                    subtitle: Text(formatSimpleDate(_selectedDate)),
                    trailing: const Icon(Icons.calendar_today_rounded),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        initialDate: _selectedDate,
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Время'),
                    subtitle: Text(_selectedTime.format(context)),
                    trailing: const Icon(Icons.schedule_rounded),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _selectedTime,
                      );
                      if (picked != null) {
                        setState(() => _selectedTime = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _guestsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Количество гостей',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Комментарий'),
                  ),
                  if (_extraFields.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    BookingExtraParamsForm(
                      fields: _extraFields,
                      controllers: _extraControllers,
                    ),
                  ],
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: Text(
                  _saving
                      ? 'Отправляем...'
                      : widget.addToCart
                      ? 'Добавить в корзину'
                      : 'Подтвердить',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
