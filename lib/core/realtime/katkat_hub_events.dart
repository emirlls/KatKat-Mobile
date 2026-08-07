/// Event names pushed by KatKatHub - mirrors `KatKatHubConsts.EventNames` on the backend and
/// `signalr-service.ts`'s `KatKatHubEvents` exactly.
class KatKatHubEvents {
  KatKatHubEvents._();

  static const p2pRequestCreated = 'ReceiveP2PRequestCreated';
  static const p2pRequestFulfilled = 'ReceiveP2PRequestFulfilled';
  static const p2pRequestCancelled = 'ReceiveP2PRequestCancelled';
  static const resourceReservationCreated = 'ReceiveResourceReservationCreated';
  static const resourceReservationCancelled = 'ReceiveResourceReservationCancelled';
  static const resourceReservationApproved = 'ReceiveResourceReservationApproved';
  static const resourceReservationRejected = 'ReceiveResourceReservationRejected';
  static const sosAlert = 'ReceiveSosAlert';
  static const sosAlertResolved = 'ReceiveSosAlertResolved';
  static const issueCreated = 'ReceiveIssueCreated';
  static const issueInProgress = 'ReceiveIssueInProgress';
  static const issueResolved = 'ReceiveIssueResolved';
}
