/// Mirror of the backend `KatKatPermissions` constants
/// (`src/KatKat.Application.Contracts/Permissions`) - these exact dotted strings are the keys
/// ABP returns in `application-configuration.auth.grantedPolicies`, ported 1:1 from the web
/// app's `types/permissions.ts`. Keep in sync if a permission is added or renamed on the backend.
class Permissions {
  Permissions._();

  static const complexesUpdate = 'KatKat.Complexes.Update';
  static const complexesDelete = 'KatKat.Complexes.Delete';

  static const buildingsCreate = 'KatKat.Buildings.Create';
  static const buildingsUpdate = 'KatKat.Buildings.Update';
  static const buildingsDelete = 'KatKat.Buildings.Delete';

  static const flatsCreate = 'KatKat.Flats.Create';
  static const flatsUpdate = 'KatKat.Flats.Update';
  static const flatsDelete = 'KatKat.Flats.Delete';

  static const flatMembersApprove = 'KatKat.FlatMembers.Approve';
  static const flatMembersPromoteToManager = 'KatKat.FlatMembers.PromoteToManager';
  static const flatMembersInvite = 'KatKat.FlatMembers.Invite';
  static const flatMembersRemove = 'KatKat.FlatMembers.Remove';
  static const flatMembersUpdateResidentInfo = 'KatKat.FlatMembers.UpdateResidentInfo';

  static const p2pRequestsCreate = 'KatKat.P2PRequests.Create';

  static const expensesCreate = 'KatKat.Expenses.Create';

  static const issuesCreate = 'KatKat.Issues.Create';
  static const issuesResolve = 'KatKat.Issues.Resolve';

  static const resourcesCreate = 'KatKat.Resources.Create';

  static const resourceReservationsCreate = 'KatKat.ResourceReservations.Create';
  static const resourceReservationsApprove = 'KatKat.ResourceReservations.Approve';

  static const sosAlertsResolve = 'KatKat.SosAlerts.Resolve';
}
