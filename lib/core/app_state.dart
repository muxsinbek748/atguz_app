import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'api_client.dart';
import 'i18n.dart';
import 'season.dart';

/// Ilova holati: server manzili, sessiya, foydalanuvchi va API chaqiruvlari.
class AppState extends ChangeNotifier {
  AppState._();

  static final AppState instance = AppState._();

  final ApiClient api = ApiClient();

  SharedPreferences? _prefs;
  User? user;
  bool darkMode = false;
  AppLang language = AppLang.uz;
  AppSeason season = AppSeason.qish;
  bool ready = false;
  bool busy = false;

  /// Ilova ishlatadigan asosiy server manzili.
  static const String defaultServer = 'https://atguz.up.railway.app';

  /// Bepul rejada maksimal kredit (web `MAX_CREDITS`).
  static const int maxCredits = 30;

  String get serverUrl => api.baseUrl;

  bool get isLoggedIn => user != null;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final savedServer = _prefs!.getString('server_url') ?? '';
    api.baseUrl = _isLocalServer(savedServer) ? defaultServer : savedServer;
    darkMode = _prefs!.getBool('dark_mode') ?? false;
    language = I18n.fromCode(_prefs!.getString('language'));
    I18n.lang = language;
    season = AppSeasonStyle.fromName(_prefs!.getString('season'));

