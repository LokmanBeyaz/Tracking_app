import 'dart:async';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';

class AddProductLabel extends StatelessWidget {
  final String label;
  const AddProductLabel({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }
}

class AddProductSubmitButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onPressed;

  const AddProductSubmitButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4E6AFF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Text(
                    "product.loading_analyze".tr(),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              )
            : Text(
                "product.add_btn".tr(),
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

class AddProductLoadingMessage extends StatefulWidget {
  final bool isLoading;

  const AddProductLoadingMessage({super.key, required this.isLoading});

  @override
  State<AddProductLoadingMessage> createState() =>
      _AddProductLoadingMessageState();
}

class _AddProductLoadingMessageState extends State<AddProductLoadingMessage> {
  int _loadingMsgIndex = 0;
  Timer? _msgTimer;

  static const _loadingMessages = [
    "product.msg_loading_page",
    "product.msg_scanning_price",
    "product.msg_getting_images",
    "product.msg_saving_data",
    "product.msg_wait_time",
    "product.msg_bypass_bot",
    "product.msg_almost_done",
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isLoading) {
      _startTimer();
    }
  }

  @override
  void didUpdateWidget(AddProductLoadingMessage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading && !oldWidget.isLoading) {
      _startTimer();
    } else if (!widget.isLoading && oldWidget.isLoading) {
      _msgTimer?.cancel();
    }
  }

  void _startTimer() {
    _loadingMsgIndex = 0;
    _msgTimer?.cancel();
    _msgTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) {
        setState(() {
          _loadingMsgIndex = (_loadingMsgIndex + 1) % _loadingMessages.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _msgTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isLoading) return const SizedBox.shrink();

    return Column(
      children: [
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: Text(
            _loadingMessages[_loadingMsgIndex].tr(),
            key: ValueKey(_loadingMsgIndex),
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            "product.loading_stay_here".tr(),
            style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[400]),
          ),
        ),
      ],
    );
  }
}
