class CreditLimitRequest {
  final String corpId;
  final double newCreditLimit;
  final String reason;

  CreditLimitRequest({
    required this.corpId,
    required this.newCreditLimit,
    required this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      'newCreditLimit': newCreditLimit,
      'reason': reason,
    };
  }
}
