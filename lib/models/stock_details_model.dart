class StockDetailsModel {
  final Map<String, String> keyStats;
  final Map<String, String> companyInfo;
  final String description;

  StockDetailsModel({
    required this.keyStats,
    required this.companyInfo,
    required this.description,
  });

  factory StockDetailsModel.empty() {
    return StockDetailsModel(
      keyStats: {},
      companyInfo: {},
      description: '',
    );
  }
}
