import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../components/agent_controls.dart';
import '../components/agent_customer.dart';
import '../components/agent_feedback.dart';
import '../components/aviation_motion.dart';
import '../foundation/agent_palette.dart';
import '../foundation/agent_theme.dart';
import '../foundation/agent_tokens.g.dart';
import '../foundation/agent_typography.dart';
import 'catalog_strings.dart';
import 'aviation_dashboard.dart';
import 'aviation_preview_pages.dart';

enum CatalogPage {
  dashboard,
  patterns,
  deals,
  calls,
  foundation,
  typography,
  components,
  states,
}

/// Standalone preview. Does not initialize production repositories or services.
class AgentCatalogApp extends StatefulWidget {
  const AgentCatalogApp({
    super.key,
    this.initialLocale = const Locale('en'),
    this.initialBrightness = Brightness.light,
    this.initialPage = CatalogPage.dashboard,
  });
  final Locale initialLocale;
  final Brightness initialBrightness;
  final CatalogPage initialPage;

  @override
  State<AgentCatalogApp> createState() => _AgentCatalogAppState();
}

class _AgentCatalogAppState extends State<AgentCatalogApp> {
  late Locale locale = widget.initialLocale;
  late Brightness brightness = widget.initialBrightness;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ALMA Travel Desk Preview',
    debugShowCheckedModeBanner: false,
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('ar')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AgentTheme.build(brightness: brightness, locale: locale),
    home: AgentCatalog(
      initialPage: widget.initialPage,
      arabic: locale.languageCode == 'ar',
      onLanguage: () => setState(
        () => locale = Locale(locale.languageCode == 'ar' ? 'en' : 'ar'),
      ),
      onTheme: () => setState(
        () => brightness = brightness == Brightness.light
            ? Brightness.dark
            : Brightness.light,
      ),
    ),
  );
}

class AgentCatalog extends StatefulWidget {
  const AgentCatalog({
    super.key,
    required this.arabic,
    required this.onLanguage,
    required this.onTheme,
    this.initialPage = CatalogPage.dashboard,
  });
  final bool arabic;
  final VoidCallback onLanguage;
  final VoidCallback onTheme;
  final CatalogPage initialPage;

  @override
  State<AgentCatalog> createState() => _AgentCatalogState();
}

class _AgentCatalogState extends State<AgentCatalog> {
  late CatalogPage page = widget.initialPage;
  int selected = 0;
  String search = '';
  final drafts = List.generate(3, (_) => TextEditingController());
  final sentMessages = <int, List<String>>{};
  String tr(String key) =>
      (widget.arabic ? catalogArabic : catalogEnglish)[key]!;

  static const people = ['nadia', 'omar', 'sara'];
  static const subjects = ['dubai', 'cairo', 'hotel'];
  static const snippets = ['nadiaPreview', 'omarPreview', 'saraPreview'];
  static const initials = ['NA', 'OH', 'SM'];
  static const arabicInitials = ['ن', 'ع', 'س'];
  static const pageIcons = [
    Icons.space_dashboard_outlined,
    Icons.forum_outlined,
    Icons.work_outline_rounded,
    Icons.call_outlined,
    Icons.grid_view_outlined,
    Icons.text_fields,
    Icons.tune_outlined,
    Icons.info_outline,
  ];

  @override
  void dispose() {
    for (final controller in drafts) {
      controller.dispose();
    }
    super.dispose();
  }

