import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const _userNameKey = 'settings_user_name';
  static const _emailKey = 'settings_email';
  static const _gitRepoKey = 'settings_git_repo_url';
  static const _gitBranchKey = 'settings_git_branch';

  final _userNameController = TextEditingController(text: 'EchoMind 用户');
  final _emailController = TextEditingController();
  final _gitRepoController = TextEditingController();
  final _gitBranchController = TextEditingController(text: 'main');
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _gitRepoController.dispose();
    _gitBranchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const CircleAvatar(radius: 44, child: Icon(Icons.person, size: 44)),
                const SizedBox(height: 20),
                TextField(
                  controller: _userNameController,
                  decoration: const InputDecoration(
                    labelText: '用户名',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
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

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userNameController.text =
          prefs.getString(_userNameKey) ?? 'EchoMind 用户';
      _emailController.text = prefs.getString(_emailKey) ?? '';
      _gitRepoController.text = prefs.getString(_gitRepoKey) ?? '';
      _gitBranchController.text = prefs.getString(_gitBranchKey) ?? 'main';
      _loading = false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, _userNameController.text.trim());
    await prefs.setString(_emailKey, _emailController.text.trim());
    await prefs.setString(_gitRepoKey, _gitRepoController.text.trim());
    await prefs.setString(
      _gitBranchKey,
      _gitBranchController.text.trim().isEmpty
          ? 'main'
          : _gitBranchController.text.trim(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('设置已保存')),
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
