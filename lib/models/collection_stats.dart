class CollectionStats {
  final int totalCollections;
  final int totalFavorites;
  final Map<String, int> bySourceType;
  final Map<String, int> byContentType;
  final int thisWeek;
  final int thisMonth;
  final int today;

  const CollectionStats({
    required this.totalCollections,
    required this.totalFavorites,
    required this.bySourceType,
    required this.byContentType,
    required this.thisWeek,
    required this.thisMonth,
    required this.today,
  });

  factory CollectionStats.empty() {
    return const CollectionStats(
      totalCollections: 0,
      totalFavorites: 0,
      bySourceType: {},
      byContentType: {},
      thisWeek: 0,
      thisMonth: 0,
      today: 0,
    );
  }
}
