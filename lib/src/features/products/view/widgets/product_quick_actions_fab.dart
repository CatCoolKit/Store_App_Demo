import 'package:flutter/material.dart';
import 'package:store_app_demo/src/app/router/route_names.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

class ProductQuickActionsFab extends StatefulWidget {
  const ProductQuickActionsFab({super.key});

  @override
  State<ProductQuickActionsFab> createState() => _ProductQuickActionsFabState();
}

class _ProductQuickActionsFabState extends State<ProductQuickActionsFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fabController;
  late final Animation<double> _fabExpandAnimation;
  bool _isFabExpanded = false;

  static const List<_FabQuickAction> _quickActions = [
    _FabQuickAction(
      title: 'Upload file excel',
      icon: Icons.upload_file_rounded,
      iconColor: Color(0xFF43A047),
    ),
    _FabQuickAction(
      title: 'Thêm nhà cung cấp',
      icon: Icons.local_shipping_rounded,
      iconColor: Color(0xFFFB8C00),
      routeName: RouteNames.addSupplier,
    ),
    _FabQuickAction(
      title: 'Thêm nhóm hàng',
      icon: Icons.grid_view_rounded,
      iconColor: Color(0xFF00ACC1),
      routeName: RouteNames.addProductGroup,
    ),
    _FabQuickAction(
      title: 'Thêm sản phẩm',
      icon: Icons.add_rounded,
      iconColor: Color(0xFF43A047),
      routeName: RouteNames.addProduct,
    ),
    _FabQuickAction(
      title: 'Thêm nhanh sản phẩm',
      icon: Icons.sell_rounded,
      iconColor: Color(0xFF1E88E5),
      routeName: RouteNames.bulkQuickProducts,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _fabExpandAnimation = CurvedAnimation(
      parent: _fabController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  void _toggleFab() {
    if (_isFabExpanded) {
      _fabController.reverse();
    } else {
      _fabController.forward();
    }
    setState(() {
      _isFabExpanded = !_isFabExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      height: 320,
      child: Stack(
        alignment: Alignment.bottomRight,
        clipBehavior: Clip.none,
        children: [
          ...List.generate(_quickActions.length, (index) {
            final action = _quickActions[index];
            const spacing = 52.0;
            final bottomOffset = (_quickActions.length - index) * spacing;
            return AnimatedBuilder(
              animation: _fabExpandAnimation,
              builder: (_, __) {
                final progress = _fabExpandAnimation.value;
                return Positioned(
                  right: 0,
                  bottom: 16 + (bottomOffset * progress),
                  child: Opacity(
                    opacity: progress,
                    child: IgnorePointer(
                      ignoring: !_isFabExpanded,
                      child: _FabQuickActionRow(
                        title: action.title,
                        icon: action.icon,
                        iconColor: action.iconColor,
                        onTap: () {
                          _toggleFab();
                          if (action.routeName != null) {
                            Navigator.of(context)
                                .pushNamed(action.routeName!);
                          }
                        },
                      ),
                    ),
                  ),
                );
              },
            );
          }),
          Positioned(
            right: 0,
            bottom: 0,
            child: SizedBox(
              width: 48,
              height: 48,
              child: FloatingActionButton(
                onPressed: _toggleFab,
                backgroundColor: Colors.white,
                foregroundColor: AppColors.support,
                child: AnimatedRotation(
                  turns: _isFabExpanded ? 0.125 : 0.0,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    _isFabExpanded ? Icons.close_rounded : Icons.add_rounded,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FabQuickAction {
  const _FabQuickAction({
    required this.title,
    required this.icon,
    required this.iconColor,
    this.routeName,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final String? routeName;
}

class _FabQuickActionRow extends StatelessWidget {
  const _FabQuickActionRow({
    required this.icon,
    required this.title,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Text(title),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
        ],
      ),
    );
  }
}
