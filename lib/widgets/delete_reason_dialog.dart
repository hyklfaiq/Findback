import 'package:flutter/material.dart';

const _deleteReasons = [
  'Item already found / returned',
  'Duplicate report',
  'Posted by mistake',
  'Other (please specify)',
];

// Asks why the item is being deleted.
// Returns the reason, or null if the user cancelled.
// Used by both the Delete button (detail screen) and swipe to delete (list).
Future<String?> showDeleteReasonDialog(BuildContext context, String itemName) {
  String? selectedReason;
  String customReason = '';

  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final isOther = selectedReason == 'Other (please specify)';
          final isFoundReason =
              selectedReason == 'Item already found / returned';
          final canDelete =
              selectedReason != null &&
              (!isOther || customReason.trim().isNotEmpty);

          return AlertDialog(
            title: const Text('Delete Report'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Why are you deleting "$itemName"?',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),

                  // Reason options
                  ..._deleteReasons.map((reason) {
                    final isSelected = selectedReason == reason;
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        setDialogState(() => selectedReason = reason);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              size: 20,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey.shade600,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                reason,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  // Helpful tip if user says item was found/returned
                  if (isFoundReason)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer
                            .withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Tip: You can also use "Mark as Returned" to keep this item in campus stats.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),

                  // Custom reason field when "Other" is picked
                  if (isOther)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: TextField(
                        autofocus: true,
                        onChanged: (value) {
                          setDialogState(() => customReason = value);
                        },
                        decoration: const InputDecoration(
                          hintText: 'Enter your reason...',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                ),
                onPressed: canDelete
                    ? () {
                        final reasonText = isOther
                            ? customReason.trim()
                            : selectedReason!;
                        Navigator.pop(dialogContext, reasonText);
                      }
                    : null,
                child: const Text('Confirm Delete'),
              ),
            ],
          );
        },
      );
    },
  );
}
