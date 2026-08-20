import 'package:flutter/material.dart';

class GlossyButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final List<Color> gradientColors;
  final Color shadowColor;
  final IconData? icon;

  const GlossyButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.gradientColors,
    required this.shadowColor,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(50),
        onTap: isLoading ? null : onPressed,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 16.00),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradientColors,
            ),
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.35),
                blurRadius: 1,
                offset: Offset(0, -1),
              ),
            ],
          ),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 22.00,
                    height: 22.00,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: Colors.white, size: 20.00),
                        SizedBox(width: 8.00),
                      ],
                      Text(
                        label,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.00,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.00,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}