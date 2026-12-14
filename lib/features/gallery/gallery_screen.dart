import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../widgets/app_page.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  static void _noop() {}

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Component gallery',
      onBack: () => Navigator.of(context).pop(),
      children: [
        _Section('Type', (context) {
          final text = context.wm.text;
          return [
            Text('Display 32 / 40', style: text.display),
            Text('Title 22 / 28', style: text.title),
            Text('Heading 17 / 24', style: text.heading),
            Text('Body 15 / 22', style: text.body),
            Text('Caption 13 / 18', style: text.caption),
          ];
        }),
        _Section(
          'Primary button',
          (_) => const [
            WmButton.primary(label: 'Default', onPressed: _noop),
            WmButton.primary(label: 'Loading', onPressed: _noop, loading: true),
            WmButton.primary(label: 'Disabled', onPressed: null),
          ],
        ),
        _Section(
          'Secondary button',
          (_) => const [
            WmButton.secondary(label: 'Default', onPressed: _noop),
            WmButton.secondary(
              label: 'Loading',
              onPressed: _noop,
              loading: true,
            ),
            WmButton.secondary(label: 'Disabled', onPressed: null),
          ],
        ),
        _Section(
          'Text button',
          (_) => const [
            WmButton.text(label: 'Default', onPressed: _noop),
            WmButton.text(label: 'Disabled', onPressed: null),
          ],
        ),
        _Section(
          'Wallet button',
          (_) => const [
            WmWalletButton(brand: WmWalletBrand.google, onPressed: _noop),
            WmWalletButton(brand: WmWalletBrand.apple, onPressed: _noop),
            WmWalletButton(brand: WmWalletBrand.google, onPressed: null),
          ],
        ),
        _Section(
          'Amount',
          (context) => [
            WmAmount('USD 1,240.50', style: context.wm.text.display),
            WmAmount('USD 1,111.11', style: context.wm.text.display),
            WmAmount(
              'USD ••••••',
              semanticLabel: 'Balance hidden',
              style: context.wm.text.display,
            ),
            WmAmount('+USD 100.00', style: context.wm.text.body),
          ],
        ),
        _Section(
          'Status chip',
          (_) => const [
            Wrap(
              spacing: WmSpace.sm,
              runSpacing: WmSpace.sm,
              children: [
                WmStatusChip(label: 'Pending', tone: WmTone.warning),
                WmStatusChip(label: 'Paid', tone: WmTone.success),
                WmStatusChip(label: 'Active', tone: WmTone.success),
                WmStatusChip(label: 'Failed', tone: WmTone.error),
                WmStatusChip(label: 'Cancelled', tone: WmTone.neutral),
                WmStatusChip(label: 'Current step', tone: WmTone.accent),
                WmStatusChip(
                  label: 'In Google Wallet',
                  tone: WmTone.success,
                  icon: WmIcons.check,
                ),
              ],
            ),
          ],
        ),
        _Section(
          'Card',
          (_) => const [
            WmPaymentCard(
              holder: 'Rudo Moyo',
              number: '•••• •••• •••• 4417',
              expiry: '08/29',
              semanticLabel: 'Sample card, hidden',
            ),
            WmPaymentCard(
              holder: 'Rudo Moyo',
              number: '4000 0000 0000 4417',
              securityCode: '123',
              expiry: '08/29',
              semanticLabel: 'Sample card, details shown',
            ),
          ],
        ),
        _Section(
          'Card tile',
          (_) => const [
            WmCardTile(
              title: 'Wiremit Visa',
              subtitle: '•••• 4417',
              status: WmStatusChip(
                label: 'Not in wallet',
                tone: WmTone.neutral,
              ),
              onTap: _noop,
            ),
            WmCardTile(title: 'Wiremit Visa', subtitle: '•••• 4417'),
          ],
        ),
        _Section(
          'List row',
          (context) => [
            WmListRow(
              title: 'Tariro M.',
              subtitle: 'Today, 08:12',
              leading: const WmAvatar(initials: 'TM'),
              trailing: WmAmount('USD 100.00', style: context.wm.text.body),
            ),
            const WmListRow(
              title: 'Opens something',
              leading: WmIcon(WmIcons.shield),
              showChevron: true,
              onTap: _noop,
            ),
          ],
        ),
        const _Section('Segmented control', _segmented),
        const _Section('Code input', _codeInputs),
        const _Section('Switch and checkbox', _toggles),
        _Section(
          'Document frame',
          (context) => [
            WmDocumentFrame(
              child: Center(
                child: Text('Framing', style: context.wm.text.caption),
              ),
            ),
            WmDocumentFrame(
              captured: true,
              child: Center(
                child: Text('Captured', style: context.wm.text.caption),
              ),
            ),
          ],
        ),
        _Section(
          'Face frame',
          (_) => const [
            Wrap(
              spacing: WmSpace.lg,
              runSpacing: WmSpace.lg,
              children: [
                WmFaceFrame(width: 80, progress: 0, child: SizedBox()),
                WmFaceFrame(width: 80, progress: 0.6, child: SizedBox()),
                WmFaceFrame(
                  width: 80,
                  progress: 0.6,
                  failed: true,
                  child: SizedBox(),
                ),
              ],
            ),
          ],
        ),
        _Section(
          'Shutter button',
          (_) => const [
            Wrap(
              spacing: WmSpace.lg,
              children: [
                WmShutterButton(label: 'Take photo', onPressed: _noop),
                WmShutterButton(label: 'Take photo', onPressed: null),
              ],
            ),
          ],
        ),
        _Section(
          'Step indicator',
          (_) => const [
            WmStepIndicator(step: 1, total: 3, label: 'Identity document'),
            WmStepIndicator(step: 2, total: 3, label: 'Liveness'),
            WmStepIndicator(step: 3, total: 3, label: 'Review'),
          ],
        ),
        _Section(
          'Banner',
          (_) => const [
            WmBanner(
              icon: WmIcons.shield,
              tone: WmTone.neutral,
              message: 'Verify your identity',
              action: WmButton.text(label: 'Start', onPressed: _noop),
            ),
            WmBanner(
              icon: WmIcons.clock,
              tone: WmTone.warning,
              message: 'We are checking your identity',
            ),
            WmBanner(
              icon: WmIcons.alert,
              tone: WmTone.error,
              message: 'Could not refresh',
            ),
          ],
        ),
        _Section(
          'Message',
          (_) => const [
            WmMessage(
              icon: WmIcons.activity,
              title: 'Nothing here yet',
              body: 'Payments show up here.',
            ),
            WmMessage(
              icon: WmIcons.alert,
              tone: WmTone.error,
              title: 'We could not load this',
              body: 'Check your connection.',
              actions: [WmButton.primary(label: 'Try again', onPressed: _noop)],
            ),
          ],
        ),
        _Section(
          'Skeleton',
          (_) => const [
            WmSkeletonGroup(
              label: 'Loading sample',
              child: Row(
                children: [
                  WmSkeleton.circle(),
                  SizedBox(width: WmSpace.md),
                  Expanded(child: WmSkeleton(height: 24)),
                ],
              ),
            ),
          ],
        ),
        _Section(
          'Icons',
          (_) => [
            Wrap(
              spacing: WmSpace.lg,
              runSpacing: WmSpace.lg,
              children: [for (final icon in WmIcons.values) WmIcon(icon)],
            ),
          ],
        ),
      ],
    );
  }

  static List<Widget> _segmented(BuildContext context) => [
    _Stateful(
      'passport',
      (value, set) => WmSegmentedControl(
        semanticLabel: 'Sample document type',
        options: const {
          'passport': 'Passport',
          'id': 'National ID',
          'licence': 'Licence',
        },
        selected: value,
        onChanged: set,
      ),
    ),
  ];

  static List<Widget> _codeInputs(BuildContext context) => [
    _Stateful(
      '481',
      (value, set) =>
          WmCodeInput(label: 'Filling in', value: value, onChanged: set),
    ),
    _Stateful(
      '',
      (value, set) => WmCodeInput(
        label: 'Error',
        value: value,
        onChanged: set,
        error: 'That code is not right. You have 2 tries left.',
      ),
    ),
    WmCodeInput(
      label: 'Disabled',
      value: '481205',
      enabled: false,
      onChanged: (_) {},
    ),
  ];

  static List<Widget> _toggles(BuildContext context) => [
    _Stateful(
      true,
      (value, set) =>
          WmSwitchRow(label: 'Switch', value: value, onChanged: set),
    ),
    const WmSwitchRow(label: 'Switch, disabled', value: true, onChanged: null),
    _Stateful(
      false,
      (value, set) =>
          WmCheckboxRow(label: 'Checkbox', value: value, onChanged: set),
    ),
  ];
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.builder);

  final String title;
  final List<Widget> Function(BuildContext context) builder;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      WmSectionHeader(title: title),
      _Panel(theme: WmTheme.light, name: 'Light', builder: builder),
      const SizedBox(height: WmSpace.sm),
      _Panel(theme: WmTheme.dark, name: 'Dark', builder: builder),
      const SizedBox(height: WmSpace.xl),
    ],
  );
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.theme,
    required this.name,
    required this.builder,
  });

  final ThemeData theme;
  final String name;
  final List<Widget> Function(BuildContext context) builder;

  @override
  Widget build(BuildContext context) => Theme(
    data: theme,
    child: Builder(
      builder: (context) => Semantics(
        container: true,
        explicitChildNodes: true,
        label: name,
        child: Material(
          type: MaterialType.transparency,
          child: WmSurface(
            color: context.wm.colors.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, child) in builder(context).indexed) ...[
                  if (index > 0) const SizedBox(height: WmSpace.md),
                  child,
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Stateful<T> extends StatefulWidget {
  const _Stateful(this.initial, this.builder);

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<_Stateful<T>> createState() => _StatefulState<T>();
}

class _StatefulState<T> extends State<_Stateful<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (value) => setState(() => _value = value));
}
