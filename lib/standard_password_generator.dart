import 'dart:math';

import 'package:ironkey/password_generator.dart';

class StandardPasswordGenerator implements PasswordGenerator {
  final bool includeUppercase;
  final bool includeLowercase;
  final bool includeNumbers;
  final bool includeSymbols;

// usando required - precisa passar o parâmetro obrigatóriamente 
// desse jeito vai só marcado como true
  StandardPasswordGenerator({
    this.includeUppercase = true,
    this.includeLowercase = true,
    this.includeNumbers = true,
    this.includeSymbols = true,
  });

// implementando o método generate de um jeito especifico 
  @override
  String generate(int length) {
    final buffer = StringBuffer();
    // se falar que coloca um - adicionamos com base no que for adicionado 
    if (includeUppercase) buffer.write('ABCDEFGHIJKLMNOPQRSTUVWXYZ');
    if (includeLowercase) buffer.write('abcdefghijklmnopqrstuvwxyz');
    if (includeNumbers) buffer.write('0123456789');
    if (includeSymbols) buffer.write('!@#\$%&*()_-+=<>?');
    // armazenamos aqui 
    final chars = buffer.toString();
    if (chars.isEmpty) return '';
    final random = Random();
    // mesma regra - lista de um certo tamanho > procurando todos os caracteres de forma aleatória 
    return List.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }
}
