import 'package:flutter/material.dart';

import '../models/emergency_announcement.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';

enum _AnnouncementFilter {
  all('All'),
  urgent('Urgent'),
  advisory('Advisory'),
  allClear('All Clear'),
  unread('Unread');

  const _AnnouncementFilter(this.label);
  final String label;
}

class EmergencyAnnouncementsScreen extends StatefulWidget {
  const EmergencyAnnouncementsScreen({super.key});

  @override
  State<EmergencyAnnouncementsScreen> createState() =>
      _EmergencyAnnouncementsScreenState();
}

class _EmergencyAnnouncementsScreenState
    extends State<EmergencyAnnouncementsScreen> {
  static const List<String> _audiences = <String>[
    'All Floors',
    'Floor 4',
    'Floor Wardens',
    'Security & Reception',
  ];

  _AnnouncementFilter _filter = _AnnouncementFilter.all;

  String _formatTimestamp(DateTime dateTime) {
    final dt = dateTime.toLocal();
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day $hour:$minute';
  }

  Future<void> _showBroadcastSheet() async {
    final titleController = TextEditingController();
    final messageController = TextEditingController();
    final authorController = TextEditingController(text: 'Safety Team');
    var selectedAudience = _audiences.first;
    var selectedPriority = AnnouncementPriority.advisory;
    var pinToDashboard = true;
    String? errorText;

    final created = await showModalBottomSheet<EmergencyAnnouncement>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final viewInsets = MediaQuery.of(context).viewInsets;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                20 + viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Post Emergency Announcement',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Publishes locally inside Office Exit for offline team awareness.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      key: const Key('announcement_title_field'),
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Headline',
                        hintText: 'e.g. Use Stairwell B Today',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('announcement_message_field'),
                      controller: messageController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Announcement Message',
                        hintText: 'Provide clear, calm action instructions...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<AnnouncementPriority>(
                      segments: const <ButtonSegment<AnnouncementPriority>>[
                        ButtonSegment<AnnouncementPriority>(
                          value: AnnouncementPriority.urgent,
                          label: Text('Urgent'),
                        ),
                        ButtonSegment<AnnouncementPriority>(
                          value: AnnouncementPriority.advisory,
                          label: Text('Advisory'),
                        ),
                        ButtonSegment<AnnouncementPriority>(
                          value: AnnouncementPriority.allClear,
                          label: Text('All Clear'),
                        ),
                      ],
                      selected: <AnnouncementPriority>{selectedPriority},
                      onSelectionChanged: (selection) {
                        setSheetState(() => selectedPriority = selection.first);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedAudience,
                      decoration: const InputDecoration(
                        labelText: 'Target Audience',
                        prefixIcon: Icon(Icons.groups_outlined),
                      ),
                      items: _audiences
                          .map(
                            (value) => DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => selectedAudience = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: authorController,
                      decoration: const InputDecoration(
                        labelText: 'Issued By',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Pin to Dashboard Panel'),
                      value: pinToDashboard,
                      onChanged: (value) {
                        setSheetState(() => pinToDashboard = value);
                      },
                    ),
                    if (errorText != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        errorText!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.alertCrimson,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      key: const Key('publish_announcement_button'),
                      onPressed: () {
                        final title = titleController.text.trim();
                        final message = messageController.text.trim();
                        if (title.isEmpty || message.isEmpty) {
                          setSheetState(() {
                            errorText =
                                'Please enter both a headline and a message.';
                          });
                          return;
                        }
                        Navigator.of(sheetContext).pop(
                          EmergencyAnnouncement(
                            id: 'ann_${DateTime.now().microsecondsSinceEpoch}',
                            title: title,
                            message: message,
                            audience: selectedAudience,
                            priority: selectedPriority,
                            author: authorController.text.trim().isEmpty
                                ? 'Safety Team'
                                : authorController.text.trim(),
                            issuedAt: DateTime.now(),
                            isPinned: pinToDashboard,
                            isRead: false,
                          ),
                        );
                      },
                      icon: const Icon(Icons.campaign_rounded),
                      label: const Text('Publish Announcement'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    messageController.dispose();
    authorController.dispose();

    if (created == null || !mounted) {
      return;
    }

    await AppScope.of(context).publishAnnouncement(created);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Published: ${created.title}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final allItems = controller.announcements;
    final unreadCount = controller.unreadAnnouncementsCount;
    final pinned = controller.featuredAnnouncement;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final filtered = allItems.where((item) {
      switch (_filter) {
        case _AnnouncementFilter.all:
          return true;
        case _AnnouncementFilter.urgent:
          return item.priority == AnnouncementPriority.urgent;
        case _AnnouncementFilter.advisory:
          return item.priority == AnnouncementPriority.advisory;
        case _AnnouncementFilter.allClear:
          return item.priority == AnnouncementPriority.allClear;
        case _AnnouncementFilter.unread:
          return !item.isRead;
      }
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Announcement Panel'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Mark all read',
            onPressed: unreadCount == 0
                ? null
                : () async {
                    await controller.markAllAnnouncementsRead();
                    if (!context.mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('All announcements marked as read.'),
                      ),
                    );
                  },
            icon: const Icon(Icons.done_all_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new_announcement_fab'),
        onPressed: _showBroadcastSheet,
        icon: const Icon(Icons.campaign_rounded),
        label: const Text('Broadcast'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 940),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (pinned != null) ...<Widget>[
                  _FeaturedAnnouncementBanner(
                    announcement: pinned,
                    timestampLabel: _formatTimestamp(pinned.issuedAt),
                    onMarkRead: pinned.isRead
                        ? null
                        : () => controller.markAnnouncementRead(pinned.id),
                  ),
                  const SizedBox(height: 18),
                ],
                SectionHeader(
                  title: 'Broadcast Feed',
                  trailing: Text(
                    '$unreadCount unread',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _AnnouncementFilter.values.map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter.label),
                          selected: _filter == filter,
                          onSelected: (_) => setState(() => _filter = filter),
                        ),
                      );
                    }).toList(growable: false),
                  ),
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    color: scheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color:
                            scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            Icons.campaign_outlined,
                            size: 40,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No announcements in this view',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filtered.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AnnouncementCard(
                        item: item,
                        timestampLabel: _formatTimestamp(item.issuedAt),
                        onMarkRead: () =>
                            controller.markAnnouncementRead(item.id),
                        onTogglePin: () =>
                            controller.togglePinAnnouncement(item.id),
                        onDelete: () => controller.deleteAnnouncement(item.id),
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withAlpha(140),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.info_outline_rounded,
                        size: 17,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Announcements stay stored offline on this device. They do not send SMS, email, or PA broadcasts to other building occupants.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedAnnouncementBanner extends StatelessWidget {
  const _FeaturedAnnouncementBanner({
    required this.announcement,
    required this.timestampLabel,
    this.onMarkRead,
  });

  final EmergencyAnnouncement announcement;
  final String timestampLabel;
  final VoidCallback? onMarkRead;

  List<Color> _gradientFor(AnnouncementPriority priority, bool isDark) {
    switch (priority) {
      case AnnouncementPriority.urgent:
        return isDark
            ? const <Color>[Color(0xFF450A0A), Color(0xFF7F1D1D)]
            : const <Color>[Color(0xFFB91C1C), Color(0xFFDC2626)];
      case AnnouncementPriority.advisory:
        return isDark
            ? const <Color>[Color(0xFF0D2F32), Color(0xFF134E4A)]
            : const <Color>[AppTheme.seedPrimary, Color(0xFF115E59)];
      case AnnouncementPriority.allClear:
        return isDark
            ? const <Color>[Color(0xFF052E16), Color(0xFF14532D)]
            : const <Color>[Color(0xFF15803D), Color(0xFF16A34A)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _gradientFor(announcement.priority, isDark),
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.push_pin_rounded, size: 15, color: Colors.white),
              const SizedBox(width: 5),
              Text(
                '${announcement.priority.label.toUpperCase()} · ${announcement.audience}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white.withAlpha(228),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            announcement.title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            announcement.message,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withAlpha(228),
                  height: 1.4,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                '${announcement.author} · $timestampLabel',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white.withAlpha(205),
                    ),
              ),
              if (onMarkRead != null)
                FilledButton.tonal(
                  onPressed: onMarkRead,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF0F172A),
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('Mark Read'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({
    required this.item,
    required this.timestampLabel,
    required this.onMarkRead,
    required this.onTogglePin,
    required this.onDelete,
  });

  final EmergencyAnnouncement item;
  final String timestampLabel;
  final VoidCallback onMarkRead;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  Color _accentFor(AnnouncementPriority priority) {
    switch (priority) {
      case AnnouncementPriority.urgent:
        return AppTheme.alertCrimson;
      case AnnouncementPriority.advisory:
        return AppTheme.warningAmber;
      case AnnouncementPriority.allClear:
        return AppTheme.safeGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = _accentFor(item.priority);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: item.isPinned
              ? accent.withAlpha(isDark ? 120 : 85)
              : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(width: 4, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    if (!item.isRead) ...<Widget>[
                                      Container(
                                        width: 7,
                                        height: 7,
                                        margin: const EdgeInsets.only(right: 6),
                                        decoration: BoxDecoration(
                                          color: accent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.audience} · ${item.author} · $timestampLabel',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withAlpha(isDark ? 48 : 22),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.priority.label,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.message,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          if (!item.isRead)
                            TextButton(
                              onPressed: onMarkRead,
                              style: TextButton.styleFrom(
                                minimumSize: const Size(0, 32),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              child: const Text('Mark Read'),
                            ),
                          IconButton(
                            tooltip: item.isPinned
                                ? 'Unpin from dashboard'
                                : 'Pin to dashboard',
                            onPressed: onTogglePin,
                            icon: Icon(
                              item.isPinned
                                  ? Icons.push_pin_rounded
                                  : Icons.push_pin_outlined,
                              size: 18,
                              color: item.isPinned
                                  ? accent
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete announcement',
                            onPressed: onDelete,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
