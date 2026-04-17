import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ironkey/app_theme.dart';
import 'package:ironkey/models/password_complexity.dart';
import 'package:ironkey/password_generator.dart';
import 'package:ironkey/pin_password_generator.dart';
import 'package:ironkey/standard_password_generator.dart';

void main() {
  runApp(IronKeyApp());
}

// configurando o app
class IronKeyApp extends StatelessWidget {
  const IronKeyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      // forçando o tema que será utilizado
      themeMode: ThemeMode.dark,
      title: "IronKey",
      // definir a home
      home: IronKeyScreen(),
    );
  }
}

class IronKeyScreen extends StatefulWidget {
  const IronKeyScreen({super.key});

  @override
  State<IronKeyScreen> createState() => _IronKeyScreenState();
}

class _IronKeyScreenState extends State<IronKeyScreen> {
  // armazenar o valor
  final TextEditingController _passwordController = TextEditingController();

  // variável de controle da opção selecionada
  PasswordType passwordSelectedType = PasswordType.pin;

  // validar se o usuário pode ou não digitar a senha
  bool isEditable = false;

  // criação das variável de controle
  bool includeUppercase = true;
  bool includeLowercase = true;
  bool includeNumbers = false;
  bool includeSymbols = false;
  int passwordLength = 12; // tamanho > vamos controlar o tamanho da senha

  // controlador
  PasswordComplexity selectedComplexity = PasswordComplexity.medium;

  // sempre que formos trabalhar com estado podemos definir 2 variáveis
  // init state - condifuração do estado inicial
  @override
  void initState() {
    // Tcada novo caracter digitado (mudança) - atualizado
    super.initState();
    _passwordController.addListener(() {
      setState(() {});
    });
  }

  // inicializou - finalizamos ele (dar tchau)
  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  // passamos uma string >> Clipboard vai jogar na área de transferência
  // depois joga uma mensagem no rodapé do aplicativo
  void copyPassword(String password) {
    Clipboard.setData(ClipboardData(text: password));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Senha copiada!')));
  }

  // método para gerar senha - criamos 4 variáveis (todas as letras (upper e lower), números e símbolos)
  void generatePassword() {
    late final PasswordGenerator generator;
    switch (passwordSelectedType) {
      case PasswordType.pin:
        generator = PinPasswordGenerator();
        break;
      case PasswordType.standard:
        generator = StandardPasswordGenerator(
          includeLowercase: includeLowercase,
          includeUppercase: includeUppercase,
          includeNumbers: includeNumbers,
          includeSymbols: includeSymbols,
        );
        break;
    }

    // generator tem o tipo do dado
    setState(() {
      _passwordController.text = generator.generate(passwordLength);
    });
  }

  @override
  Widget build(BuildContext context) {
    // criando colorScheme
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // começamos com o Scaffold
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 150,
                          height: 150,
                          child: Image.asset(
                            "assets/images/homem_de_ferro-Rosto.jpg",
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      // para não deixar o texto colado
                      SizedBox(height: 16),

                      Text(
                        "Sua senha segura",
                        textAlign: TextAlign.center,
                        // no máximo 2 linhas (que o texto vai ocupar)
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 24,
                        ),
                      ),
                      SizedBox(height: 16),

                      // colocando caixa de texto para o usuário digitar as informações
                      TextField(
                        enabled: isEditable,
                        // passamos para cada texto que tivermos que coletar
                        controller: _passwordController,
                        // definindo tamanho que queremos da caixa de texto
                        maxLength: 12,
                        decoration: InputDecoration(
                          // decoração q vamos fazer na caixa de texto
                          labelText: "Password",
                          // colocando a borda
                          border: OutlineInputBorder(),
                          // prefixo - antes >> Dentro do text Field - vai aparecer no lado esquerdo do componente
                          // colocando ícone
                          prefix: Icon(Icons.lock),
                          // sufixo - no final > botaão para copiar
                          suffix:
                              _passwordController
                                  .text
                                  .isNotEmpty //se não tiver vazio > deixa o ícone e da para copiar e colar
                              ? IconButton(
                                  onPressed: () {
                                    copyPassword(
                                      _passwordController.text,
                                    ); //incluímos a função aqui
                                  },
                                  icon: Icon(Icons.copy),
                                )
                              : null, // se estiver vazio não fica com nada
                        ),
                      ),
                      Align(
                        alignment: Alignment
                            .centerLeft, // lado esquerdo - centralizado
                        child: Text("Tipo de senha"),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile(
                              value: PasswordType.pin,
                              // qual a variável de controle
                              groupValue: passwordSelectedType,
                              title: Text("Pin"),
                              //retorna um parâmetro para nós
                              onChanged: (value) {
                                // estamos atribuindo e dizendo que muda o estado
                                setState(() {
                                  passwordSelectedType = value!;
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile(
                              value: PasswordType.standard,
                              groupValue: passwordSelectedType,
                              title: Text("Senha Padrão"),
                              onChanged: (value) {
                                setState(() {
                                  passwordSelectedType = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      // outro componente
                      // divisor - tentando usar a cor com base no que o usuário está usando
                      Divider(color: colorScheme.outline),

                      Row(
                        children: [
                          Icon((isEditable ? Icons.lock_open : Icons.lock)),
                          Expanded(child: Text("Permitir editar a senha")),
                          Switch(
                            value: isEditable,
                            onChanged: (value) {
                              setState(() {
                                isEditable = value;
                              });
                            },
                          ),
                        ],
                      ),

                      Divider(color: colorScheme.outline),
                      const SizedBox(height: 20), //espaçamento

                      if (isEditable) ...{
                        const SizedBox(height: 20),
                        DropdownButtonFormField<PasswordComplexity>(
                          value: selectedComplexity,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Complexidade da senha',
                            border: OutlineInputBorder(),
                          ),
                          items: PasswordComplexity.values.map((complexity) {
                            return DropdownMenuItem(
                              value: complexity,
                              child: Text(complexity.title),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedComplexity = value!;
                            });
                          },
                        ),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Tamanho da senha $passwordLength"),
                        ),
                        Slider(
                          value: passwordLength.toDouble(),
                          min: 4,
                          max: 12,
                          onChanged: (value) {
                            setState(() {
                              passwordLength = value.toInt();
                            });
                          },
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                value: includeUppercase,
                                onChanged: (value) {
                                  setState(() {
                                    // includeUppercase = value!;
                                    includeUppercase = value ?? false;
                                  });
                                },
                                title: Text("Maiúsculas"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            ),
                            Expanded(
                              child: CheckboxListTile(
                                value: includeLowercase,
                                onChanged: (value) {
                                  setState(() {
                                    includeLowercase = value ?? false;
                                  });
                                },
                                title: Text("Minúsculas"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                value: includeNumbers,
                                onChanged: (value) {
                                  setState(() {
                                    // includeUppercase = value!;
                                    includeNumbers = value ?? false;
                                  });
                                },
                                title: Text("Números"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            ),
                            Expanded(
                              child: CheckboxListTile(
                                value: includeSymbols,
                                onChanged: (value) {
                                  setState(() {
                                    includeSymbols = value ?? false;
                                  });
                                },
                                title: Text("Símbolos"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            ),
                          ],
                        ),
                      },
                    ],
                  ),
                ),
              ),
              // btão q vai ocupar toda a largura
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: generatePassword,
                  child: Text("Gerar senha"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum PasswordType { pin, standard }
