part of '../../dashboard.page.dart';

class _DashboardNavigation extends StatelessWidget {
  const _DashboardNavigation({
    required this.selectedSection,
    required this.onSelect,
  });

  final _DashboardSection selectedSection;
  final ValueChanged<_DashboardSection> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: _deepRed.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: Row(
            children: [
              Expanded(
                child: _NavigationItem(
                  icon: Icons.home_outlined,
                  label: 'Dashboard',
                  active: selectedSection == _DashboardSection.dashboard,
                  onTap: () => onSelect(_DashboardSection.dashboard),
                ),
              ),
              Expanded(
                child: _NavigationItem(
                  icon: Icons.inventory_2_outlined,
                  label: 'Barang',
                  active: selectedSection == _DashboardSection.barang,
                  onTap: () => onSelect(_DashboardSection.barang),
                ),
              ),
              Expanded(
                child: _NavigationItem(
                  icon: Icons.point_of_sale,
                  label: 'Transaksi',
                  active: selectedSection == _DashboardSection.transaksi,
                  prominent: true,
                  onTap: () => onSelect(_DashboardSection.transaksi),
                ),
              ),
              Expanded(
                child: _NavigationItem(
                  icon: Icons.warning_amber_outlined,
                  label: 'Stok Rendah',
                  active: selectedSection == _DashboardSection.stokRendah,
                  onTap: () => onSelect(_DashboardSection.stokRendah),
                ),
              ),
              Expanded(
                child: _NavigationItem(
                  icon: Icons.bar_chart_outlined,
                  label: 'Laporan',
                  active: selectedSection == _DashboardSection.laporan,
                  onTap: () => onSelect(_DashboardSection.laporan),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.prominent = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final bool prominent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 64,
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.translate(
                offset: prominent ? const Offset(0, -11) : Offset.zero,
                child: Container(
                  width: prominent ? 52 : 38,
                  height: prominent ? 52 : 38,
                  decoration: BoxDecoration(
                    color: prominent || active ? _gold : Colors.transparent,
                    borderRadius: BorderRadius.circular(prominent ? 16 : 12),
                    border: prominent
                        ? Border.all(color: const Color(0xFFFFE7B0), width: 1.3)
                        : null,
                    boxShadow: prominent
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 9,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    icon,
                    size: prominent ? 24 : 21,
                    color: prominent || active
                        ? _deepRed
                        : const Color(0xFFFFE7B0),
                  ),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: active || prominent
                      ? Colors.white
                      : const Color(0xFFFFE7B0),
                  fontSize: 8,
                  fontWeight: active || prominent
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
