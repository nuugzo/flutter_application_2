import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'dart:math' as math;

void main() {
  runApp(const ScientificCalculatorApp());
}

class ScientificCalculatorApp extends StatelessWidget {
  const ScientificCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Scientific Calculator',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String equation = "0";
  String result = "";
  String expression = "";

  bool _isResultEvaluated = false;

  bool isOperator(String x) {
    return x == '+' || x == '-' || x == '×' || x == '÷' || x == '^';
  }

  void buttonPressed(String buttonText) {
    setState(() {
      if (equation == "Error" || result == "Error") {
        equation = "0";
        result = "";
        _isResultEvaluated = false;
      }

      if (buttonText == "C") {
        equation = "0";
        result = "";
        _isResultEvaluated = false;
      } else if (buttonText == "⌫") {
        _isResultEvaluated = false;
        equation = equation.substring(0, equation.length - 1);
        if (equation.isEmpty) {
          equation = "0";
        }
      } else if (buttonText == "=") {
        _isResultEvaluated = true;
        expression = equation;

        // Sembol Dönüşümleri
        expression = expression.replaceAll('×', '*');
        expression = expression.replaceAll('÷', '/');
        
        // --- LOGARİTMA GÜNCELLEMESİ ---
        // Kullanıcı ekranda "log(x)" görür, kütüphane için bunu "log(10, x)" yapıyoruz.
        expression = expression.replaceAll('log(', 'log(10,');

        // Trigonometrik Derece -> Radyan Dönüşümü
        expression = expression.replaceAllMapped(
            RegExp(r'(sin|cos|tan)\(([^)(]+)\)'),
            (Match m) => '${m[1]}((${m[2]}) * ${math.pi / 180})');

        try {
          Parser p = Parser();
          Expression exp = p.parse(expression);
          ContextModel cm = ContextModel();
          double evalResult = exp.evaluate(EvaluationType.REAL, cm);

          if (evalResult.isInfinite || evalResult.isNaN) {
            equation = "Error";
            result = "";
            return;
          }

          double roundedResult = double.parse(evalResult.toStringAsFixed(10));
          result = roundedResult.toString();

          if (result.endsWith(".0")) {
            result = result.substring(0, result.length - 2);
          }

          equation = result;
          result = "";
        } catch (e) {
          equation = "Error";
          result = "";
        }
      } else {
        if (_isResultEvaluated) {
          if (isOperator(buttonText)) {
            equation = "$equation$buttonText";
          } else {
            equation = buttonText;
          }
          _isResultEvaluated = false;
        } else {
          if (equation == "0") {
            if (buttonText == ".") {
              equation = "0.";
            } else if (isOperator(buttonText)) {
              equation = "0$buttonText"; 
            } else {
              equation = buttonText;
            }
          } else {
            equation = "$equation$buttonText";
          }
        }
      }
    });
  }

  Widget buildButton(String buttonText, Color buttonColor, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            padding: const EdgeInsets.all(18.0),
          ),
          onPressed: () => buttonPressed(buttonText),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              buttonText,
              style: const TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color functionColor = Colors.blueGrey.shade600;
    final Color numberColor = Colors.grey.shade800;
    final Color operatorColor = Colors.orange.shade500;
    final Color actionColorRed = Colors.redAccent.shade400;
    final Color actionColorGreen = Colors.green.shade500;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16.0),
                alignment: Alignment.topLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Scientific Calculator",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              equation,
                              style: const TextStyle(
                                fontSize: 48.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (result.isNotEmpty)
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                result,
                                style: const TextStyle(
                                  fontSize: 32.0,
                                  color: Colors.white54,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Padding(
              padding: const EdgeInsets.all(2.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      buildButton("sin(", functionColor),
                      buildButton("cos(", functionColor),
                      buildButton("tan(", functionColor),
                      // ln yerine log tuşu eklendi
                      buildButton("log(", functionColor),
                    ],
                  ),
                  Row(
                    children: [
                      buildButton("sqrt(", functionColor),
                      buildButton("^", functionColor),
                      buildButton("(", functionColor),
                      buildButton(")", functionColor),
                    ],
                  ),
                  Row(
                    children: [
                      buildButton("7", numberColor),
                      buildButton("8", numberColor),
                      buildButton("9", numberColor),
                      buildButton("÷", operatorColor),
                    ],
                  ),
                  Row(
                    children: [
                      buildButton("4", numberColor),
                      buildButton("5", numberColor),
                      buildButton("6", numberColor),
                      buildButton("×", operatorColor),
                    ],
                  ),
                  Row(
                    children: [
                      buildButton("1", numberColor),
                      buildButton("2", numberColor),
                      buildButton("3", numberColor),
                      buildButton("-", operatorColor),
                    ],
                  ),
                  Row(
                    children: [
                      buildButton("0", numberColor),
                      buildButton(".", numberColor),
                      buildButton("⌫", actionColorRed),
                      buildButton("+", operatorColor),
                    ],
                  ),
                  Row(
                    children: [
                      buildButton("C", actionColorRed, flex: 2),
                      buildButton("=", actionColorGreen, flex: 2),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}