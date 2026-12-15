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
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// DRAG HANDLE
                    Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9B76A).withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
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
                        style: GoogleFonts.rajdhani(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          fontSize: 16,
                        ),
                        decoration: InputDecoration(
                          //  counterText: '',
                          isDense: true,
                          hintText: 'Enter Your Name',
                          hintStyle: GoogleFonts.rajdhani(color: Colors.white54, fontSize: 15),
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
                          errorStyle: GoogleFonts.rajdhani(fontSize: 11),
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

                    /// CONTINUE BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: () {
                          playTap();
                          if (formKey.currentState!.validate()) {
                            Navigator.pop(context);
                            onContinue(nameController.text);
                            //     onContinue(nameController.text.trim().toUpperCase());
                          }
                        },
                        child: SizedBox(height: 42,
                          child: CustomPaint(painter: const _GuestContinuePainter(),
                            child: Center(child: Text('CONTINUE', style: GoogleFonts.rajdhani(
                              fontSize: 17, fontWeight: FontWeight.w700,
                              color: const Color(0xFF62C9BC), letterSpacing: 1.2,
                            ))),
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

class _GuestHeadingPainter extends CustomPainter {
  const _GuestHeadingPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final outer = Path()..moveTo(15,1)..lineTo(w-15,1)..lineTo(w-1,h/2)
      ..lineTo(w-15,h-1)..lineTo(15,h-1)..lineTo(1,h/2)..close();
    canvas.drawPath(outer, Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xFF19466B), Color(0xFF061C38)],
    ).createShader(Offset.zero & size));
    final border = Paint()..color = const Color(0xFFD9B76A)
      ..style = PaintingStyle.stroke..strokeWidth = 1.5;
    canvas.drawPath(outer,border);
    final inner = Path()..moveTo(17,5)..lineTo(w-17,5)..lineTo(w-6,h/2)
      ..lineTo(w-17,h-5)..lineTo(17,h-5)..lineTo(6,h/2)..close();
    canvas.drawPath(inner,border..strokeWidth = 0.6);
    for(final x in [24.0,w-24]) {
      final diamond = Path()..moveTo(x,h/2-3)..lineTo(x+3,h/2)
        ..lineTo(x,h/2+3)..lineTo(x-3,h/2)..close();
      canvas.drawPath(diamond,Paint()..color = const Color(0xFFD9B76A));
    }
  }
  @override
  bool shouldRepaint(covariant _GuestHeadingPainter oldDelegate) => false;
}

class _GuestContinuePainter extends CustomPainter {
  const _GuestContinuePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()..moveTo(10,1)..lineTo(w-10,1)..lineTo(w-1,10)
      ..lineTo(w-1,h-10)..lineTo(w-10,h-1)..lineTo(10,h-1)
      ..lineTo(1,h-10)..lineTo(1,10)..close();
    canvas.drawPath(path,Paint()..shader = const LinearGradient(
      begin: Alignment.topLeft,end: Alignment.bottomRight,
      colors: [Color(0xFF123B40),Color(0xFF0C2933)],
    ).createShader(Offset.zero & size));
    canvas.drawPath(path,Paint()..color = const Color(0xFF62C9BC)
      ..style = PaintingStyle.stroke..strokeWidth = 1.2);
    final accent = Paint()..color = const Color(0xFF62C9BC)..strokeWidth = 2;
    canvas.drawLine(const Offset(10,1),const Offset(1,10),accent);
    canvas.drawLine(Offset(w-10,h-1),Offset(w-1,h-10),accent);
  }
  @override
  bool shouldRepaint(covariant _GuestContinuePainter oldDelegate) => false;
}
