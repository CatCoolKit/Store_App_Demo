import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

class HomeSupportFab extends StatefulWidget {
  const HomeSupportFab({super.key});

  @override
  State<HomeSupportFab> createState() => _HomeSupportFabState();
}

class _HomeSupportFabState extends State<HomeSupportFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _expandAnimation;
  bool _expanded = false;

  static const List<_SupportAction> _actions = [
    _SupportAction(
      title: 'Call',
      icon: Icons.call_rounded,
      iconColor: Color(0xFF43A047),
    ),
    _SupportAction(
      title: 'Zalo',
      icon: Icons.chat_rounded,
      iconColor: Color(0xFF1E88E5),
    ),
    _SupportAction(
      title: 'Messenger',
      icon: Icons.message_rounded,
      iconColor: Color(0xFF7E57C2),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_expanded) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    setState(() {
      _expanded = !_expanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      height: 230,
      child: Stack(
        alignment: Alignment.bottomRight,
        clipBehavior: Clip.none,
        children: [
          ...List.generate(_actions.length, (index) {
            final action = _actions[index];
            const spacing = 52.0;
            final bottomOffset = (_actions.length - index) * spacing;
            return AnimatedBuilder(
              animation: _expandAnimation,
              builder: (_, __) {
                final progress = _expandAnimation.value;
                return Positioned(
                  right: 0,
                  bottom: 16 + (bottomOffset * progress),
                  child: Opacity(
                    opacity: progress,
                    child: IgnorePointer(
                      ignoring: !_expanded,
                      child: _SupportActionRow(
                        title: action.title,
                        icon: action.icon,
                        iconColor: action.iconColor,
                        onTap: _toggle,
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
                onPressed: _toggle,
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                child: AnimatedRotation(
                  turns: _expanded ? 0.125 : 0.0,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    _expanded ? Icons.close_rounded : Icons.support_agent_rounded,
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

class _SupportAction {
  const _SupportAction({
    required this.title,
    required this.icon,
    required this.iconColor,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
}

class _SupportActionRow extends StatelessWidget {
  const _SupportActionRow({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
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
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            width: 38,
            height: 38,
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
        ),
      ],
    );
  }
}
