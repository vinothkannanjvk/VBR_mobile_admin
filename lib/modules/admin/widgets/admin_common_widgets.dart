import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/country_flag.dart';

/// Reusable dark navy gradient card for Admin Panel with subtle electric blue border
class AdminCard extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const AdminCard({
    super.key,
    this.title,
    this.titleWidget,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final effectivePadding =
        (isMobile && padding == const EdgeInsets.all(18)) ? const EdgeInsets.all(12) : padding;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D1E45), Color(0xFF081432)],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: const Color(0xFF1B366B), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppColors.cyanNeon.withOpacity(0.04),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: effectivePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null || titleWidget != null || trailing != null) ...[
            if (isMobile)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (titleWidget != null)
                    titleWidget!
                  else if (title != null)
                    Text(
                      title!,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldText,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ?trailing,
                ],
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (titleWidget != null)
                    Expanded(child: titleWidget!)
                  else if (title != null)
                    Expanded(
                      child: Text(
                        title!,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldText,
                          letterSpacing: 0.3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ?trailing,
                ],
              ),
            SizedBox(height: isMobile ? 10 : 14),
            const Divider(color: Color(0xFF1B325E), height: 1),
            SizedBox(height: isMobile ? 10 : 14),
          ],
          child,
        ],
      ),
    );
  }
}

/// Golden yellow or outline action button for Admin Panel
class AdminButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isSecondary;
  final bool isSmall;
  final double? width;

  const AdminButton({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.isSecondary = false,
    this.isSmall = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final verticalPad = isSmall ? 8.0 : 12.0;
    final horizontalPad = isSmall ? 12.0 : 20.0;
    final fontSize = isSmall ? 12.0 : 13.5;

    Widget btnContent = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: isSmall ? 15 : 17,
              color: isSecondary ? AppColors.goldLight : Colors.black,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: isSecondary ? AppColors.goldLight : Colors.black,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );

    if (isSecondary) {
      return SizedBox(
        width: width,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: verticalPad,
                horizontal: horizontalPad,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF0F234D),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.goldBorder, width: 1.2),
              ),
              child: Center(child: btnContent),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: width,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: verticalPad,
              horizontal: horizontalPad,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD54F), Color(0xFFFFB300), Color(0xFFFFA000)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldPrimary.withOpacity(0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(child: btnContent),
          ),
        ),
      ),
    );
  }
}

/// Country tab/chip selector with flag badge
class AdminCountryChip extends StatelessWidget {
  final String label;
  final CountryType countryType;
  final bool isSelected;
  final VoidCallback onTap;

  const AdminCountryChip({
    super.key,
    required this.label,
    required this.countryType,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF16326E) : const Color(0xFF0A183C),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.goldLight : const Color(0xFF1E3D75),
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.goldPrimary.withOpacity(0.2),
                    blurRadius: 8,
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CountryFlagBadge(
              country: countryType,
              size: 18,
              hasBorder: false,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? Colors.white : const Color(0xFF8CA3C7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Status Pill Badge (Published, Draft, Sent, Active, Scheduled)
class AdminStatusBadge extends StatelessWidget {
  final String status;

  const AdminStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    Color bg;
    Color border;
    Color text;

    if (s == 'published' || s == 'sent' || s == 'active') {
      bg = const Color(0xFF0A301E);
      border = const Color(0xFF00E676);
      text = const Color(0xFF00E676);
    } else if (s == 'draft') {
      bg = const Color(0xFF182A4A);
      border = const Color(0xFF5A79A5);
      text = const Color(0xFF9AB4D8);
    } else if (s == 'scheduled') {
      bg = const Color(0xFF332A08);
      border = const Color(0xFFFFC107);
      text = const Color(0xFFFFD54F);
    } else {
      bg = const Color(0xFF261214);
      border = const Color(0xFFFF5252);
      text = const Color(0xFFFF5252);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        status,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }
}

/// Standardized Input Field for Admin Panel forms
class AdminInputField extends StatelessWidget {
  final String? label;
  final TextEditingController? controller;
  final String? hintText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final int maxLines;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  const AdminInputField({
    super.key,
    this.label,
    this.controller,
    this.hintText,
    this.prefixIcon,
    this.suffix,
    this.maxLines = 1,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFC7D7F0),
            ),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF071430),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF1E3D75), width: 1.1),
          ),
          child: TextFormField(
            controller: controller,
            maxLines: maxLines,
            obscureText: obscureText,
            keyboardType: keyboardType,
            onChanged: onChanged,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.white,
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              hintText: hintText,
              hintStyle: GoogleFonts.poppins(
                fontSize: 12.5,
                color: const Color(0xFF5A729A),
              ),
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon, color: AppColors.goldLight, size: 18)
                  : null,
              suffixIcon: suffix,
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}
