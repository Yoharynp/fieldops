import 'package:flutter/material.dart';
import 'package:field_ops/src/core/theme/app_colors.dart';
import 'package:field_ops/src/core/theme/app_typography.dart';
import 'package:field_ops/src/core/theme/app_dimensions.dart';

class ConnectivityBanner extends StatefulWidget {
  final Widget child;
  final bool isConnected;
  
  const ConnectivityBanner({
    required this.child,
    this.isConnected = true,
    super.key,
  });
  
  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heightAnimation;
  
  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    _heightAnimation = Tween<double>(begin: 0.0, end: 68.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );


    if (!widget.isConnected) {
      _controller.value = 1.0;
    }
  }
  
  @override
  void didUpdateWidget(ConnectivityBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isConnected != oldWidget.isConnected) {
      _handleConnectivityChange(widget.isConnected);
    }
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  void _handleConnectivityChange(bool isConnected) {
    if (!isConnected) {

      _controller.forward();
    } else {

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && widget.isConnected) {
          _controller.reverse();
        }
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {


    
    return Column(
      children: [

        AnimatedBuilder(
          animation: _heightAnimation,
          builder: (context, child) {
            return ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: _heightAnimation.value / 68.0,
                child: Container(
                  height: 68,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.xxl,
                    vertical: 14,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.warningLight,
                    border: Border(
                      left: BorderSide(
                        color: AppColors.warningBorder,
                        width: 4,
                      ),
                      bottom: BorderSide(
                         color: AppColors.warningBorder,
                         width: 1,
                      )
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.warningLight.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.wifi_off_rounded,
                          size: 20,
                          color: AppColors.warning,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.md),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.warningText,
                            ),
                            children: const [
                              TextSpan(
                                text: 'Modo sin conexión. ',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              TextSpan(
                                text: 'Los datos se guardarán localmente.',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        

        Expanded(child: widget.child),
      ],
    );
  }
}
