import 'package:flutter/material.dart';

class OptionButton extends StatelessWidget {
  final String option;
  final int index;
  final bool isSelected;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback onTap;
  
  const OptionButton({
    Key? key,
    required this.option,
    required this.index,
    required this.isSelected,
    this.isCorrect = false,
    this.isWrong = false,
    required this.onTap,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    Color? backgroundColor;
    Color? borderColor;
    IconData? icon;
    
    if (isCorrect) {
      backgroundColor = Colors.green.shade100;
      borderColor = Colors.green;
      icon = Icons.check_circle;
    } else if (isWrong) {
      backgroundColor = Colors.red.shade100;
      borderColor = Colors.red;
      icon = Icons.cancel;
    } else if (isSelected) {
      backgroundColor = Colors.blue.shade50;
      borderColor = Colors.blue;
    }
    
    return InkWell(
      onTap: isCorrect || isWrong ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(
            color: borderColor ?? Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: borderColor ?? Colors.grey.shade400,
                  width: 2,
                ),
                color: (isSelected || isCorrect || isWrong)
                    ? (borderColor ?? Colors.transparent)
                    : Colors.transparent,
              ),
              child: Center(
                child: icon != null
                    ? Icon(icon, size: 20, color: Colors.white)
                    : (isSelected || isCorrect || isWrong)
                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                        : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                option,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
