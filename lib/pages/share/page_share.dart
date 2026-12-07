import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../constant/app_colors.dart';
import '../../constant/text_style.dart';
import '../../local/local_repository.dart';
import '../../view_model/profile_model.dart';
import '../../widget/app_card.dart';
import '../../bean/Diary.dart';
import '../../bean/body_data.dart';

/// 分享卡片 —— 对应原工程 `pages/share/page_share.dart`
///
/// 三种模板：今日热量 / 身体数据 / 饮食明细。
/// 用 `RepaintBoundary` 把预览区渲染成 PNG，可保存到文件或调起系统分享。
class SharePage extends StatefulWidget {
  const SharePage({super.key});

  @override
  State<SharePage> createState() => _SharePageState();
}

class _SharePageState extends State<SharePage> {
  final GlobalKey _cardKey = GlobalKey();
  int _tpl = 0;
  bool _busy = false;

  static const List<String> _tpls = <String>['今日热量', '身体数据', '饮食明细'];

  Future<Uint8List?> _capture() async {
    try {
      final RenderRepaintBoundary boundary = _cardKey.currentContext!
          .findRenderObject()! as RenderRepaintBoundary;
      final ui.Image img = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List();
    } catch (e) {
      _toast('生成图片失败：$e', error: true);
      return null;
    }
  }

  Future<String?> _write(Uint8List bytes) async {
    final Directory base = await getApplicationDocumentsDirectory();
    final Directory d = Directory(p.join(base.path, 'share'));
    if (!await d.exists()) await d.create(recursive: true);
    final File f = File(p.join(
        d.path, 'calmotion_${DateTime.now().millisecondsSinceEpoch}.png'));
    await f.writeAsBytes(bytes);
    return f.path;
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final Uint8List? bytes = await _capture();
    if (bytes == null) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    final String? path = await _write(bytes);
    if (!mounted) return;
    setState(() => _busy = false);
    _toast(path == null ? '保存失败' : '已保存到应用目录 share/ 文件夹');
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    final Uint8List? bytes = await _capture();
    if (bytes == null) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    final String? path = await _write(bytes);
    if (!mounted) return;
    setState(() => _busy = false);
    if (path == null) {
      _toast('生成失败', error: true);
      return;
    }
    try {
      await Share.shareXFiles(
        <XFile>[XFile(path)],
        text: '来自食卡卡 · 本地记录',
      );
    } catch (e) {
      _toast('调起分享失败：$e', error: true);
    }
  }