    final rawCookies = _prefs!.getString('session_cookies');
    if (rawCookies != null && rawCookies.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawCookies);
        if (decoded is Map) {
          api.restoreCookies(decoded.map(
            (k, v) => MapEntry('$k', '$v'),
          ));
        }
      } catch (_) {
        // Buzilgan saqlangan sessiya — e'tiborsiz qoldiramiz.
      }
    }

    api.onCookiesChanged = _persistCookies;
    ready = true;
    notifyListeners();

    if (api.cookies.isNotEmpty) {
      try {
        await refreshProfile();
      } catch (_) {
        // Sessiya eskirgan bo'lishi mumkin.
      }
    }
  }

  void _persistCookies() {
    final prefs = _prefs;
    if (prefs == null) {
      return;
    }
    prefs.setString('session_cookies', jsonEncode(api.cookies));
  }

  /// Eski lokal manzillar (localhost, 127.0.0.1, 10.0.2.2) endi ishlatilmaydi.
  static bool _isLocalServer(String url) {
    final value = url.toLowerCase();
    return value.isEmpty ||
        value.contains('localhost') ||
        value.contains('127.0.0.1') ||
        value.contains('10.0.2.2');
  }

  Future<void> setServerUrl(String url) async {
    var clean = url.trim();
    if (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    if (clean.isEmpty) {
      throw ApiException('Server manzili bo\'sh');
    }
    if (!clean.startsWith('http://') && !clean.startsWith('https://')) {
      clean = 'http://$clean';
    }
    api.baseUrl = clean;
    await _prefs?.setString('server_url', clean);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    await _prefs?.setBool('dark_mode', value);
    notifyListeners();
  }

  Future<void> setSeason(AppSeason value) async {
    season = value;
    await _prefs?.setString('season', value.name);
    notifyListeners();
  }

  Future<void> setLanguage(AppLang value) async {
    language = value;
    I18n.lang = value;
    await _prefs?.setString('language', value.name);
    notifyListeners();
  }

  Future<void> login({
    required String login,
    required String password,
    bool byPhone = false,
    bool remember = false,
  }) async {
    final isEmail = !byPhone && login.contains('@');
    final data = await api.post('/api/auth/login', body: {
      if (isEmail) 'email': login.trim() else 'phone': login.trim(),
      'password': password,
      'remember': remember ? '1' : '0',
    });
    user = User.fromJson(Map<String, dynamic>.from(data['user'] as Map));
    _persistCookies();
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String password,
    String email = '',
    String phone = '',
    bool byPhone = false,
  }) async {
    final data = await api.post('/api/auth/register', body: {
      'name': name.trim(),
      if (byPhone) 'phone': phone.trim() else 'email': email.trim(),
      'password': password,
    });
    user = User.fromJson(Map<String, dynamic>.from(data['user'] as Map));
    _persistCookies();
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await api.post('/api/auth/logout');
    } catch (_) {
      // Serverga yetib bormasa ham sessiyani tozalaymiz.
    }
    user = null;
    api.clearCookies();
    _persistCookies();
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    final data = await api.get('/api/user/profile');
    user = User.fromJson(Map<String, dynamic>.from(data['user'] as Map));
    notifyListeners();
  }

  // ---------- Testlar ----------

  Future<List<TestItem>> fetchTests() async {
    final data = await api.get('/api/tests');
    return ((data['tests'] as List?) ?? const [])
        .whereType<Map>()
        .map((t) => TestItem.fromJson(Map<String, dynamic>.from(t)))
        .toList();
  }

  Future<TestItem> fetchTest(int id) async {
    final data = await api.get('/api/tests/$id');
    return TestItem.fromJson(Map<String, dynamic>.from(data['test'] as Map));
  }

  Future<int> createTest(Map<String, dynamic> payload) async {
    final data = await api.post('/api/tests', body: payload);
    return (data['test_id'] as num?)?.toInt() ?? 0;
  }

  Future<Map<String, dynamic>> submitTest(
    int id,
    Map<String, dynamic> userAnswers,
  ) async {
    return api.post('/api/tests/$id/submit', body: {
      'userAnswers': userAnswers,
    });
  }

  Future<void> deleteTest(int id) async {
    await api.delete('/api/tests/$id');
  }

  Future<Map<String, dynamic>> generateTest(Map<String, dynamic> body) {
    return api.post('/generate-test', body: body);
  }

  // ---------- Kreditlar va limitlar ----------

  Future<Map<String, dynamic>> creditsInfo() async {
    final data = await api.get('/api/credits');
    if (user != null) {
      user = User(
        id: user!.id,
        name: user!.name,
        email: user!.email,
        phone: user!.phone,
        plan: (data['plan'] as String?) ?? user!.plan,
        planLabel: user!.planLabel,
        credits: (data['credits'] as num?)?.toInt() ?? user!.credits,
        avatarUrl: user!.avatarUrl,
        notifEmail: user!.notifEmail,
        notifTest: user!.notifTest,
        notifNews: user!.notifNews,
      );
      notifyListeners();
    }
    return data;
  }

  Future<Map<String, dynamic>> dailyLimit() => api.get('/api/daily-limit');

  Future<void> useCredit() async {
    final data = await api.post('/api/credits/use');
    final left = (data['credits'] as num?)?.toInt();
    if (left != null && user != null && left < user!.credits) {
      await refreshProfile();
    }
  }

  Future<void> incrementDailyTests() async {
    await api.post('/api/daily-limit/increment');
  }

  Future<void> switchPlan(String plan) async {
    final data = await api.post('/api/plan/switch', body: {'plan': plan});
    if (user != null) {
      user = User(
        id: user!.id,
        name: user!.name,
        email: user!.email,
        phone: user!.phone,
        plan: (data['plan'] as String?) ?? plan,
        planLabel: (data['label'] as String?) ?? user!.planLabel,
        credits: user!.credits,
        avatarUrl: user!.avatarUrl,
        notifEmail: user!.notifEmail,
        notifTest: user!.notifTest,
        notifNews: user!.notifNews,
      );
      notifyListeners();
    }
  }

  // ---------- Bildirishnomalar ----------

  Future<List<AppNotification>> fetchNotifications() async {
    final data = await api.get('/api/notifications');
    return ((data['notifications'] as List?) ?? const [])
        .whereType<Map>()
        .map((n) => AppNotification.fromJson(Map<String, dynamic>.from(n)))
        .toList();
  }

  Future<void> markNotificationsRead() async {
    await api.post('/api/notifications/read-all');
  }

  Future<void> addNotification(String title, String message, {String icon = 'fa-solid fa-bell'}) async {
    try {
      await api.post('/api/notifications', body: {
        'title': title,
        'message': message,
        'icon': icon,
      });
    } catch (_) {
      // Bildirishnoma yuborilmasa, test natijasi baribir saqlangan.
    }
  }

  // ---------- Reyting ----------

  Future<Map<String, dynamic>> leaderboard() => api.get('/api/leaderboard');

  // ---------- Sinf ----------

  Future<SchoolClass?> myClass() async {
    final data = await api.get('/api/classes/mine');
    final cls = data['class'];
    if (cls is! Map) {
      return null;
    }
    return SchoolClass.fromJson(Map<String, dynamic>.from(cls));
  }

  Future<List<Assignment>> assignments() async {
    final data = await api.get('/api/classes/assignments');
    return ((data['assignments'] as List?) ?? const [])
        .whereType<Map>()
        .map((a) => Assignment.fromJson(Map<String, dynamic>.from(a)))
        .toList();
  }

  Future<int> openAssignment(int assignmentId) async {
    final data = await api.post('/api/classes/assignments/$assignmentId/open');
    return (data['testId'] as num?)?.toInt() ?? 0;
  }

  Future<Map<String, dynamic>> classRating() async {
    return api.get('/api/classes/rating');
  }

  Future<List<ChatMessage>> chatMessages({
    int? classId,
    int since = 0,
  }) async {
    final data = await api.get(
      '/api/classes/chat',
      query: {
        'class_id': ?classId,
        if (since > 0) 'since': since,
      },
    );
    return ((data['messages'] as List?) ?? const [])
        .whereType<Map>()
        .map((m) => ChatMessage.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<void> sendChat(String message, {int? classId}) async {
    await api.post('/api/classes/chat', body: {
      'message': message,
      'class_id': ?classId,
    });
  }

  // ---------- Profil ----------

  Future<void> updateProfile(Map<String, dynamic> fields) async {
    await api.post('/api/user/profile', body: fields);
    await refreshProfile();
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await api.post('/api/user/password', body: {
      'old_password': oldPassword,
      'new_password': newPassword,
      'confirm_password': confirmPassword,
    });
  }

  Future<void> uploadAvatar(List<int> bytes, String filename) async {
    await api.postMultipart(
      '/api/avatar',
      field: 'avatar',
      bytes: Uint8List.fromList(bytes),
      filename: filename,
    );
    await refreshProfile();
  }

  Future<void> deleteAvatar() async {
    await api.delete('/api/avatar');
    await refreshProfile();
  }

  /// Testni PDF/DOCX sifatida yuklab olish.
  Future<({Uint8List bytes, String? filename})> exportTest(
    int id,
    String format,
  ) =>
      api.download('/export/$id/$format');

  Future<String?> generateImage({
    required String subject,
    required int index,
    required int total,
  }) async {
    final data = await api.post('/generate-image', body: {
      'subject': subject,
      'index': index,
      'total': total,
    });
    return data['image'] as String?;
  }

  Future<Map<String, dynamic>> imageLimit() => api.get('/api/tests/image-limit');

  Future<void> deleteAccount() async {
    await api.delete('/api/user/delete');
    user = null;
    api.clearCookies();
    _persistCookies();
    notifyListeners();
  }
}

/// Widget daraxtida `AppState` ni olish uchun qulay usul.
AppState get appState => AppState.instance;

/// `AppState` o'zgarganda qayta chiziladigan widget.
class StateBuilder extends StatelessWidget {
  const StateBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, AppState state) builder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => builder(context, appState),
    );
  }
}
