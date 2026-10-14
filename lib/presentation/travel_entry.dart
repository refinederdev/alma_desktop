import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/config/app_routes.dart';
import '../features/auth/presentation/controllers/login_controller.dart';
import '../features/auth/domain/usecases/forget_password_use_case.dart';
import '../features/auth/domain/usecases/validate_otp_use_case.dart';
import '../features/auth/domain/usecases/reset_password_use_case.dart';
import '../features/global/presentation/controllers/global_controller.dart';
import '../features/global/presentation/controllers/server_config_controller.dart';
import 'desk_shared.dart';

class TravelSplash extends StatelessWidget {
  const TravelSplash({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.agentPalette.shellStart,
            context.agentPalette.shellEnd,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/alma-full-logo.png',
              width: 230,
              semanticLabel: 'Alma',
            ),
            const SizedBox(height: 28),
            const DeskLoading(),
          ],
        ),
      ),
    ),
  );
}

class TravelLogin extends StatelessWidget {
  const TravelLogin({super.key});
  @override
  Widget build(BuildContext context) => GetBuilder<LoginController>(
    builder: (c) {
      final p = context.agentPalette;
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(48),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 410),
                      child: Form(
                        key: c.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Image.asset(
                                Theme.of(context).brightness == Brightness.light
                                    ? 'assets/images/alma-full-logo-blue.png'
                                    : 'assets/images/alma-full-logo.png',
                                width: 170,
                                height: 50,
                                fit: BoxFit.contain,
                                semanticLabel: 'Alma',
                              ),
                            ),
                            const SizedBox(height: 40),
                            Text(
                              deskText(
                                context,
                                'Welcome to your travel desk',
                                'مرحباً بك في مكتب السفر',
                              ),
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              deskText(
                                context,
                                'Sign in to follow up with customers and keep every journey moving.',
                                'سجّل الدخول لمتابعة العملاء وإدارة رحلاتهم.',
                              ),
                              style: Theme.of(context).textTheme.bodyMedium!
                                  .copyWith(color: p.textSecondary),
                            ),
                            const SizedBox(height: 28),
                            SegmentedButton<bool>(
                              segments: [
                                ButtonSegment(
                                  value: true,
                                  label: Text('email'.tr),
                                  icon: const Icon(Icons.mail_outline),
                                ),
                                ButtonSegment(
                                  value: false,
                                  label: Text('phone'.tr),
                                  icon: const Icon(Icons.phone_outlined),
                                ),
                              ],
                              selected: {c.useEmailLogin},
                              onSelectionChanged: c.isLoading
                                  ? null
                                  : (v) => c.setUseEmailLogin(v.first),
                            ),
                            const SizedBox(height: 24),
                            if (c.useEmailLogin)
                              DeskFormField(
                                label: 'email'.tr,
                                controller: c.emailController,
                                direction: TextDirection.ltr,
                                validator: c.validateEmail,
                                enabled: !c.isLoading,
                              )
                            else
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 90,
                                    child: TextFormField(
                                      initialValue: c.selectedCountryCode,
                                      textDirection: TextDirection.ltr,
                                      enabled: !c.isLoading,
                                      decoration: InputDecoration(
                                        labelText: deskText(
                                          context,
                                          'Code',
                                          'الرمز',
                                        ),
                                      ),
                                      validator: (v) =>
                                          RegExp(
                                            r'^\+\d{1,4}$',
                                          ).hasMatch(v ?? '')
                                          ? null
                                          : '+',
                                      onChanged: c.setCountryCode,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: DeskFormField(
                                      label: 'phone'.tr,
                                      controller: c.phoneController,
                                      direction: TextDirection.ltr,
                                      enabled: !c.isLoading,
                                      validator: (v) =>
                                          RegExp(
                                            r'^\d{6,14}$',
                                          ).hasMatch(v ?? '')
                                          ? null
                                          : 'phone_invalid'.tr,
                                    ),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 20),
                            DeskFormField(
                              label: 'password'.tr,
                              controller: c.passwordController,
                              obscure: !c.isPasswordVisible,
                              validator: c.validatePassword,
                              enabled: !c.isLoading,
                              onSubmitted: (_) => c.login(),
                              suffix: IconButton(
                                tooltip: deskText(
                                  context,
                                  'Show or hide password',
                                  'إظهار أو إخفاء كلمة المرور',
                                ),
                                onPressed: c.togglePasswordVisibility,
                                icon: Icon(
                                  c.isPasswordVisible
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            AgentButton(
                              label: 'login'.tr,
                              onPressed: c.login,
                              busy: c.isLoading,
                              busyLabel: deskText(
                                context,
                                'Signing in…',
                                'جار تسجيل الدخول…',
                              ),
                              icon: Icons.login,
                            ),
                            const SizedBox(height: 12),
                            AgentButton(
                              label: 'forgot_password'.tr,
                              variant: AgentButtonVariant.quiet,
                              onPressed: c.isLoading
                                  ? null
                                  : () => Get.to(() => const TravelRecovery()),
                            ),
                            const SizedBox(height: 28),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                TextButton(
                                  onPressed: () =>
                                      GlobalController.to.changeLocale(
                                        Locale(
                                          GlobalController
                                                      .to
                                                      .currentLocale
                                                      .languageCode ==
                                                  'ar'
                                              ? 'en'
                                              : 'ar',
                                        ),
                                      ),
                                  child: Text(
                                    deskText(context, 'العربية', 'English'),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: c.isLoading
                                      ? null
                                      : () =>
                                            Get.toNamed(AppRoutes.serverConfig),
                                  icon: const Icon(Icons.settings_outlined),
                                  label: Text(
                                    deskText(
                                      context,
                                      'Connection settings',
                                      'إعدادات الاتصال',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [p.heroStart, p.heroEnd],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 280,
                        child: TakeoffAircraft(
                          replayLabel: deskText(
                            context,
                            'Replay takeoff',
                            'إعادة الإقلاع',
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        deskText(
                          context,
                          'Every great journey\nstarts with you.',
                          'كل رحلة رائعة\nتبدأ معك.',
                        ),
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        deskText(
                          context,
                          'Your customers, conversations and deals. Together in one place.',
                          'عملاؤك ومحادثاتك وصفقاتك، في مكان واحد.',
                        ),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class TravelServerSettings extends StatelessWidget {
  const TravelServerSettings({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Get.find<ServerConfigController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          deskText(context, 'Connection settings', 'إعدادات الاتصال'),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Obx(
              () => AgentPanel(
                child: Form(
                  key: c.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        deskText(
                          context,
                          'Connect to your agency',
                          'اتصل بوكالتك',
                        ),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        deskText(
                          context,
                          'Use the server address provided by your agency.',
                          'استخدم عنوان الخادم الذي توفره وكالتك.',
                        ),
                      ),
                      const SizedBox(height: 24),
                      DeskFormField(
                        label: deskText(
                          context,
                          'Server address',
                          'عنوان الخادم',
                        ),
                        controller: c.urlController,
                        direction: TextDirection.ltr,
                        validator: c.validateUrl,
                        enabled: !c.isSaving.value,
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          AgentButton(
                            label: 'save'.tr,
                            onPressed: c.save,
                            busy: c.isSaving.value,
                            busyLabel: 'loading'.tr,
                          ),
                          AgentButton(
                            label: deskText(
                              context,
                              'Restore default',
                              'استعادة الافتراضي',
                            ),
                            variant: AgentButtonVariant.secondary,
                            onPressed: c.isSaving.value
                                ? null
                                : c.resetToDefault,
                          ),
                        ],
                      ),
                    ],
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

class TravelRecovery extends StatefulWidget {
  const TravelRecovery({super.key});
  @override
  State<TravelRecovery> createState() => _TravelRecoveryState();
}

class _TravelRecoveryState extends State<TravelRecovery> {
  final form = GlobalKey<FormState>();
  final phone = TextEditingController();
  final otp = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  int step = 0;
  bool busy = false;
  String? error, resetToken;
  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    if (step == 0) {
      final result = await Get.find<ForgetPasswordUseCase>()(
        ForgetPasswordParams(phone: phone.text.trim()),
      );
      if (!mounted) return;
      result.fold((f) => error = f.message, (_) => step = 1);
    } else if (step == 1) {
      final result = await Get.find<ValidateOtpUseCase>()(
        ValidateOtpParams(phone: phone.text.trim(), otp: otp.text.trim()),
      );
      if (!mounted) return;
      result.fold((f) => error = f.message, (v) {
        resetToken = v.resetToken;
        step = 2;
      });
    } else {
      final result = await Get.find<ResetPasswordUseCase>()(
        ResetPasswordParams(
          resetToken: resetToken!,
          password: password.text,
          passwordConfirmation: confirmation.text,
        ),
      );
      if (!mounted) return;
      final success = result.fold((f) {
        error = f.message;
        return false;
      }, (_) => true);
      if (success) {
        Get.back();
        return;
      }
    }
    setState(() => busy = false);
  }

  @override
  void dispose() {
    phone.dispose();
    otp.dispose();
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(deskText(context, 'Recover your account', 'استعادة حسابك')),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: AgentPanel(
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    deskText(
                      context,
                      [
                        'Enter your phone number',
                        'Enter the verification code',
                        'Choose a new password',
                      ][step],
                      [
                        'أدخل رقم هاتفك',
                        'أدخل رمز التحقق',
                        'اختر كلمة مرور جديدة',
                      ][step],
                    ),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  if (error != null) ...[
                    AgentNotice(
                      title: 'error'.tr,
                      message: error!,
                      tone: AgentTone.danger,
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (step == 0)
                    DeskFormField(
                      label: deskText(
                        context,
                        'Phone with country code',
                        'الهاتف مع رمز البلد',
                      ),
                      controller: phone,
                      direction: TextDirection.ltr,
                      enabled: !busy,
                      hint: '+249…',
                      validator: (v) =>
                          RegExp(r'^\+\d{7,15}$').hasMatch(v ?? '')
                          ? null
                          : 'phone_invalid'.tr,
                    ),
                  if (step == 1)
                    DeskFormField(
                      label: deskText(
                        context,
                        'Six digit code',
                        'رمز من ستة أرقام',
                      ),
                      controller: otp,
                      direction: TextDirection.ltr,
                      enabled: !busy,
                      validator: (v) => RegExp(r'^\d{6}$').hasMatch(v ?? '')
                          ? null
                          : 'otp_invalid'.tr,
                    ),
                  if (step == 2) ...[
                    DeskFormField(
                      label: 'password'.tr,
                      controller: password,
                      obscure: true,
                      enabled: !busy,
                      validator: (v) => (v?.length ?? 0) >= 8
                          ? null
                          : 'password_min_length_8'.tr,
                    ),
                    const SizedBox(height: 20),
                    DeskFormField(
                      label: 'password_confirmation'.tr,
                      controller: confirmation,
                      obscure: true,
                      enabled: !busy,
                      validator: (v) => v == password.text
                          ? null
                          : 'password_confirmation_not_match'.tr,
                    ),
                  ],
                  const SizedBox(height: 24),
                  AgentButton(
                    label: deskText(context, 'Continue', 'متابعة'),
                    onPressed: submit,
                    busy: busy,
                    busyLabel: 'loading'.tr,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
