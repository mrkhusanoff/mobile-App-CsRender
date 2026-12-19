import 'match.dart';

/// Where the home screen gets its matches.
///
/// The real implementation calls `GET /api/matches` with the bearer token from
/// the mobile sign-in flow. Until that backend work is connected, the app uses
/// [SampleMatchSource], which only shows example data.
abstract class MatchSource {
  Future<List<Match>> fetchMatches();
}

class SampleMatchSource implements MatchSource {
  const SampleMatchSource();

  @override
  Future<List<Match>> fetchMatches() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return [
      Match(
        id: '1',
        map: 'Mirage',
        date: DateTime(2026, 12, 10, 21, 30),
        score: '13 : 9',
        result: 'WIN',
        kills: 21,
        deaths: 14,
        assists: 4,
        statsReady: true,
      ),
      Match(
        id: '2',
        map: 'Inferno',
        date: DateTime(2026, 12, 10, 19, 5),
        score: '7 : 13',
        result: 'LOSS',
        kills: 12,
        deaths: 16,
        assists: 2,
        statsReady: true,
      ),
      Match(
        id: '3',
        map: 'Ancient',
        date: DateTime(2026, 12, 9, 22, 0),
        score: '13 : 13',
        result: 'DRAW',
      ),
    ];
  }
}
