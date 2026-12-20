import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/drift_event.dart';
import '../../models/reservation.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/reservation_viewmodel.dart';
import '../widgets/status_banners.dart';

class ReservationFormScreen extends StatefulWidget {
  const ReservationFormScreen({super.key, this.event, this.existing})
    : assert(
        (event == null) != (existing == null),
        'Provide either event (create) or existing (edit).',
      );

  final DriftEvent? event;
  final Reservation? existing;

  @override
  State<ReservationFormScreen> createState() => _ReservationFormScreenState();
}

class _ReservationFormScreenState extends State<ReservationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _carController;
  late final TextEditingController _notesController;
  late PassTier _selectedTier;
  late int _placesCount;

  bool get _isEditing => widget.existing != null;
  String get _eventTitle => widget.event?.title ?? widget.existing!.eventTitle;
  String get _eventLocation =>
      widget.event?.location ?? widget.existing!.eventLocation;
  DateTime get _eventDate =>
      widget.event?.eventDate ?? widget.existing!.eventDate;
  double get _basePriceTnd =>
      widget.event?.basePriceTnd ?? widget.existing!.basePriceTnd;

  double get _unitPrice => _basePriceTnd * _selectedTier.priceMultiplier;
  double get _totalPrice => _unitPrice * _placesCount;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _selectedTier = existing?.tier ?? PassTier.spectator;
    _placesCount = (existing?.placesCount ?? 1).clamp(
      1,
      AppConstants.maxPlacesPerReservation,
    );
    _carController = TextEditingController(text: existing?.carModel ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
  }

  @override
  void dispose() {
    _carController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();

    final resVm = context.read<ReservationViewModel>();
    final bool ok;
    if (_isEditing) {
      ok = await resVm.updateReservation(
        existing: widget.existing!,
        tier: _selectedTier,
        placesCount: _placesCount,
        carModel: _carController.text,
        notes: _notesController.text,
      );
    } else {
      ok = await resVm.createReservation(
        event: widget.event!,
        tier: _selectedTier,
        placesCount: _placesCount,
        carModel: _carController.text,
        notes: _notesController.text,
      );
    }

    if (!mounted) {
      return;
    }
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Réservation mise à jour.' : 'Réservation confirmée !',
          ),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final resVm = context.watch<ReservationViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Modifier la réservation' : 'Nouvelle réservation',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _eventTitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${AppFormatters.dateTime(_eventDate)} · $_eventLocation',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (auth.isOffline) ...[
                  const SizedBox(height: 12),
                  const OfflineBanner(),
                ],
                if (resVm.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  MessageBanner(
                    message: resVm.errorMessage!,
                    onDismiss: resVm.clearError,
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  'Type de pass',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: PassTier.values.map((tier) {
                    final selected = tier == _selectedTier;
                    final price = _basePriceTnd * tier.priceMultiplier;
                    return ChoiceChip(
                      label: Text(
                        '${tier.label} · ${AppFormatters.tnd(price)}',
                      ),
                      selected: selected,
                      onSelected: resVm.isSubmitting
                          ? null
                          : (_) {
                              setState(() {
                                _selectedTier = tier;
                              });
                            },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text(
                  'Nombre de places',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton.outlined(
                      onPressed: (!resVm.isSubmitting && _placesCount > 1)
                          ? () {
                              setState(() {
                                _placesCount--;
                              });
                            }
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(
                        '$_placesCount',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton.outlined(
                      onPressed:
                          (!resVm.isSubmitting &&
                              _placesCount <
                                  AppConstants.maxPlacesPerReservation)
                          ? () {
                              setState(() {
                                _placesCount++;
                              });
                            }
                          : null,
                      icon: const Icon(Icons.add_rounded),
                    ),
                    const Spacer(),
                    Text(
                      'Max ${AppConstants.maxPlacesPerReservation}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
                if (_selectedTier == PassTier.driver) ...[
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _carController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Modèle de voiture (Pilote)',
                      hintText: 'Ex : BMW E36 325i, Nissan S14...',
                      prefixIcon: Icon(Icons.directions_car_outlined),
                    ),
                    validator: Validators.carModel,
                  ),
                ],
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optionnel)',
                    hintText: 'Besoin particulier, coéquipier, paddock...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_selectedTier.label} × $_placesCount',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            Text(AppFormatters.tnd(_unitPrice)),
                          ],
                        ),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total estimé',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              AppFormatters.tnd(_totalPrice),
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: AppTheme.iceBlue,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: resVm.isSubmitting ? null : _submit,
                  child: resVm.isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _isEditing
                              ? 'Enregistrer les modifications'
                              : 'Confirmer la réservation',
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
