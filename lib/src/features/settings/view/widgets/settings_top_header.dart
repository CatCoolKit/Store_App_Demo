import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';

class SettingsTopHeader extends StatelessWidget {
  const SettingsTopHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _ProfileCard(),
        _QuickActionsRow(),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Color(0xFFE0E0E0),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.image_outlined, color: Colors.grey),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No name',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text(
                  'Dùng thử - 26 ngày',
                  style: TextStyle(color: Colors.black87),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 16,
                      color: Color(0xFF673AB7),
                    ),
                    SizedBox(width: 4),
                    Text(
                      '0 đ',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                _TrialButton(),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.support,
            size: 30,
          ),
        ],
      ),
    );
  }
}

class _TrialButton extends StatelessWidget {
  const _TrialButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFF9800)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            size: 14,
            color: Color(0xFFFF9800),
          ),
          const SizedBox(width: 6),
          const Text(
            'Gia hạn gói',
            style: TextStyle(
              color: Color(0xFFFF9800),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE5E5E5)),
          bottom: BorderSide(color: Color(0xFFE5E5E5)),
        ),
      ),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        childAspectRatio: 1.55,
        children: const [
          _QuickSettingAction(
            icon: Icons.lock_open_rounded,
            color: Color(0xFF4CAF50),
            label: 'Đổi mật khẩu',
          ),
          _QuickSettingAction(
            icon: Icons.comment_bank_outlined,
            color: Color(0xFF9C27B0),
            label: 'Góp ý',
          ),
          _QuickSettingAction(
            icon: Icons.group_outlined,
            color: Color(0xFFFF9800),
            label: 'Cộng đồng',
          ),
          _QuickSettingAction(
            icon: Icons.wallet_outlined,
            color: Color(0xFF3F51B5),
            label: 'Tài khoản thưởng',
          ),
          _QuickSettingAction(
            icon: Icons.palette_outlined,
            color: Color(0xFFF44336),
            label: 'Thay đổi giao diện',
          ),
        ],
      ),
    );
  }
}

class _QuickSettingAction extends StatelessWidget {
  const _QuickSettingAction({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
