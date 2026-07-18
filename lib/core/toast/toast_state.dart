import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mirrors `ToastContext.tsx`'s three tones exactly.
enum ToastTone { normal, success, danger }

class ToastMessage {
  final int id;
  final String message;
  final ToastTone tone;

  const ToastMessage({required this.id, required this.message, required this.tone});
}

/// App-wide toast notifications (e.g. a rejected reservation arriving via SignalR on any
/// screen) - mirrors `ToastContext.tsx`'s auto-id-and-timeout queue exactly, including the
/// 6-second auto-dismiss.
class ToastNotifier extends StateNotifier<List<ToastMessage>> {
  static const _durationMs = 6000;

  ToastNotifier() : super(const []);

  int _nextId = 0;

  void show(String message, {ToastTone tone = ToastTone.normal}) {
    final id = _nextId++;
    state = [...state, ToastMessage(id: id, message: message, tone: tone)];
    Future.delayed(const Duration(milliseconds: _durationMs), () => _dismiss(id));
  }

  void _dismiss(int id) {
    state = state.where((toast) => toast.id != id).toList();
  }
}

final toastProvider = StateNotifierProvider<ToastNotifier, List<ToastMessage>>((ref) => ToastNotifier());
