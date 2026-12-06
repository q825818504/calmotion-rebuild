/// 页面状态 — 对应原工程 `lib/view_model/page_state.dart`。
enum PageStatus {
  idle,
  loading,
  refreshing,
  success,
  empty,
  error,
}

extension PageStatusX on PageStatus {
  bool get isLoading =>
      this == PageStatus.loading || this == PageStatus.refreshing;
  bool get isSuccess => this == PageStatus.success;
  bool get isError => this == PageStatus.error;
  bool get isEmpty => this == PageStatus.empty;
}
