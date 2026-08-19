import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:signature/signature.dart';

import '../../../../utils/constants/colors.dart';

class SignatureCanvas extends StatelessWidget {
  final ValueChanged<Uint8List?> onSigned;
  final SignatureController _controller = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black, // Keep black for signature color
  );

  SignatureCanvas({super.key, required this.onSigned});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: 200,
        maxHeight: 200,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.grey[300]!,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Signature(
                  controller: _controller,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                TextButton(
                  onPressed: () => _controller.clear(),
                  style: TextButton.styleFrom(
                    foregroundColor: TColors.primary,
                    textStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  child: const Text('Clear'),
                ),
                TextButton(
                  onPressed: () async {
                    final signature = await _controller.toPngBytes();
                    onSigned(signature);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: TColors.primary,
                    textStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  child: const Text('Save Signature'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}