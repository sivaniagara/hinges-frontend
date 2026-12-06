
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:hinges_frontend/core/utils/app_images.dart';
import 'package:hinges_frontend/core/utils/dialog_box_and_bottom_sheet_utils.dart';
import 'package:hinges_frontend/core/utils/so_loud.dart';
import 'package:hinges_frontend/features/login/presentation/widgets/terms_text.dart';

import '../../../../core/theme/app_theme.dart';
import '../bloc/user_auth_bloc.dart';
import '../../../../core/presentation/widgets/long_button.dart';
import '../widgets/mandala_background.dart';
import '../widgets/shared_decorations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoadingDialogOpen = false;

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );
  }

  // SHOW LOADING DIALOG
  void _showAuthLoading(String message) {
    if (!mounted || _isLoadingDialogOpen) return;

    _isLoadingDialogOpen = true;

    showLoadingDialog(
      context,
      message: message,
    );
  }

  // CLOSE LOADING DIALOG
  void _closeAuthLoading() {
    if (!mounted || !_isLoadingDialogOpen) return;

    _isLoadingDialogOpen = false;

    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserAuthBloc, UserAuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          if (state.loading == 'google-signIn') {
            _showAuthLoading(
              'Connecting Google...',
            );
          } else if (state.loading == 'facebook-signIn') {
            _showAuthLoading(
              'Connecting Facebook...',
            );
          } else if (state.loading == 'guest-signIn') {
            _showAuthLoading(
              'Logging in as Guest...',
            );
          }

          return;
        }

        // GOOGLE SIGN-IN CANCELLED
        if (state is EmailSignInState) {
          _closeAuthLoading();
          return;
        }

        // SUCCESSFUL AUTHENTICATION
        if (state is GoogleAuthenticated ||
            state is FacebookAuthenticated ||
            state is GuestAuthenticated) {
          _closeAuthLoading();

          if (!mounted) return;

          context.go('/loading');
          return;
        }

        // AUTHENTICATION ERROR
        if (state is EmailAuthError) {
          _closeAuthLoading();

          if (!mounted) return;

          // Ignore intentional Google Sign-In cancellation.
          if (state.message == 'GOOGLE_SIGN_IN_CANCELLED') {
            return;
          }

          showMessageDialog(
            context: context,
            icon: const Icon(
              Icons.error_outline,
              color: Colors.red,
            ),
            title: 'Error',
            message: state.message,
          );
        }
      },
      child: Scaffold(
        body: MandalaBackground(
          animateContent: false,
          backGroundColor: AppTheme.deepNavy,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenHeight = constraints.maxHeight;

                final scale = (screenHeight / 360)
                    .clamp(0.70, 1.20)
                    .toDouble();

                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: screenHeight,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8 * scale,
                      ),
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceEvenly,
                        children: [
                          // LOGO AND TITLE
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                AppImages.indianBiddingLeague,
                                height: 100 * scale,
                                fit: BoxFit.contain,
                              ),

                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: GoldenTitle(
                                  title: 'INDIAN BIDDING LEAGUE',
                                  fontSize: 28 * scale,
                                ),
                              ),

                              SizedBox(height: 8 * scale),

                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: StarLine(
                                  fontSize: 16 * scale,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 8 * scale),

                          // LOGIN BUTTONS
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // GOOGLE SIGN-IN BUTTON
                              LongButton(
                                title: 'Continue with Google',
                                prefixIcon: FontAwesomeIcons.google,
                                onPressed: () {
                                  if (_isLoadingDialogOpen) return;

                                  playVibrateOnly();

                                  context.read<UserAuthBloc>().add(
                                    GoogleSignInRequested(),
                                  );
                                },
                                outlined: true,
                              ),

                              SizedBox(height: 8 * scale),

                              // GUEST SIGN-IN BUTTON
                              LongButton(
                                title: 'Continue as Guest',
                                prefixIcon: Icons.person_outline,
                                onPressed: () {
                                  if (_isLoadingDialogOpen) return;

                                  playVibrateOnly();

                                  showGuestNameBottomSheet(
                                    context,
                                    onContinue: (name) {
                                      if (!mounted) return;

                                      context
                                          .read<UserAuthBloc>()
                                          .add(
                                        GuestSignInRequested(name),
                                      );
                                    },
                                  );
                                },
                                outlined: true,
                              ),
                            ],
                          ),

                          SizedBox(height: 8 * scale),

                          // TERMS AND PRIVACY POLICY
                          TermsText(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
