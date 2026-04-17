import 'package:flutter/material.dart';

class OptionItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  OptionItem({required this.icon, required this.title, required this.onTap});
}

class ListOptionItems extends StatelessWidget {
  final List<OptionItem> options;

  const ListOptionItems({super.key, required this.options});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF2196F3);
    const backgroundColor = Colors.white;
    const textColor = Color(0xAE002AFF);

    return GridView.builder(
      padding: const .all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1,
      ),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];

        return InkWell(
          onTap: option.onTap,
          borderRadius: .circular(20.0),
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: .circular(20.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: .center,
              crossAxisAlignment: .center,
              children: [
                Icon(option.icon, size: 56.0, color: primaryColor),
                const SizedBox(height: 8.0),
                Text(
                  option.title,
                  textAlign: .center,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: .bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
