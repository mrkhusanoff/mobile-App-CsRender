/// Mirrors the `Match` type used by the web app (frontend/src/app/types.ts).
class Match {
  const Match({
    required this.id,
    required this.map,
    required this.date,
    required this.score,
    required this.result,
    this.kills,
    this.deaths,
    this.assists,
    this.statsReady = false,
  });

  final String id;
  final String? map;
  final DateTime date;
  final String score;

  /// `WIN`, `LOSS`, `DRAW` or null while the result is unknown.
  final String? result;
  final int? kills;
  final int? deaths;
  final int? assists;
  final bool statsReady;
}
