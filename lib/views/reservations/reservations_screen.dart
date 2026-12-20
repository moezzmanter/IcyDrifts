import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/reservation.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/reservation_viewmodel.dart';
import '../widgets/status_banners.dart';
import 'reservation_form_screen.dart';

class ReservationsScreen extends StatelessWidget {
  const ReservationsScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    Reservation reservation,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la réservation ?'),
        content: Text(
          'Voulez-vous vraiment annuler votre réservation pour « ${reservation.eventTitle} » ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              minimumSize: const Size(0, 40),
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final ok = await context.read<ReservationViewModel>().deleteReservation(
      reservation.id,
    );
    if (ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Réservation supprimée.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final resVm = context.watch<ReservationViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mes réservations')),
      body: Column(
        children: [
          if (auth.isOffline)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: OfflineBanner(),
            ),
          if (resVm.errorMessage != null && resVm.reservations.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: MessageBanner(
                message: resVm.errorMessage!,
                onDismiss: resVm.clearError,
              ),
            ),
          Expanded(child: _buildBody(context, resVm)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, ReservationViewModel resVm) {
    if (resVm.isLoading && resVm.reservations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (resVm.errorMessage != null && resVm.reservations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: Colors.white54,
              ),
              const SizedBox(height: 12),
              Text(
                resVm.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: resVm.retry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    if (resVm.reservations.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.confirmation_number_outlined,
                size: 52,
                color: Colors.white54,
              ),
              SizedBox(height: 12),
              Text(
                'Aucune réservation pour le moment.',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 6),
              Text(
                'Choisissez un événement dans l\'onglet Événements pour réserver votre place.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: resVm.reservations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final reservation = resVm.reservations[index];
        return _ReservationCard(
          reservation: reservation,
          isBusy: resVm.isSubmitting,
          onEdit: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ReservationFormScreen(existing: reservation),
              ),
            );
          },
          onDelete: () => _confirmDelete(context, reservation),
        );
      },
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.reservation,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  final Reservation reservation;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final placeLabel = reservation.placesCount > 1 ? 'places' : 'place';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    reservation.eventTitle,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.iceBlue.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    reservation.tier.label,
                    style: const TextStyle(
                      color: AppTheme.iceBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${AppFormatters.dateTime(reservation.eventDate)} · ${reservation.eventLocation}',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${reservation.placesCount} $placeLabel',
                  style: const TextStyle(color: Colors.white70),
                ),
                const Spacer(),
                Text(
                  AppFormatters.tnd(reservation.totalPriceTnd),
                  style: const TextStyle(
                    color: AppTheme.iceBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (reservation.carModel.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.directions_car_outlined,
                    size: 15,
                    color: Colors.white60,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      reservation.carModel,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (reservation.notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                reservation.notes,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: isBusy ? null : onDelete,
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Supprimer'),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: isBusy ? null : onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Modifier'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
