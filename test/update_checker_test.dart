import 'package:calmotion/update/update_checker.dart';
import 'package:flutter_test/flutter_test.dart';

/// 远程更新的纯逻辑（版本比较不依赖网络）。
void main() {
  group('版本比较', () {
    test('相同版本返回 0', () {
      expect(UpdateChecker.compareVersions('1.1.0', '1.1.0'), 0);
      expect(UpdateChecker.compareVersions('v1.1.0', '1.1.0'), 0);
    });

    test('新版大于旧版', () {
      expect(UpdateChecker.compareVersions('1.2.0', '1.1.0'), greaterThan(0));
      expect(UpdateChecker.compareVersions('2.0.0', '1.9.9'), greaterThan(0));
      expect(UpdateChecker.compareVersions('1.1.1', '1.1.0'), greaterThan(0));
    });

    test('旧版小于新版', () {
      expect(UpdateChecker.compareVersions('1.0.9', '1.1.0'), lessThan(0));
    });

    test('v 前缀与大小写不影响比较', () {
      expect(UpdateChecker.compareVersions('V1.1.0', 'v1.0.0'), greaterThan(0));
    });

    test('位数不一致时补 0', () {
      expect(UpdateChecker.compareVersions('1.1', '1.1.0'), 0);
      expect(UpdateChecker.compareVersions('1.1.1', '1.1'), greaterThan(0));
    });

    test('构建号（+N）不参与比较', () {
      expect(UpdateChecker.compareVersions('1.1.0+5', '1.1.0+9'), 0);
    });

    test('预发布版小于正式版', () {
      expect(UpdateChecker.compareVersions('1.1.0-beta', '1.1.0'),
          lessThan(0));
    });

    test('两位数版本号不会被字典序误判', () {
      // 字符串比较会把 "1.10.0" 判成小于 "1.9.0"
      expect(UpdateChecker.compareVersions('1.10.0', '1.9.0'),
          greaterThan(0));
      expect(UpdateChecker.compareVersions('1.2.10', '1.2.9'),
          greaterThan(0));
    });
  });

  group('默认更新源', () {
    test('指向本仓库', () {
      expect(UpdateChecker.defaultRepo, contains('/'));
      expect(UpdateChecker.defaultRepo.split('/').length, 2);
    });
  });
}
