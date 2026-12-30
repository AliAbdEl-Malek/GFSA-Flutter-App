class GfsaExemptionSubmitResult {
  final int? createdId;
  final String? errorMessage;

  const GfsaExemptionSubmitResult({
    this.createdId,
    this.errorMessage,
  });

  bool get isSuccess => createdId != null && createdId! > 0;

  @override
  String toString() {
    if (isSuccess) {
      return 'GfsaExemptionSubmitResult(createdId: $createdId)';
    }
    return 'GfsaExemptionSubmitResult(errorMessage: $errorMessage)';
  }
}