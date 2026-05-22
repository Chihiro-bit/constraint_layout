import 'package:flutter/material.dart';
import 'package:constraint_layout/constraint_layout.dart';

/// Demonstrates Guideline + Chain features in a form-like layout.
///
/// Guideline usage:
/// - A vertical guideline at 35% splits the form into label and input columns.
/// - Labels end at the guideline; inputs start at the guideline.
/// - This creates a clean two-column form without a Table or Row wrapper.
///
/// Chain usage:
/// - The action buttons at the bottom are laid out as a horizontal
///   packed chain with bias = 0.5 (centered).
class GuidelineChainPage extends StatelessWidget {
  const GuidelineChainPage({super.key});

  static const _vGuide = ConstraintId('vGuide');
  static const _formTitle = ConstraintId('formTitle');
  static const _l1 = ConstraintId('l1');
  static const _v1 = ConstraintId('v1');
  static const _l2 = ConstraintId('l2');
  static const _v2 = ConstraintId('v2');
  static const _l3 = ConstraintId('l3');
  static const _v3 = ConstraintId('v3');
  static const _l4 = ConstraintId('l4');
  static const _v4 = ConstraintId('v4');
  static const _divider = ConstraintId('divider');
  static const _cancelBtn = ConstraintId('cancelBtn');
  static const _submitBtn = ConstraintId('submitBtn');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guideline + Chain')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ConstraintLayout(
            children: [
              // ── Vertical guideline at 35% ──────────────────────────────────
              Guideline(id: _vGuide, orientation: Axis.vertical, fraction: 0.35),

              // ── Form title ─────────────────────────────────────────────────
              ConstraintItem(
                id: _formTitle,
                topToTop: parent,
                startToStart: parent,
                endToEnd: parent,
                marginTop: 16,
                child: Text('New Project',
                    style: Theme.of(context).textTheme.titleLarge),
              ),

              // ── Row 1: Project name ────────────────────────────────────────
              ..._formRow(context,
                  labelId: _l1, valueId: _v1, topAnchor: _formTitle,
                  label: 'Project name', value: 'Mobile App Redesign'),

              // ── Row 2: Owner ───────────────────────────────────────────────
              ..._formRow(context,
                  labelId: _l2, valueId: _v2, topAnchor: _v1,
                  label: 'Owner', value: 'Jane Doe'),

              // ── Row 3: Deadline ────────────────────────────────────────────
              ..._formRow(context,
                  labelId: _l3, valueId: _v3, topAnchor: _v2,
                  label: 'Deadline', value: '2026-08-01'),

              // ── Row 4: Priority ────────────────────────────────────────────
              ..._formRow(context,
                  labelId: _l4, valueId: _v4, topAnchor: _v3,
                  label: 'Priority',
                  value: 'High',
                  valueColor: Colors.red),

              // ── Divider ────────────────────────────────────────────────────
              ConstraintItem(
                id: _divider,
                topToBottom: _v4,
                startToStart: parent,
                endToEnd: parent,
                marginTop: 24,
                marginStart: 16,
                marginEnd: 16,
                width: ConstraintDimension.matchConstraint,
                height: const ConstraintDimension.fixed(1),
                child: const Divider(),
              ),

              // ── Action buttons: horizontal packed chain ────────────────────
              // ChainStyle.packed + bias=0.5 → centered group
              ...chainItems(
                axis: Axis.horizontal,
                style: ChainStyle.packed,
                startAnchor: parent,
                endAnchor: parent,
                topAnchor: _divider,
                bias: 0.5,
                itemMargin: 12,
                ids: [_cancelBtn, _submitBtn],
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.maybePop(context),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(120, 48)),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                        minimumSize: const Size(120, 48)),
                    child: const Text('Create'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a label+value row aligned to the vertical guideline.
  static List<Widget> _formRow(
    BuildContext context, {
    required ConstraintId labelId,
    required ConstraintId valueId,
    required ConstraintId topAnchor,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return [
      // Label: pinned between parent start and guideline
      ConstraintItem(
        id: labelId,
        topToBottom: topAnchor,
        startToStart: parent,
        endToEnd: _vGuide,
        marginTop: 20,
        marginStart: 16,
        marginEnd: 8,
        child: Text(label,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            )),
      ),
      // Value: pinned between guideline and parent end
      ConstraintItem(
        id: valueId,
        topToTop: labelId,
        bottomToBottom: labelId,
        startToEnd: _vGuide,
        endToEnd: parent,
        marginStart: 12,
        marginEnd: 16,
        child: Text(value,
            style: TextStyle(
              color: valueColor ?? Theme.of(context).textTheme.bodyMedium?.color,
              fontWeight: FontWeight.w600,
            )),
      ),
    ];
  }
}