  void previewAction() => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(tr('sampleAction'))));

  void showCustomer() => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      child: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AgentSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ...customerContent(),
                const SizedBox(height: AgentSpace.xl),
                AgentButton(
                  label: tr('close'),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.agentPalette;
    final type = Theme.of(context).textTheme;
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: AgentSize.navigation,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [p.shellStart, p.shellEnd],
              ),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: p.brandIcon,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Image.asset(
                            aircraftAsset,
                            cacheWidth: 160,
                            excludeFromSemantics: true,
                          ),
                        ),
                        Text(
                          'ALMA',
                          style: type.titleLarge!.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AgentSpace.xs),
                        Text(
                          tr('agency'),
                          style: type.bodySmall!.copyWith(color: p.shellMuted),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AgentSpace.md,
                      ),
                      children: [
                        for (final item in CatalogPage.values) ...[
                          if (item == CatalogPage.foundation)
                            Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                12,
                                24,
                                12,
                                12,
                              ),
                              child: Text(
                                tr('designLibrary'),
                                style: type.bodySmall!.copyWith(
                                  color: p.shellMuted,
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AgentSpace.xs,
                            ),
                            child: Semantics(
                              selected: item == page,
                              child: TextButton(
                                key: ValueKey('page-${item.name}'),
                                style:
                                    TextButton.styleFrom(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      foregroundColor: item == page
                                          ? p.onPrimary
                                          : p.shellText,
                                      backgroundColor: item == page
                                          ? p.primary
                                          : Colors.transparent,
                                      minimumSize: const Size(0, 48),
                                    ).copyWith(
                                      side: WidgetStateProperty.resolveWith(
                                        (states) => BorderSide(
                                          color:
                                              states.contains(
                                                WidgetState.focused,
                                              )
                                              ? (item == page
                                                    ? p.onPrimary
                                                    : Colors.white)
                                              : Colors.transparent,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                onPressed: () => setState(() => page = item),
                                child: Row(
                                  children: [
                                    Icon(pageIcons[item.index], size: 18),
                                    const SizedBox(width: AgentSpace.sm),
                                    Expanded(child: Text(tr(item.name))),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AgentSpace.xl),
                    child: Text(
                      tr('version'),
                      style: type.bodySmall!.copyWith(color: p.shellMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(bottom: BorderSide(color: p.border)),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AgentSpace.xl,
                    vertical: AgentSpace.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr(page.name), style: type.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              tr('dateLabel'),
                              style: type.bodySmall!.copyWith(
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AgentStatusBadge(
                        label: tr('preview'),
                        tone: AgentTone.info,
                      ),
                      const SizedBox(width: AgentSpace.lg),
                      AgentButton(
                        key: const ValueKey('language-toggle'),
                        label: tr(widget.arabic ? 'english' : 'arabic'),
                        onPressed: widget.onLanguage,
                        variant: AgentButtonVariant.quiet,
                      ),
                      const SizedBox(width: AgentSpace.sm),
                      IconButton(
                        key: const ValueKey('theme-toggle'),
                        tooltip: tr(
                          Theme.of(context).brightness == Brightness.light
                              ? 'dark'
                              : 'light',
                        ),
                        onPressed: widget.onTheme,
                        icon: Icon(
                          Theme.of(context).brightness == Brightness.light
                              ? Icons.dark_mode_outlined
                              : Icons.light_mode_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: FlightTransition(
                    pageKey: page,
                    child: SingleChildScrollView(
                      key: ValueKey('scroll-${page.name}'),
                      padding: const EdgeInsets.all(AgentSpace.xl),
                      child: switch (page) {
                        CatalogPage.dashboard => AviationDashboard(
                          tr: tr,
                          onOpenInquiries: () =>
                              setState(() => page = CatalogPage.patterns),
                          onOpenCalls: () =>
                              setState(() => page = CatalogPage.calls),
                          onInquiry: (index) => setState(() {
                            selected = index;
                            page = CatalogPage.patterns;
                          }),
                        ),
                        CatalogPage.deals => DealPreview(
                          tr: tr,
                          arabic: widget.arabic,
                          onInquiry: (index) => setState(() {
                            selected = index;
                            page = CatalogPage.patterns;
                          }),
                        ),
                        CatalogPage.calls => CallPreview(
                          tr: tr,
                          arabic: widget.arabic,
                        ),
                        CatalogPage.patterns => patterns(),
                        CatalogPage.foundation => foundation(),
                        CatalogPage.typography => typography(),
                        CatalogPage.components => components(),
                        CatalogPage.states => states(),
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget heading(String title, String description) => Padding(
    padding: const EdgeInsets.only(bottom: AgentSpace.xl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: AgentSpace.sm),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: context.agentPalette.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );

  Widget patterns() {
    final p = context.agentPalette;
    final showContext =
        MediaQuery.sizeOf(context).width >= AgentSize.contextBreakpoint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading(tr('intro'), tr('subtitle')),
        ClipRRect(
          borderRadius: BorderRadius.circular(AgentRadius.panel),
          child: Container(
            height: 580,
            decoration: BoxDecoration(
              color: p.surface,
              border: Border.all(color: p.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: AgentSize.inquiryPane,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AgentSpace.lg),
                        child: AgentTextField(
                          label: tr('search'),
                          hint: tr('searchHint'),
                          icon: Icons.search,
                          onChanged: (value) => setState(() => search = value),
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AgentSpace.sm,
                          ),
                          children: [
                            for (var i = 0; i < people.length; i++)
                              if ('${tr(people[i])} ${tr(subjects[i])}'
                                  .toLowerCase()
                                  .contains(search.toLowerCase()))
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AgentSpace.sm,
                                  ),
                                  child: AgentInquiryRow(
                                    key: ValueKey('inquiry-$i'),
                                    name: tr(people[i]),
                                    initials: widget.arabic
                                        ? arabicInitials[i]
                                        : initials[i],
                                    title: tr(subjects[i]),
                                    preview: tr(snippets[i]),
                                    time: '10:4${i + 1}',
                                    statusLabel: tr(i == 1 ? 'won' : 'open'),
                                    tone: i == 1
                                        ? AgentTone.positive
                                        : AgentTone.neutral,
                                    selected: selected == i,
                                    onPressed: () =>
                                        setState(() => selected = i),
                                  ),
                                ),
                            if (!List.generate(
                              people.length,
                              (i) => '${tr(people[i])} ${tr(subjects[i])}',
                            ).any(
                              (value) => value.toLowerCase().contains(
                                search.toLowerCase(),
                              ),
                            ))
                              Padding(
                                padding: const EdgeInsets.all(AgentSpace.lg),
                                child: Text(tr('emptyTitle')),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                VerticalDivider(color: p.border),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AgentSpace.lg),
                        child: Row(
                          children: [
                            AgentAvatar(
                              initials: widget.arabic
                                  ? arabicInitials[selected]
                                  : initials[selected],
                            ),
                            const SizedBox(width: AgentSpace.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tr(people[selected]),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  Text(
                                    tr('agency'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .copyWith(color: p.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: tr('call'),
                              icon: const Icon(Icons.call_outlined),
                              onPressed: previewAction,
                            ),
                            if (!showContext)
                              IconButton(
                                tooltip: tr('details'),
                                icon: const Icon(Icons.contact_page_outlined),
                                onPressed: showCustomer,
                              ),
                          ],
                        ),
                      ),
                      const Divider(),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.all(AgentSpace.lg),
                          children: [
                            AgentMessageBubble(
                              body: tr(
                                selected == 0 ? 'incoming' : snippets[selected],
                              ),
                              timeLabel: '10:41',
                            ),
                            const SizedBox(height: AgentSpace.lg),
                            AgentMessageBubble(
                              body: tr('outgoing'),
                              timeLabel: '10:42',
                              outgoing: true,
                            ),
                            for (final body
                                in sentMessages[selected] ?? <String>[]) ...[
                              const SizedBox(height: AgentSpace.lg),
                              AgentMessageBubble(
                                body: body,
                                timeLabel: tr('sent'),
                                outgoing: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.all(AgentSpace.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            AgentTextField(
                              key: ValueKey('draft-$selected'),
                              label: tr('reply'),
                              hint: tr('replyHint'),
                              controller: drafts[selected],
                              maxLines: 2,
                              onChanged: (_) => setState(() {}),
                            ),
                            const SizedBox(height: AgentSpace.md),
                            AgentButton(
                              key: const ValueKey('send-preview-reply'),
                              label: tr('send'),
                              icon: Icons.send_outlined,
                              onPressed: drafts[selected].text.trim().isEmpty
                                  ? null
                                  : () => setState(() {
                                      sentMessages
                                          .putIfAbsent(selected, () => [])
                                          .add(drafts[selected].text.trim());
                                      drafts[selected].clear();
                                    }),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (showContext) ...[
                  VerticalDivider(color: p.border),
                  SizedBox(
                    width: 260,
                    child: ListView(
                      padding: const EdgeInsets.all(AgentSpace.lg),
                      children: customerContent(),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AgentSpace.lg),
        Wrap(
          spacing: AgentSpace.sm,
          runSpacing: AgentSpace.sm,
          children: [
            AgentStatusBadge(label: tr('open')),
            AgentStatusBadge(label: tr('won'), tone: AgentTone.positive),
            AgentStatusBadge(label: tr('lost'), tone: AgentTone.danger),
            AgentStatusBadge(label: tr('pending'), tone: AgentTone.warning),
          ],
        ),
      ],
    );
  }

  List<Widget> customerContent() {
    final type = Theme.of(context).textTheme;
    final p = context.agentPalette;
    Widget value(String label, String text) => Padding(
      padding: const EdgeInsets.only(top: AgentSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: type.bodySmall!.copyWith(color: p.textSecondary)),
          const SizedBox(height: AgentSpace.xs),
          Text(text, style: type.bodyMedium),
        ],
      ),
    );
    return [
      Text(tr('customer'), style: type.titleMedium),
      value(tr('owner'), tr('agent')),
      value(tr('account'), tr('agency')),
      const SizedBox(height: AgentSpace.xl),
      const Divider(),
      value(tr('notes'), tr('noteBody')),
      const SizedBox(height: AgentSpace.xl),
      const Divider(),
      value(tr('payments'), tr('paid')),
      const SizedBox(height: AgentSpace.sm),
      Directionality(
        textDirection: TextDirection.ltr,
        child: Text('0.00', style: AgentTypography.numeric(type.titleLarge!)),
      ),
      const SizedBox(height: AgentSpace.sm),
      AgentStatusBadge(label: '${tr('pendingCount')}: 0'),
      const SizedBox(height: AgentSpace.xl),
      AgentButton(
        label: tr('transfer'),
        onPressed: previewAction,
        variant: AgentButtonVariant.secondary,
      ),
    ];
  }

  Widget foundation() {
    final p = context.agentPalette;
    final colors = <String, Color>{
      'canvas': p.canvas,
      'surface': p.surface,
      'text': p.text,
      'secondaryText': p.textSecondary,
      'primary': p.primary,
      'border': p.controlBorder,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading(tr('colorTitle'), tr('tokenNote')),
        AgentPanel(
          child: Column(
            children: [
              for (final entry in colors.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AgentSpace.md),
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 44,
                        decoration: BoxDecoration(
                          color: entry.value,
                          border: Border.all(color: p.controlBorder),
                          borderRadius: BorderRadius.circular(
                            AgentRadius.control,
                          ),
                        ),
                      ),
                      const SizedBox(width: AgentSpace.lg),
                      Expanded(child: Text(tr(entry.key))),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '#${entry.value.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                          style: AgentTypography.numeric(
                            Theme.of(context).textTheme.bodyMedium!,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AgentSpace.xl),
        Wrap(
          spacing: AgentSpace.xl,
          runSpacing: AgentSpace.lg,
          children: [
            for (final space in [4, 8, 12, 16, 24, 32, 48])
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: space.toDouble(),
                    height: 32,
                    color: p.primary,
                  ),
                  const SizedBox(height: AgentSpace.sm),
                  Text('$space'),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget typography() {
    final type = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading(tr('typeTitle'), tr('fontNote')),
        AgentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('inquiries'), style: type.displaySmall),
              const SizedBox(height: AgentSpace.xl),
              Text(tr('dubai'), style: type.headlineMedium),
              const SizedBox(height: AgentSpace.xl),
              Text(tr('customer'), style: type.titleLarge),
              const SizedBox(height: AgentSpace.xl),
              Text(tr('typeBody'), style: type.bodyMedium),
              const SizedBox(height: AgentSpace.xl),
              Text(tr('typeLabel'), style: type.labelLarge),
              const SizedBox(height: AgentSpace.xl),
              Text(tr('typeCaption'), style: type.bodySmall),
              const SizedBox(height: AgentSpace.xl),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '1,250.00    10:42    +249 912 345 678',
                  style: AgentTypography.numeric(type.titleMedium!),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget components() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      heading(tr('buttonTitle'), tr('tokenNote')),
      AgentPanel(
        child: Wrap(
          spacing: AgentSpace.md,
          runSpacing: AgentSpace.md,
          children: [
            AgentButton(label: tr('save'), onPressed: previewAction),
            AgentButton(
              label: tr('cancel'),
              onPressed: previewAction,
              variant: AgentButtonVariant.secondary,
            ),
            AgentButton(
              label: tr('call'),
              onPressed: previewAction,
              icon: Icons.call_outlined,
              variant: AgentButtonVariant.quiet,
            ),
            AgentButton(
              label: tr('hangup'),
              onPressed: previewAction,
              variant: AgentButtonVariant.danger,
            ),
            AgentButton(
              label: tr('save'),
              busyLabel: tr('saving'),
              busy: true,
              onPressed: previewAction,
            ),
            AgentButton(label: tr('disabled'), onPressed: null),
          ],
        ),
      ),
      const SizedBox(height: AgentSpace.xl),
      AgentPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('fieldTitle'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AgentSpace.lg),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: AgentTextField(label: tr('email'), hint: tr('emailHint')),
            ),
            const SizedBox(height: AgentSpace.lg),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: AgentTextField(
                label: tr('email'),
                hint: tr('emailHint'),
                error: tr('emailError'),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AgentSpace.xl),
      AgentPanel(
        child: Wrap(
          spacing: AgentSpace.md,
          runSpacing: AgentSpace.md,
          children: [
            AgentStatusBadge(label: tr('open')),
            AgentStatusBadge(label: tr('won'), tone: AgentTone.positive),
            AgentStatusBadge(label: tr('lost'), tone: AgentTone.danger),
            AgentStatusBadge(label: tr('pending'), tone: AgentTone.warning),
          ],
        ),
      ),
    ],
  );

  Widget states() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      heading(tr('states'), tr('statusTitle')),
      AgentNotice(
        title: tr('offlineTitle'),
        message: tr('offlineBody'),
        tone: AgentTone.warning,
        actionLabel: tr('retry'),
        onAction: previewAction,
      ),
      const SizedBox(height: AgentSpace.lg),
      AgentNotice(
        title: tr('errorTitle'),
        message: tr('errorBody'),
        tone: AgentTone.danger,
        actionLabel: tr('send'),
        onAction: previewAction,
      ),
      const SizedBox(height: AgentSpace.lg),
      AgentNotice(
        title: tr('successTitle'),
        message: tr('successBody'),
        tone: AgentTone.positive,
      ),
      const SizedBox(height: AgentSpace.lg),
      AgentNotice(
        title: tr('emptyTitle'),
        message: tr('emptyBody'),
        tone: AgentTone.neutral,
        actionLabel: tr('clearSearch'),
        onAction: previewAction,
      ),
    ],
  );
}
