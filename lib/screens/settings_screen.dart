import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../game_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/system_widgets.dart';
import 'profile_flow.dart';
import 'quests_screen.dart';
import 'themes_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name;
  late final TextEditingController _penalty;

  @override
  void initState() {
    super.initState();
    final p = context.read<GameState>().player!;
    _name = TextEditingController(text: p.name);
    _penalty = TextEditingController(text: p.penaltyText);
  }

  @override
  void dispose() {
    _name.dispose();
    _penalty.dispose();
    super.dispose();
  }

  void _toast(String msg) => sysToast(context, msg);

  Future<void> _export(GameState g) async {
    await Clipboard.setData(ClipboardData(text: g.exportJson()));
    _toast('[SİSTEM] Yedek panoya kopyalandı. Notlar\'a ya da bir yere yapıştırıp sakla.');
  }

  Future<void> _import(GameState g) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Sys.panel,
        title: Text('YEDEĞİ GERİ YÜKLE', style: Sys.header(null, 14)),
        content: TextField(
          controller: ctrl,
          maxLines: 8,
          style: const TextStyle(color: Sys.text, fontSize: 11),
          decoration: const InputDecoration(hintText: 'Yedek metnini buraya yapıştır'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yükle')),
        ],
      ),
    );
    final raw = ctrl.text;
    ctrl.dispose();
    if (ok != true || !mounted) return;
    final success = g.importJson(raw);
    _toast(success ? '[SİSTEM] Kayıt geri yüklendi.' : '[SİSTEM] Geçersiz yedek.');
    if (success && mounted) {
      _name.text = g.player!.name;
      _penalty.text = g.player!.penaltyText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    final p = g.player;
    if (p == null) return const Scaffold();
    return SysScaffold(
      title: 'AYARLAR',
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          SystemPanel(
            title: 'Oyuncu',
            child: Column(
              children: [
                TextField(
                  controller: _name,
                  style: const TextStyle(color: Sys.text, fontWeight: FontWeight.w700),
                  decoration: const InputDecoration(labelText: 'Savaşçı adı'),
                  onSubmitted: (v) {
                    if (v.trim().isNotEmpty) g.setName(v.trim());
                  },
                ),
                const SizedBox(height: 10),
                SysButton('Adı kaydet', onTap: () {
                  if (_name.text.trim().isNotEmpty) {
                    g.setName(_name.text.trim());
                    _toast('[SİSTEM] Ad güncellendi.');
                  }
                }),
              ],
            ),
          ),
          SystemPanel(
            title: 'Sistem profili',
            icon: Icons.psychology_alt,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  g.profile == null
                      ? 'Sistem seni henüz tanımıyor.'
                      : 'Profil: ${g.profile!.focus.map((a) => a.label).join(', ')} · tempo ${['', 'hafif', 'dengeli', 'savaşçı'][g.profile!.intensity.clamp(1, 3).toInt()]}',
                  style: const TextStyle(color: Sys.textDim, fontSize: 12.5),
                ),
                const SizedBox(height: 10),
                SysButton(g.profile == null ? 'Tanışalım' : 'Profilimi yeniden oluştur',
                    icon: Icons.psychology_alt,
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => const ProfileFlow(existing: true)))),
              ],
            ),
          ),
          SystemPanel(
            title: 'Görevler & görünüm',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SysButton('Görev listesini düzenle',
                    icon: Icons.tune,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuestsScreen()))),
                const SizedBox(height: 10),
                SysButton('Temalar',
                    icon: Icons.palette_outlined,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ThemesScreen()))),
              ],
            ),
          ),
          SystemPanel(
            title: 'Zor mod',
            color: p.hardMode ? Sys.red : null,
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: p.hardMode,
                  onChanged: g.setHardMode,
                  title: const Text('Ceza sistemi', style: TextStyle(color: Sys.text, fontWeight: FontWeight.w700)),
                  subtitle: const Text('Kaçırılan gün = XP kaybı + ertesi gün ceza görevi.',
                      style: TextStyle(color: Sys.textDim, fontSize: 12)),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _penalty,
                  maxLines: 2,
                  style: const TextStyle(color: Sys.text),
                  decoration: const InputDecoration(labelText: 'Ceza görevi'),
                ),
                const SizedBox(height: 10),
                SysButton('Cezayı kaydet', color: Sys.red, onTap: () {
                  if (_penalty.text.trim().isNotEmpty) {
                    g.setPenaltyText(_penalty.text.trim());
                    _toast('[SİSTEM] Ceza güncellendi.');
                  }
                }),
              ],
            ),
          ),
          SystemPanel(
            title: 'Veri',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Tüm veriler sadece bu cihazda tutulur. Ara ara yedek al: '
                  'telefon değiştirirsen ya da tarayıcı verisi silinirse geri yükleyebilirsin.',
                  style: TextStyle(color: Sys.textDim, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 12),
                SysButton('Yedeği kopyala', icon: Icons.copy, onTap: () => _export(g)),
                const SizedBox(height: 10),
                SysButton('Yedeği geri yükle', icon: Icons.download, onTap: () => _import(g)),
                const SizedBox(height: 22),
                SysButton('Her şeyi sıfırla', icon: Icons.delete_forever, color: Sys.red, onTap: () async {
                  final ok = await confirmDialog(
                      context, 'Her şey silinsin mi?', 'Seviye, statlar, görevler, kayıtlar. Geri dönüşü yok.');
                  if (!ok) return;
                  if (!context.mounted) return;
                  final ok2 = await confirmDialog(context, 'Emin misin?', 'Son şans. Yedek aldın mı?');
                  if (!ok2) return;
                  if (!context.mounted) return;
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  await g.resetAll();
                }),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Uyanış v3.0 · TurkAI',
                textAlign: TextAlign.center, style: TextStyle(color: Sys.textDim, fontSize: 11)),
          ),
        ],
      ),
    );
  }
}
