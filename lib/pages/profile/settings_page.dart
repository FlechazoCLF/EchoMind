import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/user_settings_provider.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _userNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _avatarTextController = TextEditingController();
  final _gitRepoController = TextEditingController();
  final _gitBranchController = TextEditingController();

  bool _didHydrate = false;

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _avatarTextController.dispose();
    _gitRepoController.dispose();
    _gitBranchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(userSettingsProvider);
    if (!_didHydrate) {
      _userNameController.text = settings.nickname;
      _emailController.text = settings.email;
      _avatarTextController.text = settings.avatarText;
      _gitRepoController.text = settings.gitRepoUrl;
      _gitBranchController.text = settings.gitBranch;
      _didHydrate = true;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              child: Text(
                _avatarTextController.text.isEmpty
                    ? settings.avatarText
                    : String.fromCharCode(_avatarTextController.text.runes.first)
                        .toUpperCase(),
                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _userNameController,
            decoration: const InputDecoration(
              labelText: '昵称',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _avatarTextController,
            decoration: const InputDecoration(
              labelText: '头像文字',
              hintText: '输入一个字母或汉字',
              prefixIcon: Icon(Icons.account_circle_outlined),
            ),
            maxLength: 2,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: '邮箱',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            value: false,
            onChanged: (_) {},
            title: const Text('深色模式'),
            subtitle: const Text('主题系统将在后续版本接入'),
          ),
          const SizedBox(height: 20),
          Text(
            'Git 数据同步',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _gitRepoController,
                    decoration: const InputDecoration(
                      labelText: 'Git 仓库地址',
                      hintText: 'https://gitea.com/you/echomind-data.git',
                      prefixIcon: Icon(Icons.cloud_sync_outlined),
                    ),
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _gitBranchController,
                    decoration: const InputDecoration(
                      labelText: '分支',
                      hintText: 'main',
                      prefixIcon: Icon(Icons.account_tree_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pullGitRepository,
                          icon: const Icon(Icons.download),
                          label: const Text('拉取同步'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _saveSettings,
                          icon: const Icon(Icons.save),
                          label: const Text('保存配置'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _saveSettings,
            icon: const Icon(Icons.save),
            label: const Text('保存设置'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveSettings() async {
    await ref.read(userSettingsProvider.notifier).save(
          UserSettings(
            nickname: _userNameController.text,
            email: _emailController.text,
            avatarText: _avatarTextController.text,
            gitRepoUrl: _gitRepoController.text,
            gitBranch: _gitBranchController.text,
          ),
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('设置已保存，首页和我的页已同步')),
    );
  }

  Future<void> _pullGitRepository() async {
    await _saveSettings();
    if (!mounted) return;

    final repo = _gitRepoController.text.trim();
    if (repo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先填写 Git 仓库地址')),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('同步配置已保存'),
          content: const Text(
            '仓库地址已经保存。移动端真正执行 git clone/pull 需要接入 Git 同步模块，下一步可以把本地 Markdown 数据目录和仓库内容做双向同步。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('知道了'),
            ),
          ],
        );
      },
    );
  }
}
