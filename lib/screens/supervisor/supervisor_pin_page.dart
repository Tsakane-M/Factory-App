import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/api_responses.dart';
import '../../router/app_router.dart';
import '../../services/supervisor_service.dart';

@RoutePage()
class SupervisorPinPage extends StatefulWidget {
  const SupervisorPinPage({super.key});

  @override
  State<SupervisorPinPage> createState() => _SupervisorPinPageState();
}

class _SupervisorPinPageState extends State<SupervisorPinPage> {
  String _input = '';
  bool _isVerifying = false;
  String? _errorMessage;

  bool _isConfigured = true;
  bool _isCheckingConfiguration = true;

  @override
  void initState() {
    super.initState();
    _checkConfiguration();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    if (_isCheckingConfiguration) {
      return Scaffold(
        backgroundColor: colorScheme.surfaceContainerHighest,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle: true,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final String titleText = _isConfigured
        ? 'Supervisor Access'
        : 'Set supervisor PIN';
    final String headlineText = _isConfigured
        ? 'Enter Supervisor PIN'
        : 'Create a 4-digit Supervisor PIN';
    final String subtitleText = _isConfigured
        ? 'Only supervisors can view the report screen.'
        : 'This PIN will be used to open the supervisor view on all devices.';

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerHighest,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: Text(titleText),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  const SizedBox(height: 16),
                  Text(
                    headlineText,
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitleText,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(4, (int index) {
                      final bool filled = index < _input.length;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: filled
                              ? colorScheme.primary
                              : colorScheme.outlineVariant,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  if (_isVerifying)
                    const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else if (_errorMessage != null && _errorMessage!.isNotEmpty)
                    Text(
                      _errorMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    )
                  else
                    const SizedBox(height: 24),
                ],
              ),
              Column(
                children: <Widget>[
                  _buildKeypadRow(<String>['1', '2', '3']),
                  const SizedBox(height: 12),
                  _buildKeypadRow(<String>['4', '5', '6']),
                  const SizedBox(height: 12),
                  _buildKeypadRow(<String>['7', '8', '9']),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      _buildEmptyKey(),
                      const SizedBox(width: 24),
                      _buildDigitKey('0'),
                      const SizedBox(width: 24),
                      _buildBackspaceKey(),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeypadRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: digits
          .map<Widget>(
            (String digit) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _buildDigitKey(digit),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDigitKey(String digit) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return SizedBox(
      width: 70,
      height: 70,
      child: TextButton(
        style: TextButton.styleFrom(
          shape: const CircleBorder(),
          backgroundColor: colorScheme.surface,
        ),
        onPressed: _isVerifying ? null : () => _onDigitPressed(digit),
        child: Text(digit, style: theme.textTheme.titleLarge),
      ),
    );
  }

  Widget _buildBackspaceKey() {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 70,
      height: 70,
      child: IconButton(
        onPressed: _isVerifying ? null : _onBackspacePressed,
        icon: Icon(Icons.backspace, color: colorScheme.onSurfaceVariant),
      ),
    );
  }

  Widget _buildEmptyKey() {
    return const SizedBox(width: 70, height: 70);
  }

  void _onDigitPressed(String digit) {
    if (_input.length >= 4) {
      return;
    }
    setState(() {
      _errorMessage = null;
      _input = '$_input$digit';
    });
    if (_input.length == 4) {
      if (_isConfigured) {
        _verifyPin();
      } else {
        _setPin();
      }
    }
  }

  void _onBackspacePressed() {
    if (_input.isEmpty || _isVerifying) {
      return;
    }
    setState(() {
      _input = _input.substring(0, _input.length - 1);
    });
  }

  Future<void> _verifyPin() async {
    setState(() {
      _isVerifying = true;
    });
    final SupervisorService supervisorService = context
        .read<SupervisorService>();
    final String pin = _input;
    try {
      final VerifyPinResponseDto response = await supervisorService.verifyPin(
        pin,
      );
      final bool isValid = response.valid;
      if (!mounted) {
        return;
      }
      if (isValid) {
        setState(() {
          _isVerifying = false;
          _input = '';
          _errorMessage = null;
        });
        context.router.root.push(const SupervisorRoute());
      } else {
        setState(() {
          _isVerifying = false;
          _input = '';
          _errorMessage = 'Incorrect PIN. Try again.';
        });
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isVerifying = false;
        _input = '';
        _errorMessage = 'Could not verify PIN. Check connection.';
      });
    }
  }

  Future<void> _setPin() async {
    setState(() {
      _isVerifying = true;
    });
    final SupervisorService supervisorService = context
        .read<SupervisorService>();
    final String pin = _input;
    try {
      final bool success = await supervisorService.setPin(pin);
      if (!mounted) {
        return;
      }
      if (success) {
        setState(() {
          _isVerifying = false;
          _input = '';
          _errorMessage = null;
          _isConfigured = true;
        });
        context.router.root.push(const SupervisorRoute());
      } else {
        setState(() {
          _isVerifying = false;
          _input = '';
          _errorMessage = 'Could not set PIN. Try again.';
        });
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isVerifying = false;
        _input = '';
        _errorMessage = 'Could not set PIN. Check connection.';
      });
    }
  }

  Future<void> _checkConfiguration() async {
    final SupervisorService supervisorService = context
        .read<SupervisorService>();
    try {
      final bool configured = await supervisorService.isPinConfigured();
      if (!mounted) {
        return;
      }
      setState(() {
        _isConfigured = configured;
        _isCheckingConfiguration = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isConfigured = true;
        _isCheckingConfiguration = false;
      });
    }
  }
}
