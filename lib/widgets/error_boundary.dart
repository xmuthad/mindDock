import 'package:flutter/material.dart';

class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final VoidCallback? onError;

  const ErrorBoundary({
    super.key,
    required this.child,
    this.onError,
  });

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  bool _hasError = false;
  String? _errorMessage;
  StackTrace? _stackTrace;

  @override
  void initState() {
    super.initState();
    FlutterError.onError = _handleFlutterError;
  }

  @override
  void dispose() {
    FlutterError.onError = null;
    super.dispose();
  }

  void _handleFlutterError(FlutterErrorDetails details) {
    _reportError(details.exceptionAsString(), details.stack);
  }

  void _reportError(String message, StackTrace? stack) {
    if (_hasError) return;

    setState(() {
      _hasError = true;
      _errorMessage = message;
      _stackTrace = stack;
    });

    widget.onError?.call();
  }

  void _resetError() {
    setState(() {
      _hasError = false;
      _errorMessage = null;
      _stackTrace = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return _ErrorDisplay(
        message: _errorMessage ?? 'An unexpected error occurred',
        stackTrace: _stackTrace,
        onReset: _resetError,
      );
    }

    return _ErrorBoundaryBuilder(
      onError: (error, stack) {
        _reportError(error.toString(), stack);
      },
      child: widget.child,
    );
  }
}

class _ErrorBoundaryBuilder extends StatefulWidget {
  final Widget child;
  final void Function(Object error, StackTrace? stack) onError;

  const _ErrorBoundaryBuilder({
    required this.child,
    required this.onError,
  });

  @override
  State<_ErrorBoundaryBuilder> createState() => _ErrorBoundaryBuilderState();
}

class _ErrorBoundaryBuilderState extends State<_ErrorBoundaryBuilder> {
  @override
  Widget build(BuildContext context) {
    try {
      return widget.child;
    } catch (error, stack) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onError(error, stack);
      });
      return const SizedBox.shrink();
    }
  }
}

class _ErrorDisplay extends StatelessWidget {
  final String message;
  final StackTrace? stackTrace;
  final VoidCallback onReset;

  const _ErrorDisplay({
    required this.message,
    this.stackTrace,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Something went wrong',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
                if (stackTrace != null) ...[
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () {
                      _showStackTrace(context);
                    },
                    icon: const Icon(Icons.info_outline),
                    label: const Text('View Details'),
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: onReset,
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showStackTrace(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error Details'),
        content: SingleChildScrollView(
          child: SelectableText(
            stackTrace?.toString() ?? message,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
