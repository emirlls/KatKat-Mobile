import '../permissions/permissions.dart';

/// One shared nav list for every role - mirrors `AppLayout.tsx`'s `NAV_ITEMS` exactly; visibility
/// is decided per item by permission/role so each role sees exactly the pages it can use.
class NavItem {
  final String path;
  final String label;
  final String? permission;
  final bool adminOnly;

  const NavItem({required this.path, required this.label, this.permission, this.adminOnly = false});
}

const List<NavItem> kNavItems = [
  NavItem(path: '/', label: 'Panel'),
  NavItem(path: '/leaderboard', label: 'Liderlik Tablosu'),
  NavItem(path: '/complexes', label: 'Sitem', permission: Permissions.complexesUpdate),
  NavItem(path: '/buildings', label: 'Bloklar & Daireler', permission: Permissions.buildingsCreate),
  NavItem(path: '/expenses', label: 'Giderler'),
  NavItem(path: '/issues', label: 'Arızalar'),
  NavItem(path: '/p2p-requests', label: 'Komşu Talepleri'),
  NavItem(path: '/reservations', label: 'Rezervasyonlar'),
  NavItem(path: '/sos', label: 'SOS'),
  NavItem(path: '/preferences', label: 'Bildirim Ayarları'),
  NavItem(path: '/admin/managers', label: 'Yöneticiler', adminOnly: true),
  NavItem(path: '/admin/sites', label: 'Tüm Siteler', adminOnly: true),
];
