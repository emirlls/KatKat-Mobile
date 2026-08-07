import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:signalr_netcore/signalr_client.dart';

import '../auth/auth_service.dart';
import '../auth/auth_state.dart';
import '../config/app_config.dart';

/// Wraps the KatKatHub SignalR connection - mirrors `signalr-service.ts` exactly: one lazily
/// created, auto-reconnecting connection; complex-group membership is tracked and re-joined
/// after a reconnect (a fresh connection id silently drops group membership otherwise, which
/// would otherwise stop complex-scoped events - SOS/reservations/issues - after a network blip).
class SignalRService {
  final AuthService _authService;
  HubConnection? _connection;
  Future<void>? _startFuture;
  final Set<String> _joinedComplexGroups = {};

  SignalRService(this._authService);

  HubConnection _getConnection() {
    final existing = _connection;
    if (existing != null) return existing;

    final connection = HubConnectionBuilder()
        .withUrl(
          AppConfig.signalrHubUrl,
          options: HttpConnectionOptions(
            accessTokenFactory: () async => _authService.getValidAccessToken() ?? '',
          ),
        )
        .withAutomaticReconnect()
        .build();

    connection.onreconnected(({String? connectionId}) {
      for (final complexId in _joinedComplexGroups) {
        connection.invoke('JoinComplexGroupAsync', args: [complexId]);
      }
    });

    _connection = connection;
    return connection;
  }

  Future<HubConnection> ensureConnected() async {
    final connection = _getConnection();
    if (connection.state == HubConnectionState.Disconnected) {
      _startFuture ??= connection.start()?.whenComplete(() => _startFuture = null);
      await _startFuture;
    }
    return connection;
  }

  Future<void> joinComplexGroup(String complexId) async {
    _joinedComplexGroups.add(complexId);
    final connection = await ensureConnected();
    await connection.invoke('JoinComplexGroupAsync', args: [complexId]);
  }

  Future<void> leaveComplexGroup(String complexId) async {
    _joinedComplexGroups.remove(complexId);
    final connection = _connection;
    if (connection != null && connection.state == HubConnectionState.Connected) {
      await connection.invoke('LeaveComplexGroupAsync', args: [complexId]);
    }
  }

  /// Subscribes to a KatKatHub server event; call the returned function to unsubscribe.
  void Function() onHubEvent(String eventName, void Function(List<Object?>? arguments) handler) {
    final connection = _getConnection();
    connection.on(eventName, handler);
    return () => connection.off(eventName, method: handler);
  }
}

final signalRServiceProvider = Provider<SignalRService>((ref) => SignalRService(ref.watch(authServiceProvider)));
