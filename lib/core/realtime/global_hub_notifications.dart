import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_state.dart';
import '../toast/toast_state.dart';
import 'katkat_hub_events.dart';
import 'signalr_service.dart';

/// Mounted once at the app root - notifies a user of a live event regardless of which screen
/// they're on, mirroring `GlobalHubNotifications.tsx`. Reservation approve/reject already push
/// straight to the reserver's own connection (SignalR `Clients.User`), not a complex group, so
/// this only needs the connection itself established - no group-join required.
class GlobalHubNotifications extends ConsumerStatefulWidget {
  final Widget child;

  const GlobalHubNotifications({super.key, required this.child});

  @override
  ConsumerState<GlobalHubNotifications> createState() => _GlobalHubNotificationsState();
}

class _GlobalHubNotificationsState extends ConsumerState<GlobalHubNotifications> {
  void Function()? _unsubscribeApproved;
  void Function()? _unsubscribeRejected;
  bool _connected = false;

  void _connectAndSubscribe() {
    if (_connected) return;
    _connected = true;

    final signalR = ref.read(signalRServiceProvider);
    signalR.ensureConnected();

    _unsubscribeApproved ??= signalR.onHubEvent(KatKatHubEvents.resourceReservationApproved, (_) {
      ref.read(toastProvider.notifier).show('Rezervasyon talebiniz onaylandı.', tone: ToastTone.success);
    });

    _unsubscribeRejected ??= signalR.onHubEvent(KatKatHubEvents.resourceReservationRejected, (arguments) {
      final dto = (arguments != null && arguments.isNotEmpty) ? arguments.first as Map<String, dynamic>? : null;
      final reason = dto?['rejectionReason'] as String?;
      ref.read(toastProvider.notifier).show(
            (reason != null && reason.isNotEmpty)
                ? 'Rezervasyon talebiniz reddedildi: $reason'
                : 'Rezervasyon talebiniz reddedildi.',
            tone: ToastTone.danger,
          );
    });
  }

  @override
  void dispose() {
    _unsubscribeApproved?.call();
    _unsubscribeRejected?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider.select((s) => s.isAuthenticated), (previous, isAuthenticated) {
      if (isAuthenticated) _connectAndSubscribe();
    });
    if (ref.watch(authStateProvider.select((s) => s.isAuthenticated))) {
      _connectAndSubscribe();
    }
    return widget.child;
  }
}
