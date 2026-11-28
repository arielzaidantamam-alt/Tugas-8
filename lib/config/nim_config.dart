const String nimLastThreeDigits = '009';

int get assignedUserId {
  _validateNimSuffix();
  final digits = nimLastThreeDigits.split('');
  final rotatedDigits = '${digits[0]}${digits[2]}${digits[1]}';
  return 1499 + int.parse(rotatedDigits);
}

int get assignedAdminId {
  _validateNimSuffix();
  return 792 + int.parse(nimLastThreeDigits);
}

void _validateNimSuffix() {
  if (!RegExp(r'^\d{3}$').hasMatch(nimLastThreeDigits)) {
    throw StateError('nimLastThreeDigits harus berisi tepat tiga angka.');
  }
}
