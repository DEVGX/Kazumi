import 'dart:io';
import 'package:flutter/material.dart';

import 'package:kazumi/bean/settings/settings_detail_scaffold.dart';
import 'package:kazumi/bean/settings/settings_list.dart';
import 'package:kazumi/bean/widget/loading_indicator.dart';
import 'package:kazumi/request/config/api_endpoints.dart';
import 'package:kazumi/services/storage/storage.dart';
import 'package:kazumi/services/update/auto_updater.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateSettingsPage extends StatefulWidget {
  const UpdateSettingsPage({super.key});

  @override
  State<UpdateSettingsPage> createState() => _UpdateSettingsPageState();
}

class _UpdateSettingsPageState extends State<UpdateSettingsPage> {
  bool _autoUpdate = GStorage.getSetting(SettingsKeys.autoUpdate);
  bool _pluginUpdate =
      GStorage.getSetting(SettingsKeys.checkPluginUpdateOnStartup);
  bool _checking = false;

  Future<void> _checkNow() async {
    if (_checking) return;
    setState(() => _checking = true);
    try {
      await AutoUpdater().manualCheckForUpdates();
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) => SettingsDetailScaffold(
        title: const Text('更新设置'),
        body: SettingsList(
          sections: [
            if (Platform.isWindows)
              SettingsSection(
                title: const Text('Apple TV 分支版本'),
                bottomInfo: const Text(
                  '已切换至个人 Fork (DEVGX/Kazumi) 发布通道，下载后将自动原地替换并重启，保留本地数据与定制界面。',
                ),
                tiles: [
                  SettingsTile(
                    leading: Icons.system_update_alt_rounded,
                    title: const Text('立即检查更新'),
                    description: Text('当前版本 ${ApiEndpoints.version}'),
                    trailing: _checking
                        ? const LoadingIndicator(size: 20)
                        : const Icon(Icons.chevron_right_rounded, size: 18),
                    onPressed: (_) => _checkNow(),
                  ),
                  SettingsTile(
                    leading: Icons.open_in_new_rounded,
                    title: const Text('打开发布页'),
                    description: const Text('查看所有 Apple TV 分支历史版本'),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                    onPressed: (_) => launchUrl(
                      Uri.parse('${ApiEndpoints.appleTvRepoUrl}/releases'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ],
              ),
            SettingsSection(
              title: const Text('启动时检查更新'),
              tiles: [
                SettingsTile.switchTile(
                  leading: Icons.update_rounded,
                  title: const Text('应用更新'),
                  description: Platform.isWindows
                      ? const Text('自动检查 DEVGX/Kazumi 的最新 Apple TV 发布版')
                      : null,
                  initialValue: _autoUpdate,
                  onToggle: (value) {
                    setState(() => _autoUpdate = value ?? !_autoUpdate);
                    GStorage.putSetting(SettingsKeys.autoUpdate, _autoUpdate);
                  },
                ),
                SettingsTile.switchTile(
                  leading: Icons.extension_rounded,
                  title: const Text('规则更新'),
                  description: Platform.isWindows
                      ? const Text('安全同步番剧解析规则，不影响本地界面')
                      : null,
                  initialValue: _pluginUpdate,
                  onToggle: (value) {
                    setState(() => _pluginUpdate = value ?? !_pluginUpdate);
                    GStorage.putSetting(
                      SettingsKeys.checkPluginUpdateOnStartup,
                      _pluginUpdate,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      );
}
