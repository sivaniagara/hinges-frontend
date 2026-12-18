import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/http_service_impl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../utils/login_urls.dart';

class TermsText extends StatelessWidget {
  const TermsText({super.key});

  Future<void> _openUrl(String path) async {
    try {
      final String fullUrl;

      if (path.startsWith('http://') ||
          path.startsWith('https://')) {
        fullUrl = path;
      } else {
        final String baseUrl =
        HttpServiceImpl.ipAddress.endsWith('/')
            ? HttpServiceImpl.ipAddress.substring(
          0,
          HttpServiceImpl.ipAddress.length - 1,
        )
            : HttpServiceImpl.ipAddress;

        final String formattedPath =
        path.startsWith('/') ? path : '/$path';

        fullUrl = '$baseUrl$formattedPath';
      }

      final Uri uri = Uri.parse(fullUrl);

      if (!await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      )) {
        debugPrint('Could not launch $fullUrl');
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final normalStyle = GoogleFonts.rajdhani(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: const Color(0xFFE1E7EF),
      letterSpacing: 0.3,
    );

    final linkStyle = normalStyle.copyWith(
      color: AppTheme.borderGold,
      decoration: TextDecoration.underline,
      decorationColor: AppTheme.borderGold,
    );

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: RichText(
            textAlign: TextAlign.center,
            maxLines: 1,
            softWrap: false,
            text: TextSpan(
              style: normalStyle,
              children: [
                const TextSpan(
                  text: 'By continuing, you agree to our ',
                ),

                // TERMS OF SERVICE
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: GestureDetector(
                    onTap: () {
                      _openUrl(
                        LoginUrls.termsAndConditions,
                      );
                    },
                    child: Text(
                      'Terms of Service',
                      style: linkStyle,
                    ),
                  ),
                ),

                const TextSpan(text: ' & '),

                // PRIVACY POLICY
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: GestureDetector(
                    onTap: () {
                      _openUrl(LoginUrls.privacyPolicy);
                    },
                    child: Text(
                      'Privacy Policy',
                      style: linkStyle,
                    ),
                  ),
                ),

                const TextSpan(text: '.'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}