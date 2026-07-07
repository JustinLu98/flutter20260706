import 'package:flutter/material.dart';

class NumPad extends StatelessWidget {
  final Function(String) onKeyPressed;
  final VoidCallback onDeletePressed;
  final VoidCallback onClearPressed;
  final VoidCallback onSubmitPressed;
  final bool submitEnabled;

  const NumPad({
    super.key,
    required this.onKeyPressed,
    required this.onDeletePressed,
    required this.onClearPressed,
    required this.onSubmitPressed,
    this.submitEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRow(['1', '2', '3']),
        const SizedBox(height: 10),
        _buildRow(['4', '5', '6']),
        const SizedBox(height: 10),
        _buildRow(['7', '8', '9']),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildSpecialKey('C', onClearPressed, color: Colors.redAccent.withOpacity(0.15)),
            _buildKeyExpanded('0'),
            _buildSpecialKey('⌫', onDeletePressed, color: Colors.orangeAccent.withOpacity(0.15)),
          ],
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: submitEnabled ? onSubmitPressed : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: submitEnabled
                    ? [const Color(0xFF6366F1), const Color(0xFF8B5CF6)]
                    : [Colors.white10, Colors.white10],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: submitEnabled
                  ? [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : [],
            ),
            alignment: Alignment.center,
            child: Text(
              '確定送出',
              style: TextStyle(
                color: submitEnabled ? Colors.white : Colors.white38,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      children: keys.map((key) => _buildKeyExpanded(key)).toList(),
    );
  }

  Widget _buildKeyExpanded(String value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0),
        child: _KeyButton(
          label: value,
          onTap: () => onKeyPressed(value),
        ),
      ),
    );
  }

  Widget _buildSpecialKey(String label, VoidCallback onTap, {Color? color}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0),
        child: _KeyButton(
          label: label,
          onTap: onTap,
          backgroundColor: color,
          isSpecial: true,
        ),
      ),
    );
  }
}

class _KeyButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final bool isSpecial;

  const _KeyButton({
    required this.label,
    required this.onTap,
    this.backgroundColor,
    this.isSpecial = false,
  });

  @override
  State<_KeyButton> createState() => _KeyButtonState();
}

class _KeyButtonState extends State<_KeyButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) {
          _controller.reverse();
          widget.onTap();
        },
        onTapCancel: () => _controller.reverse(),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: TextStyle(
              color: Colors.white,
              fontSize: widget.isSpecial ? 20 : 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
