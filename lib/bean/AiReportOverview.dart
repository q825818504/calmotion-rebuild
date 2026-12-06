import '../local/json_safe.dart';

/// AI 报告概览 —— `bean/AiReportOverview.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class AiReportOverview {
  const AiReportOverview({
    this.reportId = 0,
    this.title = '',
    this.summary = '',
    this.reportTip = '',
    this.aiSummaryReady = false,
    this.createTime = '',
    this.score = 0,
    this.level = 0,
  });

  final int reportId;
  final String title;
  final String summary;
  final String reportTip;
  final bool aiSummaryReady;
  final String createTime;
  final int score;
  final int level;

  static const AiReportOverview empty = AiReportOverview();

  factory AiReportOverview.fromJson(Map<String, dynamic> j) => AiReportOverview(
        reportId: j.intOf('reportId'),
        title: j.strOf('title'),
        summary: j.strOf('summary'),
        reportTip: j.strOf('reportTip'),
        aiSummaryReady: j.boolOf('aiSummaryReady'),
        createTime: j.strOf('createTime'),
        score: j.intOf('score'),
        level: j.intOf('level'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'reportId': reportId,
        'title': title,
        'summary': summary,
        'reportTip': reportTip,
        'aiSummaryReady': aiSummaryReady,
        'createTime': createTime,
        'score': score,
        'level': level,
      };
}
