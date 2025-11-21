import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'staggered_animation.dart';

class CelebrityAvatar extends StatelessWidget {
  final String imageUrl;
  final String name;
  final double size;
  final bool showShimmer;

  const CelebrityAvatar({
    super.key,
    required this.imageUrl,
    required this.name,
    this.size = 60,
    this.showShimmer = false,
  });

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 2).toUpperCase();
  }

  Color _getColorFromName(String name) {
    final colors = [
      AppTheme.primaryColor,
      AppTheme.secondaryColor,
      AppTheme.accentColor,
      AppTheme.successColor,
      AppTheme.warningColor,
    ];
    final index = name.hashCode.abs() % colors.length;
    return colors[index];
  }

  @override
  Widget build(BuildContext context) {
    final isNetworkImage = imageUrl.startsWith('http://') || imageUrl.startsWith('https://');
    final isAssetImage = imageUrl.startsWith('assets/') || imageUrl.contains('alarm_app/assets/');
    final color = _getColorFromName(name);

    Widget avatarContent;

    if (isNetworkImage) {
      // Используем сетевое изображение
      avatarContent = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size / 4),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size / 4),
          child: Image.network(
            imageUrl,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildPlaceholder(color),
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return _buildPlaceholder(color);
            },
          ),
        ),
      );
    } else if (isAssetImage) {
      // Используем локальное изображение из assets
      final assetPath = imageUrl.replaceFirst('alarm_app/', '');
      avatarContent = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size / 4),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size / 4),
          child: Image.asset(
            assetPath,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildPlaceholder(color),
          ),
        ),
      );
    } else {
      // Используем заглушку с градиентом
      avatarContent = _buildPlaceholder(color);
    }

    if (showShimmer) {
      return ShimmerWidget(
        baseColor: color.withOpacity(0.3),
        highlightColor: color.withOpacity(0.6),
        child: avatarContent,
      );
    }

    return avatarContent;
  }

  Widget _buildPlaceholder(Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size / 4),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color,
            color.withOpacity(0.7),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          _getInitials(name),
          style: TextStyle(
            fontSize: size / 2.5,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
