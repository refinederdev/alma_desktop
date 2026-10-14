import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/config/app_routes.dart';
import '../features/main/presentation/controllers/profile_controller.dart';
import '../features/main/presentation/controllers/update_controller.dart';
import '../features/auth/domain/usecases/change_password_use_case.dart';
import 'desk_shared.dart';

class TravelAccount extends StatefulWidget {
  const TravelAccount({super.key});
  @override
  State<TravelAccount> createState() => _TravelAccountState();
}

class _TravelAccountState extends State<TravelAccount> {
  final passwordForm = GlobalKey<FormState>();
  final current = TextEditingController(),
      password = TextEditingController(),
      confirmation = TextEditingController();
  bool busy = false;
  String? feedback;
  bool success = false;
  Future<void> changePassword() async {
    if (busy || !passwordForm.currentState!.validate()) return;
    setState(() {
      busy = true;
      feedback = null;
    });
    final result = await Get.find<ChangePasswordUseCase>()(
      ChangePasswordParams(
        currentPassword: current.text,
        password: password.text,
        passwordConfirmation: confirmation.text,
      ),
    );
    if (!mounted) return;
    result.fold(
      (failure) {
        success = false;
        feedback = failure.message;
      },
      (message) {
        success = true;
        feedback = message;
        current.clear();
        password.clear();
        confirmation.clear();
      },
    );
    setState(() => busy = false);
  }

  @override
  void dispose() {
    current.dispose();
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GetBuilder<ProfileController>(
    autoRemove: false,
    builder: (c) => DeskPage(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DeskSection(
                  title: deskText(context, 'Your profile', 'ملفك الشخصي'),
                  child: Form(
                    key: c.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: DeskFormField(
                                label: 'first_name'.tr,
                                controller: c.firstNameController,
                                enabled: !c.isSaving,
                                validator: (v) => c.validateRequired(
                                  v,
                                  'first_name_required',
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: DeskFormField(
                                label: 'last_name'.tr,
                                controller: c.lastNameController,
                                enabled: !c.isSaving,
                                validator: (v) =>
                                    c.validateRequired(v, 'last_name_required'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        DeskFormField(
                          label: 'email'.tr,
                          controller: c.emailController,
                          direction: TextDirection.ltr,
                          validator: c.validateEmail,
                          enabled: !c.isSaving,
                        ),
                        const SizedBox(height: 20),
                        DeskFormField(
                          label: 'phone'.tr,
                          controller: c.phoneController,
                          direction: TextDirection.ltr,
                          validator: (v) =>
                              c.validateRequired(v, 'phone_required'),
                          enabled: !c.isSaving,
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 12,
                          children: [
                            AgentButton(
                              label: 'save'.tr,
                              onPressed: c.saveProfile,
                              busy: c.isSaving,
                              busyLabel: 'loading'.tr,
                            ),
                            AgentButton(
                              label: 'cancel'.tr,
                              variant: AgentButtonVariant.secondary,
                              onPressed: c.isSaving ? null : c.resetFormValues,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                DeskSection(
                  title: deskText(context, 'Account security', 'أمان الحساب'),
                  child: Form(
                    key: passwordForm,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (feedback != null) ...[
                          AgentNotice(
                            title: success ? 'success'.tr : 'error'.tr,
                            message: feedback!,
                            tone: success
                                ? AgentTone.positive
                                : AgentTone.danger,
                          ),
                          const SizedBox(height: 20),
                        ],
                        DeskFormField(
                          label: 'current_password'.tr,
                          controller: current,
                          obscure: true,
                          enabled: !busy,
                          validator: (v) => (v?.isNotEmpty ?? false)
                              ? null
                              : 'password_required'.tr,
                        ),
                        const SizedBox(height: 20),
                        DeskFormField(
                          label: 'new_password'.tr,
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
                        const SizedBox(height: 24),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: AgentButton(
                            label: deskText(
                              context,
                              'Change password',
                              'تغيير كلمة المرور',
                            ),
                            onPressed: changePassword,
                            busy: busy,
                            busyLabel: 'loading'.tr,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AgentButton(
                    label: deskText(
                      context,
                      'Connection settings',
                      'إعدادات الاتصال',
                    ),
                    icon: Icons.settings_outlined,
                    variant: AgentButtonVariant.secondary,
                    onPressed: () => Get.toNamed(AppRoutes.serverConfig),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class TravelUpdates extends StatelessWidget {
  const TravelUpdates({super.key});
  @override
  Widget build(BuildContext context) => GetBuilder<UpdateController>(
    autoRemove: false,
    builder: (c) => DeskPage(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: DeskSection(
              title: deskText(
                context,
                'Keep Alma up to date',
                'حافظ على تحديث ألما',
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${deskText(context, 'Installed version', 'الإصدار المثبت')}: ${c.currentVersion}',
                  ),
                  const SizedBox(height: 20),
                  if (c.errorMessage != null) ...[
                    AgentNotice(
                      title: 'error'.tr,
                      message: c.errorMessage!,
                      tone: AgentTone.warning,
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (c.updateInfo != null && c.updateInfo!.hasUpdate) ...[
                    Text(
                      '${deskText(context, 'Available version', 'الإصدار المتاح')}: ${c.updateInfo!.latestVersion}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(c.updateInfo!.releaseNotes),
                    const SizedBox(height: 20),
                    AgentButton(
                      label: deskText(
                        context,
                        'Download update',
                        'تنزيل التحديث',
                      ),
                      onPressed: c.updateNow,
                      busy: c.isDownloading || c.isInstalling,
                      busyLabel: '${(c.downloadProgress * 100).round()}%',
                    ),
                  ] else if (!c.isChecking && c.errorMessage == null)
                    Text(
                      deskText(
                        context,
                        'You have the latest available version.',
                        'لديك أحدث إصدار متاح.',
                      ),
                    ),
                  const SizedBox(height: 24),
                  AgentButton(
                    label: deskText(
                      context,
                      'Check for updates',
                      'البحث عن تحديثات',
                    ),
                    icon: Icons.refresh,
                    variant: AgentButtonVariant.secondary,
                    onPressed: c.isDownloading || c.isInstalling
                        ? null
                        : c.checkForUpdates,
                    busy: c.isChecking,
                    busyLabel: 'loading'.tr,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
