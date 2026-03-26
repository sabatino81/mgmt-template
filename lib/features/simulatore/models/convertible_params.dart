class ConvertibleParams {
  ConvertibleParams({
    this.discountRate = 0.20,
    this.valuationCap = 10000000,
    this.interestRate = 0.06,
    this.maturityMonths = 24,
  });

  factory ConvertibleParams.fromJson(Map<String, dynamic> json) => ConvertibleParams(
    discountRate: (json['discountRate'] as num?)?.toDouble() ?? 0.20,
    valuationCap: (json['valuationCap'] as num?)?.toDouble() ?? 10000000,
    interestRate: (json['interestRate'] as num?)?.toDouble() ?? 0.06,
    maturityMonths: (json['maturityMonths'] as num?)?.toInt() ?? 24,
  );

  double discountRate;
  double valuationCap;
  double interestRate;
  int maturityMonths;

  Map<String, dynamic> toJson() => {
    'discountRate': discountRate,
    'valuationCap': valuationCap,
    'interestRate': interestRate,
    'maturityMonths': maturityMonths,
  };

  /// Calculate conversion shares at a given seed valuation
  double conversionPercentAtSeedValuation(
    double seedPreMoney,
    double noteAmount,
  ) {
    final accruedInterest =
        noteAmount * interestRate * (maturityMonths / 12);
    final totalOwed = noteAmount + accruedInterest;

    // Price with discount
    final discountedPrice = seedPreMoney * (1 - discountRate);
    // Price at cap
    final capPrice = valuationCap.toDouble();
    // Use lower price (better for investor)
    final conversionValuation =
        discountedPrice < capPrice ? discountedPrice : capPrice;

    return totalOwed / (conversionValuation + totalOwed) * 100;
  }
}
