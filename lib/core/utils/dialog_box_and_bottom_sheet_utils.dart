import 'package:flutter/material.dart';
//import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
//import 'dart:math' as Math;
import 'dart:math' as math;
import 'package:hinges_frontend/core/utils/so_loud.dart';

import 'app_images.dart';

void showLoadingDialog(BuildContext context, {String message = "Loading..."}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.7), // 🔥 dark overlay
    builder: (BuildContext context) {
      return PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: _GamingLoader(message),
        ),
      );
    },
  );
}

/// 🔥 MAIN LOADER WIDGET
class _GamingLoader extends StatefulWidget {
  final String? message;
  const _GamingLoader(this.message);

  @override
  State<_GamingLoader> createState() => _GamingLoaderState();
}

class _GamingLoaderState extends State<_GamingLoader>
    with TickerProviderStateMixin {

  late AnimationController _rotation;
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();

    _rotation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _rotation.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 35),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.black.withValues(alpha: 0.6),

          border: Border.all(
            color: Colors.amber.withValues(alpha: 0.6),
            width: 1.5,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.8),
              blurRadius: 40,
            )
          ],
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            /// 🔄 ROTATING RING + LOGO
            SizedBox(
              height: 90,
              width: 90,
              child: Stack(
                alignment: Alignment.center,
                children: [

                  /// ROTATING RING
                  AnimatedBuilder(
                    animation: _rotation,
                    builder: (_, _) {
                      return Transform.rotate(
                        //   angle: _rotation.value * 2 * Math.pi,
                        angle: _rotation.value * 2 * math.pi,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.amber,
                              width: 3,
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  /// INNER PULSE GLOW
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, _) {
                      double scale = 0.9 + (_pulse.value * 0.2);

                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.amber.withValues(alpha: 0.4),
                                blurRadius: 25,
                                spreadRadius: 5,
                              )
                            ],
                          ),
                          child: Image.asset(
                            AppImages.indianBiddingLeague,
                            height: 50,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            /// ⚡ LOADING TEXT (PULSE)
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, _) {
                return Opacity(
                  opacity: 0.6 + (_pulse.value * 0.4),
                  child: Text(
                    "PLEASE WAIT",
                    style: TextStyle(
                      color: Colors.amber.shade300,
                      fontSize: 13,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 10),

            /// MESSAGE
            if(widget.message != null)
              Text(
                widget.message!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),

          ],
        ),
      ),
    );
  }
}

void showMessageDialog({
  required BuildContext context,
  required Icon icon,
  required String title,
  required String message,
  List<Widget>? actionButtons
}) {
  showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.7),
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        child: _GamingMessageDialog(
          icon: icon,
          title: title,
          message: message,
          actionButtons: actionButtons,
        ),
      );
    },
  );
}

/// 🔥 GAMING DIALOG UI
class _GamingMessageDialog extends StatefulWidget {
  final Icon icon;
  final String title;
  final String message;
  final List<Widget>? actionButtons;

  const _GamingMessageDialog({
    required this.icon,
    required this.title,
    required this.message,
    this.actionButtons,
  });

  @override
  State<_GamingMessageDialog> createState() => _GamingMessageDialogState();
}

class _GamingMessageDialogState extends State<_GamingMessageDialog>
    with SingleTickerProviderStateMixin {

  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.black.withValues(alpha: 0.65),

          border: Border.all(
            color: Colors.amber.withValues(alpha: 0.6),
            width: 1.5,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.9),
              blurRadius: 40,
            )
          ],
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            /// 🔥 ICON WITH GLOW
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, _) {
                double scale = 1 + (_pulse.value * 0.1);

                return Transform.scale(
                  scale: scale,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (widget.icon.color ?? Colors.amber)
                              .withValues(alpha: 0.4),
                          blurRadius: 25,
                          spreadRadius: 5,
                        )
                      ],
                    ),
                    child: Icon(
                      widget.icon.icon,
                      size: 32,
                      color: widget.icon.color ?? Colors.amber,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            /// TITLE
            Text(
              widget.title.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.amber.shade300,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),

            const SizedBox(height: 8),
            /// MESSAGE
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 12),

            /// ACTION BUTTONS
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: widget.actionButtons ??
                  [
                    _buildPrimaryButton(context),
                  ],
            ),
          ],
        ),
      ),
    );
  }

  /// 🔘 DEFAULT BUTTON
  Widget _buildPrimaryButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        playTap();
        Navigator.of(context).pop();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            colors: [
              Colors.amber.shade600,
              Colors.amber.shade300,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.amber.withValues(alpha: 0.4),
              blurRadius: 15,
            )
          ],
        ),
        child: const Text(
          "OK",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}