  void _toast(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
        backgroundColor: error ? AppColors.error : null,
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDEFEE),
      appBar: AppBar(
        title: const Text('分享卡片'),
        backgroundColor: const Color(0xFFEDEFEE),
        elevation: 0,
        actions: <Widget>[
          TextButton(
            onPressed: _busy ? null : _share,
            child: Text(_busy ? '生成中…' : '分享'),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: <Widget>[
                for (int i = 0; i < _tpls.length; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _tpl = i),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _tpl == i ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _tpls[i],
                          style: AppTextStyle.caption.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _tpl == i
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: RepaintBoundary(
                  key: _cardKey,
                  child: SizedBox(
                    width: 320,
                    child: _tpl == 0
                        ? _calorieCard()
                        : (_tpl == 1 ? _bodyCard() : _foodCard()),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _save,
                    icon: const Icon(Icons.download_outlined, size: 16),
                    label: const Text('保存图片'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GreenButton(
                    text: _busy ? '生成中…' : '分享',
                    onTap: _busy ? null : _share,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 卡片外框 ──
  Widget _frame({required Widget child}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF6BC47F), AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          child,
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Image.asset(
                'assets/images/3.0x/fitness_logo_round.png',
                width: 16,
                height: 16,
                errorBuilder: (_, __, ___) => const Icon(Icons.eco,
                    size: 14, color: Colors.white),
              ),
              const SizedBox(width: 5),
              const Text(
                '食卡卡',
                style: TextStyle(
                  fontFamily: AppTextStyle.fontPrimary,
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                _dateText(),
                style: const TextStyle(
                  fontFamily: AppTextStyle.fontPrimary,
                  fontSize: 9,
                  color: Color(0xCCFFFFFF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _dateText() {
    final DateTime d = DateTime.now();
    return '${d.year}.${d.month.toString().padLeft(2, '0')}.'
        '${d.day.toString().padLeft(2, '0')}';
  }

  Widget _big(String value, String unit) => Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          Text(
            value,
            style: const TextStyle(
              fontFamily: AppTextStyle.fontPrimary,
              fontSize: 40,
              height: 1.0,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            unit,
            style: const TextStyle(
              fontFamily: AppTextStyle.fontPrimary,
              fontSize: 12,
              color: Color(0xE6FFFFFF),
            ),
          ),
        ],
      );

  Widget _whiteLabel(String s) => Text(
        s,
        style: const TextStyle(
          fontFamily: AppTextStyle.fontPrimary,
          fontSize: 11,
          color: Color(0xE6FFFFFF),
        ),
      );

  Widget _pill(String s) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0x26FFFFFF),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          s,
          style: const TextStyle(
            fontFamily: AppTextStyle.fontPrimary,
            fontSize: 9.5,
            color: Colors.white,
          ),
        ),
      );

  // ── 模板 1：今日热量 ──
  Widget _calorieCard() {
    final repo = LocalRepository.I;
    final profile = context.watch<ProfileModel>().profile;
    final DateTime today = DateTime.now();
    final foods = repo.foodOf(today);
    final sports = repo.sportOf(today);
    final intake = foods.fold<double>(0, (double a, b) => a + b.calorie);
    final burn = sports.fold<double>(0, (double a, b) => a + b.calorie);
    final protein = foods.fold<double>(0, (double a, b) => a + b.protein);
    final carb = foods.fold<double>(0, (double a, b) => a + b.carbohydrate);
    final fat = foods.fold<double>(0, (double a, b) => a + b.fat);
    final remain = profile.caloriePlan + burn - intake;

    return _frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _whiteLabel(remain >= 0 ? '今日还可摄入' : '今日已超出'),
          const SizedBox(height: 4),
          _big(remain.abs().toStringAsFixed(0), 'kcal'),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _pill('预算 ${profile.caloriePlan.toStringAsFixed(0)}'),
              const SizedBox(width: 6),
              _pill('摄入 ${intake.toStringAsFixed(0)}'),
              const SizedBox(width: 6),
              _pill('消耗 ${burn.toStringAsFixed(0)}'),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              _macro('碳水', carb, 0.56),
              _macro('蛋白', protein, 0.16),
              _macro('脂肪', fat, 0.28),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _pill('饮水 ${repo.waterOf(today)}ml'),
              const SizedBox(width: 6),
              _pill('断食 ${repo.fastingHoursOf(today).toStringAsFixed(1)}h'),
              const SizedBox(width: 6),
              _pill('连续 ${repo.streakDays()} 天'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _macro(String name, double g, double percent) {
    final double target = (context.read<ProfileModel>().profile.caloriePlan *
            percent /
            (name == '脂肪' ? 9 : 4));
    final double r = target <= 0 ? 0 : (g / target).clamp(0.0, 1.0);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '$name ${g.toStringAsFixed(0)}g',
            style: const TextStyle(
              fontFamily: AppTextStyle.fontPrimary,
              fontSize: 10,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: r,
              minHeight: 4,
              backgroundColor: const Color(0x33FFFFFF),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ── 模板 2：身体数据 ──
  Widget _bodyCard() {
    final repo = LocalRepository.I;
    final profile = context.watch<ProfileModel>().profile;
    final List<BodyData> body = repo.bodyRecords();
    final double weight = profile.weight;
    final double h = profile.height;
    final double bmi = h <= 0 ? 0 : weight / ((h / 100) * (h / 100));
    final double? fat = body.isEmpty ? null : body.last.fatRate;
    final double? delta = body.length < 2
        ? null
        : (body.last.weight - body[body.length - 2].weight);

    return _frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _whiteLabel('当前体重'),
          const SizedBox(height: 4),
          _big(weight.toStringAsFixed(1), 'kg'),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _pill('BMI ${bmi.toStringAsFixed(1)} · ${profile.bmiLevel}'),
              const SizedBox(width: 6),
              if (fat != null) _pill('体脂 ${fat.toStringAsFixed(1)}%'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _pill('身高 ${h.toStringAsFixed(0)}cm'),
              const SizedBox(width: 6),
              _pill('目标 ${profile.targetWeight.toStringAsFixed(1)}kg'),
              if (delta != null) ...<Widget>[
                const SizedBox(width: 6),
                _pill(
                    '较上次 ${delta > 0 ? '+' : ''}${delta.toStringAsFixed(1)}kg'),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _pill('理想 ${profile.idealWeight.toStringAsFixed(1)}kg'),
              const SizedBox(width: 6),
              _pill('记录 ${body.length} 次'),
            ],
          ),
        ],
      ),
    );
  }

  // ── 模板 3：饮食明细 ──
  Widget _foodCard() {
    final repo = LocalRepository.I;
    final DateTime today = DateTime.now();
    final foods = repo.foodOf(today);
    final double intake = foods.fold<double>(0, (double a, b) => a + b.calorie);
    final List<DiaryItem> top = <DiaryItem>[...foods]
      ..sort((DiaryItem a, DiaryItem b) => b.calorie.compareTo(a.calorie));
    final List<DiaryItem> shown = top.take(6).toList();

    return _frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _whiteLabel('今天吃了 ${foods.length} 条记录'),
          const SizedBox(height: 4),
          _big(intake.toStringAsFixed(0), 'kcal'),
          const SizedBox(height: 12),
          if (shown.isEmpty)
            const Text(
              '还没有记录',
              style: TextStyle(
                fontFamily: AppTextStyle.fontPrimary,
                fontSize: 11,
                color: Color(0xE6FFFFFF),
              ),
            )
          else
            for (final DiaryItem f in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        f.foodName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTextStyle.fontPrimary,
                          fontSize: 10.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      '${f.gram.toStringAsFixed(0)}g',
                      style: const TextStyle(
                        fontFamily: AppTextStyle.fontPrimary,
                        fontSize: 9,
                        color: Color(0xB3FFFFFF),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${f.calorie.toStringAsFixed(0)} kcal',
                      style: const TextStyle(
                        fontFamily: AppTextStyle.fontPrimary,
                        fontSize: 9.5,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
