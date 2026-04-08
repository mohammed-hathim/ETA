import 'package:flutter/material.dart';
import 'package:eta/utils/constants.dart';

class DeviceToggle extends StatelessWidget {
  final bool isOn;
  final ValueChanged<bool> onChanged;

  const DeviceToggle({
    super.key,
    required this.isOn,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: AppConstants.fastAnimDuration,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : Colors.grey.withAlpha(30),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: (isOn ? AppColors.success : Colors.grey).withAlpha(25),
                ),
                child: Icon(
                  isOn ? Icons.power_rounded : Icons.power_off_rounded,
                  color: isOn ? AppColors.success : Colors.grey,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Device Control',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isOn ? 'Device is ON' : 'Device is OFF',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Transform.scale(
            scale: 0.9,
            child: Switch(
              value: isOn,
              onChanged: onChanged,
              activeColor: AppColors.success,
              activeTrackColor: AppColors.success.withAlpha(80),
              inactiveThumbColor: Colors.grey,
              inactiveTrackColor: Colors.grey.withAlpha(50),
            ),
          ),
        ],
      ),
    );
  }
}
