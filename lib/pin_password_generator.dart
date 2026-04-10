
import 'package:ironkey/password_generator.dart';

import 'dart:math';

class PinPasswordGenerator implements PasswordGenerator {
  @override //obrigatório 
  String generate(int lenght) {
    const digits = '0123456789';

    final random = Random();

    return List.generate(
      lenght,
       (_) => digits[random.nextInt(digits.length)],
       ).join();
  }
}