import 'package:flutter/material.dart';
import 'package:constraint_layout/constraint_layout.dart';

// ── Type-safe ids ─────────────────────────────────────────────────────────────
const _header = ConstraintId('header');
const _avatar = ConstraintId('avatar');
const _nameLabel = ConstraintId('nameLabel');
const _roleLabel = ConstraintId('roleLabel');
const _sectionTitle1 = ConstraintId('sectionTitle1');
const _field1Label = ConstraintId('field1Label');
const _field1Value = ConstraintId('field1Value');
const _field2Label = ConstraintId('field2Label');
const _field2Value = ConstraintId('field2Value');
const _field3Label = ConstraintId('field3Label');
const _field3Value = ConstraintId('field3Value');
const _sectionTitle2 = ConstraintId('sectionTitle2');
const _bio = ConstraintId('bio');
const _sectionTitle3 = ConstraintId('sectionTitle3');
const _skill1 = ConstraintId('skill1');
const _skill2 = ConstraintId('skill2');
const _skill3 = ConstraintId('skill3');
const _skill4 = ConstraintId('skill4');
const _skill5 = ConstraintId('skill5');
const _saveBtn = ConstraintId('saveBtn');

/// A scrollable profile-detail form using [ConstraintLayout] inside
/// [SingleChildScrollView].
///
/// Demonstrates:
/// - Vertically scrollable constraint layout with wrap-content height
/// - `startToStart` / `endToEnd` aligning labels and values to a shared column
/// - Guideline for two-column label / value layout
/// - All children anchored to parent or siblings — no fixed heights
///
/// ## Key scroll design points
/// - [ConstraintLayout] receives `maxHeight = infinity` from the scroll view.
/// - It automatically uses wrap-content height and reports the computed
///   content height back.
/// - `bottomToBottom: parent` on the save button is **not used** here because
///   parent.bottom is undefined in scroll mode.  Instead the button is simply
///   anchored below the last visible child.
class ScrollPage extends StatelessWidget {
  const ScrollPage({super.key});

  static const _vGuide = ConstraintId('vGuide'); // vertical 40% guideline

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile (Scrollable)')),
      body: SingleChildScrollView(
        // ConstraintLayout automatically computes its height from children
        // when given unbounded maxHeight by SingleChildScrollView.
        child: ConstraintLayout(
          children: [
            // ── Vertical guideline at 38% — splits label / value columns ────
            Guideline(
              id: _vGuide,
              orientation: Axis.vertical,
              fraction: 0.38,
            ),

            // ── Header card ──────────────────────────────────────────────────
            ConstraintItem(
              id: _header,
              topToTop: parent,
              startToStart: parent,
              endToEnd: parent,
              width: ConstraintDimension.matchConstraint,
              child: Container(
                color: theme.colorScheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: const SizedBox.shrink(),
              ),
            ),

            // ── Avatar (overlaps header / content boundary) ──────────────────
            ConstraintItem(
              id: _avatar,
              topToTop: _header,
              bottomToBottom: _header,
              startToStart: parent,
              endToEnd: parent,
              child: CircleAvatar(
                radius: 44,
                backgroundColor: Colors.white,
                child: Icon(Icons.person,
                    size: 48, color: theme.colorScheme.primary),
              ),
            ),

            // ── Name ─────────────────────────────────────────────────────────
            ConstraintItem(
              id: _nameLabel,
              topToBottom: _header,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 56,
              child: Text('Jane Doe',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),

            // ── Role ─────────────────────────────────────────────────────────
            ConstraintItem(
              id: _roleLabel,
              topToBottom: _nameLabel,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 4,
              child: Text('Senior Flutter Engineer',
                  style: TextStyle(color: Colors.grey[600])),
            ),

            // ── Section 1: Contact ────────────────────────────────────────────
            ConstraintItem(
              id: _sectionTitle1,
              topToBottom: _roleLabel,
              startToStart: parent,
              marginTop: 28,
              marginStart: 16,
              child: Text('Contact Info',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),

            ..._infoRow(context,
                labelId: _field1Label,
                valueId: _field1Value,
                topAnchor: _sectionTitle1,
                vGuide: _vGuide,
                label: 'Email',
                value: 'jane@example.com'),

            ..._infoRow(context,
                labelId: _field2Label,
                valueId: _field2Value,
                topAnchor: _field1Value,
                vGuide: _vGuide,
                label: 'Phone',
                value: '+1 (555) 000-1234'),

            ..._infoRow(context,
                labelId: _field3Label,
                valueId: _field3Value,
                topAnchor: _field2Value,
                vGuide: _vGuide,
                label: 'Location',
                value: 'San Francisco, CA'),

            // ── Section 2: Bio ────────────────────────────────────────────────
            ConstraintItem(
              id: _sectionTitle2,
              topToBottom: _field3Value,
              startToStart: parent,
              marginTop: 24,
              marginStart: 16,
              child: Text('Bio',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),

            ConstraintItem(
              id: _bio,
              topToBottom: _sectionTitle2,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 8,
              marginStart: 16,
              marginEnd: 16,
              width: ConstraintDimension.matchConstraint,
              child: Text(
                'Flutter developer with 6+ years of experience building '
                'production apps for iOS, Android, and the web. '
                'Passionate about smooth animations, clean architecture, '
                'and developer tooling.',
                style: TextStyle(color: Colors.grey[700], height: 1.5),
              ),
            ),

            // ── Section 3: Skills ─────────────────────────────────────────────
            ConstraintItem(
              id: _sectionTitle3,
              topToBottom: _bio,
              startToStart: parent,
              marginTop: 24,
              marginStart: 16,
              child: Text('Skills',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),

            ..._skillChipRow(context),

            // ── Save button — anchored below last content ─────────────────────
            // NOTE: No bottomToBottom: parent here because parent height is
            // unbounded in scroll mode. The button simply sits below the last
            // content widget.
            ConstraintItem(
              id: _saveBtn,
              topToBottom: _skill5,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 32,
              marginBottom: 32,
              marginStart: 24,
              marginEnd: 24,
              width: ConstraintDimension.matchConstraint,
              child: FilledButton(
                onPressed: () {},
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helper: label / value row using guideline alignment ──────────────────
  static List<Widget> _infoRow(
    BuildContext context, {
    required ConstraintId labelId,
    required ConstraintId valueId,
    required ConstraintId topAnchor,
    required ConstraintId vGuide,
    required String label,
    required String value,
  }) {
    return [
      ConstraintItem(
        id: labelId,
        topToBottom: topAnchor,
        startToStart: parent,
        endToEnd: vGuide,
        marginTop: 16,
        marginStart: 16,
        marginEnd: 8,
        child: Text(label,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            )),
      ),
      ConstraintItem(
        id: valueId,
        topToTop: labelId,
        startToEnd: vGuide,
        endToEnd: parent,
        marginStart: 8,
        marginEnd: 16,
        child: Text(value),
      ),
    ];
  }

  // ── Helper: skill chips ──────────────────────────────────────────────────
  static List<Widget> _skillChipRow(BuildContext context) {
    const skills = ['Flutter', 'Dart', 'Firebase', 'Riverpod', 'CI/CD'];
    const ids = [_skill1, _skill2, _skill3, _skill4, _skill5];

    return List.generate(skills.length, (i) {
      final isFirst = i == 0;
      return ConstraintItem(
        id: ids[i],
        topToBottom: isFirst ? _sectionTitle3 : ids[i - 1],
        startToStart: parent,
        marginTop: isFirst ? 12 : 8,
        marginStart: 16,
        child: Chip(label: Text(skills[i])),
      );
    });
  }
}
