import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF9F0A),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF101014),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  String _expression = '';
  double? _storedValue;
  _Operator? _pendingOperator;
  bool _startNewNumber = false;

  void _onKeyPressed(String label) {
    switch (label) {
      case 'AC':
        _clear();
        return;
      case 'DEL':
        _delete();
        return;
      case '±':
        _toggleSign();
        return;
      case '.':
        _inputDecimal();
        return;
      case '=':
        _evaluate();
        return;
      case '+':
        _selectOperator(_Operator.add);
        return;
      case '−':
        _selectOperator(_Operator.subtract);
        return;
      case '×':
        _selectOperator(_Operator.multiply);
        return;
      case '÷':
        _selectOperator(_Operator.divide);
        return;
      default:
        _inputDigit(label);
    }
  }

  void _inputDigit(String digit) {
    setState(() {
      if (_display == 'Error') {
        _resetValues();
      }

      if (_startNewNumber) {
        _display = digit;
        _startNewNumber = false;
        return;
      }

      final digitCount = _display.replaceAll(RegExp(r'[-.]'), '').length;
      if (digitCount >= 12) {
        return;
      }

      if (_display == '0') {
        _display = digit;
      } else if (_display == '-0') {
        _display = '-$digit';
      } else {
        _display += digit;
      }
    });
  }

  void _inputDecimal() {
    setState(() {
      if (_display == 'Error') {
        _resetValues();
      }

      if (_startNewNumber) {
        _display = '0.';
        _startNewNumber = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _selectOperator(_Operator operator) {
    if (_display == 'Error') {
      return;
    }

    setState(() {
      if (_pendingOperator != null && !_startNewNumber) {
        final result = _calculate(
          _storedValue!,
          double.parse(_display),
          _pendingOperator!,
        );
        if (result == null) {
          _showError();
          return;
        }
        _display = _format(result);
        _storedValue = result;
      } else if (_pendingOperator == null) {
        _storedValue = double.parse(_display);
      }

      _pendingOperator = operator;
      _expression = '${_format(_storedValue!)} ${operator.symbol}';
      _startNewNumber = true;
    });
  }

  void _evaluate() {
    if (_display == 'Error' || _pendingOperator == null) {
      return;
    }

    setState(() {
      final left = _storedValue!;
      final right = _startNewNumber ? left : double.parse(_display);
      final operator = _pendingOperator!;
      final result = _calculate(left, right, operator);

      if (result == null) {
        _showError();
        return;
      }

      _expression = '${_format(left)} ${operator.symbol} ${_format(right)} =';
      _display = _format(result);
      _storedValue = null;
      _pendingOperator = null;
      _startNewNumber = true;
    });
  }

  void _delete() {
    setState(() {
      if (_display == 'Error') {
        _resetValues();
        return;
      }

      if (_startNewNumber) {
        _display = '0';
        _startNewNumber = false;
      } else if (_display.length <= 1 ||
          (_display.length == 2 && _display.startsWith('-'))) {
        _display = '0';
      } else {
        _display = _display.substring(0, _display.length - 1);
      }
    });
  }

  void _toggleSign() {
    if (_display == 'Error') {
      return;
    }

    setState(() {
      if (_startNewNumber) {
        _display = '-0';
        _startNewNumber = false;
      } else if (_display != '0' && _display != '0.') {
        _display = _display.startsWith('-')
            ? _display.substring(1)
            : '-$_display';
      }
    });
  }

  void _clear() {
    setState(_resetValues);
  }

  void _resetValues() {
    _display = '0';
    _expression = '';
    _storedValue = null;
    _pendingOperator = null;
    _startNewNumber = false;
  }

  void _showError() {
    _display = 'Error';
    _expression = '';
    _storedValue = null;
    _pendingOperator = null;
    _startNewNumber = true;
  }

  double? _calculate(double left, double right, _Operator operator) {
    final result = switch (operator) {
      _Operator.add => left + right,
      _Operator.subtract => left - right,
      _Operator.multiply => left * right,
      _Operator.divide => right == 0 ? double.nan : left / right,
    };
    return result.isFinite ? result : null;
  }

  String _format(double value) {
    if (value == 0) {
      return '0';
    }

    final formatted = value.toStringAsPrecision(12);
    if (formatted.contains('e')) {
      return formatted;
    }
    if (!formatted.contains('.')) {
      return formatted;
    }
    return formatted
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'CALCULATOR',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white54,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.calculate_outlined,
                    color: Color(0xFFFF9F0A),
                  ),
                ],
              ),
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Text(
                        _expression,
                        maxLines: 1,
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FittedBox(
                        alignment: Alignment.centerRight,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _display,
                          key: const Key('calculator-display'),
                          style: const TextStyle(
                            fontSize: 72,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    _buildKeyRow(const [
                      _KeySpec('AC', tone: _KeyTone.utility),
                      _KeySpec('DEL', tone: _KeyTone.utility),
                      _KeySpec('±', tone: _KeyTone.utility),
                      _KeySpec('÷', tone: _KeyTone.operator),
                    ]),
                    const SizedBox(height: 10),
                    _buildKeyRow(const [
                      _KeySpec('7'),
                      _KeySpec('8'),
                      _KeySpec('9'),
                      _KeySpec('×', tone: _KeyTone.operator),
                    ]),
                    const SizedBox(height: 10),
                    _buildKeyRow(const [
                      _KeySpec('4'),
                      _KeySpec('5'),
                      _KeySpec('6'),
                      _KeySpec('−', tone: _KeyTone.operator),
                    ]),
                    const SizedBox(height: 10),
                    _buildKeyRow(const [
                      _KeySpec('1'),
                      _KeySpec('2'),
                      _KeySpec('3'),
                      _KeySpec('+', tone: _KeyTone.operator),
                    ]),
                    const SizedBox(height: 10),
                    _buildKeyRow(const [
                      _KeySpec('0', wide: true),
                      _KeySpec('.'),
                      _KeySpec('=', tone: _KeyTone.operator),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeyRow(List<_KeySpec> keys) {
    return Expanded(
      child: Row(
        children: [
          for (var index = 0; index < keys.length; index++) ...[
            if (index > 0) const SizedBox(width: 10),
            Expanded(
              flex: keys[index].wide ? 2 : 1,
              child: _buildKey(keys[index]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKey(_KeySpec key) {
    final backgroundColor = switch (key.tone) {
      _KeyTone.number => const Color(0xFF2B2B32),
      _KeyTone.utility => const Color(0xFF45454D),
      _KeyTone.operator => const Color(0xFFFF9F0A),
    };
    final foregroundColor = key.tone == _KeyTone.operator
        ? Colors.black
        : Colors.white;

    return SizedBox.expand(
      child: FilledButton(
        onPressed: () => _onKeyPressed(key.label),
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          padding: EdgeInsets.zero,
          shape: key.wide
              ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(40))
              : const CircleBorder(),
        ),
        child: Text(
          key.label,
          style: TextStyle(
            fontSize: key.label.length > 2 ? 18 : 26,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

enum _Operator {
  add('+'),
  subtract('−'),
  multiply('×'),
  divide('÷');

  const _Operator(this.symbol);

  final String symbol;
}

enum _KeyTone { number, utility, operator }

class _KeySpec {
  const _KeySpec(this.label, {this.tone = _KeyTone.number, this.wide = false});

  final String label;
  final _KeyTone tone;
  final bool wide;
}
