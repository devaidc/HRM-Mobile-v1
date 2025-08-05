import 'package:flutter/material.dart';
import 'dart:math' as math;

class SlideToCheckWidget extends StatefulWidget {
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;
  final bool isCheckedIn;
  final bool isInZone;
  final bool isTodayComplete;

  const SlideToCheckWidget({
    super.key,
    required this.onCheckIn,
    required this.onCheckOut,
    required this.isCheckedIn,
    required this.isInZone,
    this.isTodayComplete = false,
  });

  @override
  State<SlideToCheckWidget> createState() => _SlideToCheckWidgetState();
}

class _SlideToCheckWidgetState extends State<SlideToCheckWidget>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  double _slideValue = 0.0;
  bool _isSliding = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onSlideUpdate(DragUpdateDetails details) {
    if (!_isSliding) return;

    setState(() {
      _slideValue = math.max(
        0.0,
        math.min(1.0, _slideValue + details.delta.dx / 200),
      );
    });
  }

  void _onSlideEnd(DragEndDetails details) {
    if (!_isSliding) return;

    if (_slideValue > 0.6) {
      // Reduced threshold for easier triggering
      // Complete the slide
      _animationController.forward().then((_) {
        if (widget.isCheckedIn) {
          print('Triggering clock out...');
          widget.onCheckOut();
        } else {
          print('Triggering clock in...');
          widget.onCheckIn();
        }
        _resetSlide();
      });
    } else {
      // Reset the slide
      _resetSlide();
    }
  }

  void _resetSlide() {
    setState(() {
      _slideValue = 0.0;
      _isSliding = false;
    });
    _animationController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = !widget.isTodayComplete; // Disable if today is complete

    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: widget.isTodayComplete ? Colors.blue : (widget.isCheckedIn ? Colors.red : Colors.green),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background text and icon
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 12),
                Text(
                  widget.isTodayComplete
                      ? 'Today Complete'
                      : (widget.isCheckedIn
                          ? 'Swipe to Clock - OUT'
                          : 'Swipe to Clock - IN'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          // Sliding button
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: Matrix4.translationValues(
              _slideValue * (MediaQuery.of(context).size.width - 140),
              0,
              0,
            ),
            child: GestureDetector(
              onPanStart: (_) {
                if (isEnabled) {
                  setState(() {
                    _isSliding = true;
                  });
                }
              },
              onPanUpdate: _onSlideUpdate,
              onPanEnd: _onSlideEnd,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: isEnabled
                      ? (widget.isCheckedIn ? Colors.white : Colors.white)
                      : Colors.grey[400],
                  borderRadius: BorderRadius.circular(35),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  widget.isTodayComplete 
                      ? Icons.check_circle
                      : Icons.schedule,
                  color: widget.isTodayComplete 
                      ? Colors.grey
                      : (widget.isCheckedIn ? Colors.red : Colors.green),
                  size: 50,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
