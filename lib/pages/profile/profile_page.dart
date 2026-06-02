import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/memory_provider.dart';
import '../../providers/user_settings_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memories = ref.watch(memoryProvider);
    final settings = ref.watch(userSettingsProvider);
    final totalReviews = memories.fold<int>(0, (sum, item) => sum + item.reviewCount);
    final mastered = memories.where((memory) => memory.mastery >= 80).length;
    final level = 1 + (totalReviews ~/ 10);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '我的',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => context.go('/profile/settings'),
                  icon: const Icon(Icons.settings),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      child: Text(
                        settings.avatarText,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.nickname,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text('Lv.$level 长期记忆练习者'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _MetricCard(label: '总记忆', value: '${memories.length}')),
                const SizedBox(width: 10),
                Expanded(child: _MetricCard(label: '总复习', value: '$totalReviews')),
                const SizedBox(width: 10),
                Expanded(child: _MetricCard(label: '已掌握', value: '$mastered')),
              ],
            ),
            const SizedBox(height: 20),
            Text('账号能力', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            _SettingTile(
              icon: Icons.wechat,
              title: '微信登录',
              subtitle: '需要微信开放平台应用、后端换取 openid/unionid',
              onTap: () => _showWechatLoginPlan(context),
            ),
            _SettingTile(
              icon: Icons.system_update,
              title: '检查更新',
              subtitle: '发布后可通过版本接口或应用商店推送更新',
              onTap: () => _showUpdatePlan(context),
            ),
            const SizedBox(height: 20),
            Text('成就系统', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            _AchievementTile(
              icon: Icons.local_fire_department,
              title: '连续复习启动',
              unlocked: totalReviews > 0,
            ),
            _AchievementTile(
              icon: Icons.library_add_check,
              title: '创建 10 条记忆',
              unlocked: memories.length >= 10,
            ),
            _AchievementTile(
              icon: Icons.psychology,
              title: '掌握 5 条记忆',
              unlocked: mastered >= 5,
            ),
            const SizedBox(height: 20),
            Text('设置', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            _SettingTile(
              icon: Icons.smart_toy_outlined,
              title: 'AI 配置',
              subtitle: '后续接入 OpenAI 兼容接口',
              onTap: () {},
            ),
            _SettingTile(
              icon: Icons.ios_share,
              title: '导出数据',
              subtitle: '本地 Markdown 与索引数据',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  void _showWechatLoginPlan(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('微信登录接入说明'),
        content: const Text(
          '需要先注册微信开放平台移动应用，拿到 AppID；客户端调起微信授权，后端用 code 换 access_token 和 openid/unionid，再绑定 EchoMind 用户。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  void _showUpdatePlan(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('更新推送方案'),
        content: const Text(
          '安卓上架应用商店时，商店会处理版本更新。自分发 APK 时，需要后端提供 latestVersion、downloadUrl 和 changelog，App 启动时检查版本并提示下载新版。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.icon,
    required this.title,
    required this.unlocked,
  });

  final IconData icon;
  final String title;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              unlocked ? Colors.amber.withValues(alpha: 0.18) : Colors.grey.shade100,
          child: Icon(icon, color: unlocked ? Colors.amber.shade800 : Colors.grey),
        ),
        title: Text(title),
        trailing: Icon(
          unlocked ? Icons.verified : Icons.lock_outline,
          color: unlocked ? Colors.green : Colors.grey,
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