void emailVerificationBottomSheet(BuildContext context, Widget widget){
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    isDismissible: false,
    enableDrag: false,
    builder: (context) {
      return widget;
    },
  );
}

void showGuestNameBottomSheet(BuildContext context, {required Function(String) onContinue}) {
  final TextEditingController nameController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // showModalBottomSheet(
  //  context: context,
  //   isScrollControlled: true,
  //   backgroundColor: Colors.transparent,
  //   builder: (context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    barrierColor: Colors.black.withValues(alpha: 0.80),
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(
      maxWidth: 420,
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: CustomPaint(
          painter: const _GuestPanelPainter(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // W: the header starts at the existing 8px top padding.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(width: 260, height: 34,
                        child: CustomPaint(painter: const _GuestHeadingPainter(),
                          child: Center(child: Text('GUEST LOGIN', style: GoogleFonts.cinzel(
                            fontSize: 17, fontWeight: FontWeight.w800,
                            color: const Color(0xFFF4D58B), letterSpacing: 1,
                          ))),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    /// THEMED INPUT FIELD — black fill, black icon
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF082F5D),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFFD9B76A),
                          width: 1.5,
                        ),
                      ),
                      child: TextFormField(
                        controller: nameController,
                        cursorColor: const Color(0xFFF4D58B),
                        textCapitalization: TextCapitalization.characters,
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          fontSize: 16,
                        ),
                        decoration: InputDecoration(
                          //  counterText: '',
                          isDense: true,
                          hintText: 'Enter Your Name',
                          hintStyle: GoogleFonts.montserrat(color: Colors.white54, fontSize: 15),
                          prefixIcon: const Icon(Icons.person_outline, color: Color(0xFFF4D58B), size: 22),
                          prefixIconColor: const Color(0xFFF4D58B),
                          filled: true,
                          fillColor: Colors.transparent,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: const Color(0xFFF4D58B), width: 1.5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          errorStyle: GoogleFonts.montserrat(fontSize: 11),
                          errorMaxLines: 2,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 12),

                    /// CB1 — compact, content-wrapped CONTINUE button.
                    Center(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          playTap();
                          if (formKey.currentState!.validate()) {
                            Navigator.pop(context);
                            onContinue(nameController.text);
                            //     onContinue(nameController.text.trim().toUpperCase());
                          }
                        },
                        child: CustomPaint(
                          painter: const _GuestContinuePainter(),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 34),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 4,
                              ),
                              child: Align(
                                widthFactor: 1,
                                heightFactor: 1,
                                child: Text(
                                  'CONTINUE',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.oxanium(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF082F5D),
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

void showGameInfoDialog(BuildContext context, {required String message}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "Game Info",
    barrierColor: Colors.black.withValues(alpha: 0.6),
    transitionDuration: const Duration(milliseconds: 250),
    pageBuilder: (context, animation, secondaryAnimation) {
      return Center(
        child: _GameInfoDialog(message: message),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return Transform.scale(
        scale: Curves.easeOutBack.transform(animation.value),
        child: child,
      );
    },
  );
}

class _GameInfoDialog extends StatelessWidget {
  final String message;

  const _GameInfoDialog({required this.message});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            colors: [Color(0xffB71C1C), Color(0xff7F0000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 🔴 Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "INFORMATION",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.close,
                        color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // 🟡 Message Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xffF5E6C8),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.orange.shade700, width: 2),
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 🎯 OK Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffFF1D2B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  "OK",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuestPanelPainter extends CustomPainter {
  const _GuestPanelPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()..moveTo(1,h)..lineTo(1,14)..lineTo(14,1)
      ..lineTo(w-14,1)..lineTo(w-1,14)..lineTo(w-1,h)..close();
    canvas.drawPath(path, Paint()..shader = const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF173B5D), Color(0xFF07182D)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(path, Paint()..color = const Color(0xFFD9B76A)
      ..style = PaintingStyle.stroke..strokeWidth = 1.5);
    final accent = Paint()..color = const Color(0xFFF4D58B)..strokeWidth = 2.5;
    canvas.drawLine(const Offset(1,14), const Offset(14,1), accent);
    canvas.drawLine(Offset(w-14,1), Offset(w-1,14), accent);
  }
  @override
  bool shouldRepaint(covariant _GuestPanelPainter oldDelegate) => false;
}

/// W — the approved HN2 header for Guest Login.
class _GuestHeadingPainter extends CustomPainter {
  static const Color accent = Color(0xFFD9B76A);
  static const Color base = Color(0xFF19466B);
  static const Color dark = Color(0xFF061C38);

  const _GuestHeadingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w < 32 || h < 12) return;

    final notch = (h * .19).clamp(2.0, w * .08).toDouble();
    final step = h * .22;
    final left = 1.0;
    final right = w - 1;
    final top = 1.0;
    final bottom = h - 1;

    final outer = Path()
      ..moveTo(left, top)
      ..lineTo(right, top)
      ..lineTo(right, top + step)
      ..lineTo(right - notch, top + step)
      ..lineTo(right - notch, bottom - step)
      ..lineTo(right, bottom - step)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..lineTo(left, bottom - step)
      ..lineTo(left + notch, bottom - step)
      ..lineTo(left + notch, top + step)
      ..lineTo(left, top + step)
      ..close();

    canvas.drawPath(
      outer,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [base, dark],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      outer,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.miter,
    );

    // HN2's slim upper and lower inset rails.
    final railInset = (h * .50).clamp(5.0, w * .20).toDouble();
    final railY = h * .14;
    final railPaint = Paint()
      ..color = accent.withValues(alpha: .78)
      ..strokeWidth = .65;
    canvas.drawLine(
      Offset(railInset, railY),
      Offset(w - railInset, railY),
      railPaint,
    );
    canvas.drawLine(
      Offset(railInset, h - railY),
      Offset(w - railInset, h - railY),
      railPaint,
    );

    // Matching vertical championship accents.
    final sideX = left + notch + h * .13;
    final sidePaint = Paint()
      ..color = const Color(0xFFF4D58B)
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round;
    for (final x in [sideX, w - sideX]) {
      canvas.drawLine(
        Offset(x, h * .27),
        Offset(x, h * .73),
        sidePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GuestHeadingPainter oldDelegate) => false;
}

/// CB1 — metallic gold, angular-corner action button.
class _GuestContinuePainter extends CustomPainter {
  const _GuestContinuePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w < 2 || h < 2) return;
    final cut = math.min(8.0, math.min(w, h) / 4);

    final path = Path()
      ..moveTo(cut, 1)
      ..lineTo(w - cut, 1)
      ..lineTo(w - 1, cut)
      ..lineTo(w - 1, h - cut)
      ..lineTo(w - cut, h - 1)
      ..lineTo(cut, h - 1)
      ..lineTo(1, h - cut)
      ..lineTo(1, cut)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF4D58B),
            Color(0xFFD6A63F),
            Color(0xFFB1812D),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFE7A3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.bevel,
    );
  }

  @override
  bool shouldRepaint(covariant _GuestContinuePainter oldDelegate) => false;
}
