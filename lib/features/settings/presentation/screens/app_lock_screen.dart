import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/app/router/route_names.dart';
import 'package:memorae/core/constants/app_constants.dart';
import 'package:memorae/core/services/local_auth_service.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/widgets/app_button.dart';

/// Biometric / device credential lock screen shown on launch when enabled.
class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final LocalAuthService _authService = LocalAuthService();
  bool _isAuthenticating = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authenticate();
    });
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;
    setState(() {
      _isAuthenticating = true;
      _statusMessage = null;
    });

    final ok = await _authService.authenticate(
      reason: 'Unlock ${AppConstants.appName} to access your folders',
    );
    if (!mounted) return;

    if (ok) {
      context.go(RouteNames.folders);
      return;
    }

    setState(() {
      _isAuthenticating = false;
      _statusMessage = 'Authentication cancelled. Tap Unlock to try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  border: Border.all(color: AppColors.sageGreen, width: 2),
                ),
                child: const Icon(
                  Icons.lock_outline,
                  size: 40,
                  color: AppColors.warmIvory,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXl),
              Text(
                '${AppConstants.appName} Locked',
                style: AppTextStyles.headingMedium.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              Text(
                _statusMessage ??
                    'Authenticate with biometrics or device lock to continue.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: _statusMessage != null
                      ? AppColors.error
                      : colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              AppButton(
                label: 'Unlock',
                icon: Icons.fingerprint,
                isLoading: _isAuthenticating,
                onPressed: _authenticate,
              ),
              const SizedBox(height: AppDimensions.spacingLg),
            ],
          ),
        ),
      ),
    );
  }
}
