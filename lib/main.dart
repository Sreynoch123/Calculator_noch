import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String userInput = '';
  String answer = '0';

  // Updated buttons list with better + and - positions
  final List<String> buttons = [
    'C', '%', 'DEL', '/',
    '7', '8', '9', 'x',
    '4', '5', '6', '-',
    '1', '2', '3', '+',   // - is here
    '00', '0', '.', '=',   // + is here (different position)
  ];

  bool isOperator(String x) {
    return x == '+' || x == '-' || x == 'x' || x == '/' || x == '%';
  }

  void equalPressed() {
    try {
      String finalInput = userInput
          .replaceAll('x', '*')
          .replaceAll('%', '/100');

      Parser p = Parser();
      Expression exp = p.parse(finalInput);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      setState(() {
        answer = eval.toStringAsFixed(6)
            .replaceAll(RegExp(r'0*$'), '')
            .replaceAll(RegExp(r'\.$'), '');
      });
    } catch (e) {
      setState(() => answer = 'Error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator'),
        backgroundColor: const Color.fromARGB(255, 4, 63, 111),
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // Display Area
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(userInput, style: const TextStyle(fontSize: 24, color: Colors.white70)),
                  const SizedBox(height: 10),
                  Text(
                    answer,
                    style: const TextStyle(
                      fontSize: 48,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Buttons Grid
          Expanded(
            flex: 2,
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: buttons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 1.1,
              ),
              itemBuilder: (context, index) {
                final buttonText = buttons[index];

                // Clear
                if (buttonText == 'C') {
                  return MyButton(
                    buttonText: buttonText,
                    color: Colors.redAccent,
                    textColor: Colors.white,
                    onTap: () => setState(() {
                      userInput = '';
                      answer = '0';
                    }),
                  );
                }

                // Delete
                if (buttonText == 'DEL') {
                  return MyButton(
                    buttonText: buttonText,
                    color: Colors.grey.shade700,
                    textColor: Colors.white,
                    onTap: () => setState(() {
                      if (userInput.isNotEmpty) {
                        userInput = userInput.substring(0, userInput.length - 1);
                      }
                    }),
                  );
                }

                // Equals
                if (buttonText == '=') {
                  return MyButton(
                    buttonText: buttonText,
                    color: Colors.orange,
                    textColor: Colors.white,
                    onTap: equalPressed,
                  );
                }

                // Operators
                if (isOperator(buttonText) || buttonText == '+/-' || buttonText == '%') {
                  return MyButton(
                    buttonText: buttonText,
                    color: Colors.blueGrey,
                    textColor: Colors.white,
                    onTap: () => setState(() => userInput += buttonText),
                  );
                }

                // Numbers & Decimal
                return MyButton(
                  buttonText: buttonText,
                  color: Colors.white,
                  textColor: Colors.black,
                  onTap: () => setState(() => userInput += buttonText),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Button
class MyButton extends StatelessWidget {
  final String buttonText;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const MyButton({
    super.key,
    required this.buttonText,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            color: color,
            child: Center(
              child: Text(
                buttonText,
                style: TextStyle(
                  color: textColor,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}