import 'package:flutter/material.dart';

class AdminGuideCard extends StatefulWidget {
  const AdminGuideCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  State<AdminGuideCard> createState() => _AdminGuideCardState();
}

class _AdminGuideCardState extends State<AdminGuideCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF1B2250);
    const red = Color(0xFFE02B2B);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered ? red : const Color(0xFFE3E5F0),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _isHovered
                      ? const Color(0xFFFDEBEB)
                      : const Color(0xFFEDEFFA),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.icon,
                  size: 18,
                  color: _isHovered ? red : navy,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 9, color: Color(0xFF8A8F9C)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
