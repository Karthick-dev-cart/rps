import 'package:shared_preferences/shared_preferences.dart';

class StatsService {
  StatsService._();
  static final StatsService instance = StatsService._();

  SharedPreferences? _prefs;
  static const _winsKey = 'rps_wins';
  static const _lossesKey = 'rps_losses';
  static const _drawsKey = 'rps_draws';

  Future<void> _ensureLoaded() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<(int wins, int losses, int draws)> getStats() async {
    await _ensureLoaded();
    return (
      _prefs!.getInt(_winsKey) ?? 0,
      _prefs!.getInt(_lossesKey) ?? 0,
      _prefs!.getInt(_drawsKey) ?? 0,
    );
  }

  Future<void> recordWin() => _increment(_winsKey);
  Future<void> recordLoss() => _increment(_lossesKey);
  Future<void> recordDraw() => _increment(_drawsKey);

  Future<void> _increment(String key) async {
    await _ensureLoaded();
    await _prefs!.setInt(key, (_prefs!.getInt(key) ?? 0) + 1);
  }
}
