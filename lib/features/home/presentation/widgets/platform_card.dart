import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mo_tv/features/movies/presentation/pages/platform_movies_screen.dart';
import 'package:mo_tv/core/presentation/widgets/shimmer_loading.dart';
import 'package:mo_tv/features/home/presentation/widgets/platform_item.dart';

class PlatformCard extends StatefulWidget {
  final PlatformItem platform;

  const PlatformCard({super.key, required this.platform});

  @override
  State<PlatformCard> createState() => _PlatformCardState();
}

class _PlatformCardState extends State<PlatformCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
    setState(() {
      _isHovered = true;
    });
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
    setState(() {
      _isHovered = false;
    });
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlatformMoviesScreen(
          platformName: widget.platform.name,
          companyId: widget.platform.companyId,
        ),
      ),
    );
  }

  void _onTapCancel() {
    _controller.reverse();
    setState(() {
      _isHovered = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.platform.name,
      button: true,
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: MouseRegion(
          onEnter: (_) {
            _controller.forward();
            setState(() {
              _isHovered = true;
            });
          },
          onExit: (_) {
            _controller.reverse();
            setState(() {
              _isHovered = false;
            });
          },
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 110,
              height: 60,
              margin: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 8.0,
              ),
              decoration: BoxDecoration(
                color: _isHovered
                    ? const Color(0xFF4D4D4D)
                    : const Color(0xFF616060),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isHovered
                      ? Colors.white.withAlpha(80)
                      : Colors.white.withAlpha(35),
                  width: 1.2,
                ),
                boxShadow: [
                  if (_isHovered)
                    BoxShadow(
                      color: Colors.grey.shade400,
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 10.0,
                  ),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 150),
                    opacity: _isHovered ? 1.0 : 0.8,
                    child: widget.platform.logoUrl.isEmpty
                        ? Text(
                            widget.platform.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          )
                        : CachedNetworkImage(
                            imageUrl: widget.platform.logoUrl,
                            memCacheHeight: 60,
                            fit: BoxFit.contain,
                            color: widget.platform.blendColor,
                            colorBlendMode: widget.platform.blendColor != null
                                ? BlendMode.srcIn
                                : null,
                            placeholder: (context, url) => const ShimmerBlock(
                              width: 80,
                              height: 30,
                              borderRadius: 6,
                            ),
                            errorWidget: (context, url, error) => Text(
                              widget.platform.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
