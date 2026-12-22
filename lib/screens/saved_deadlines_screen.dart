import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/deadline_model.dart';
import '../providers/app_provider.dart';

class SavedDeadlinesScreen extends StatelessWidget {
  const SavedDeadlinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<AppProvider>(context);
    final deadlines = provider.savedDeadlines;

    return Padding(
      padding: const EdgeInsets.all(AppTheme.pagePadding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.heroGradient,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryColor.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.secondaryColor),
                      ),
                      child: const Icon(
                        Icons.bookmark_rounded,
                        size: 32,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'المواعيد المحفوظة',
                            style: theme.textTheme.titleLarge?.copyWith(color: AppTheme.onHero),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'إجمالي المواعيد المحفوظة محلياً: ${deadlines.length}',
                            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // List of Deadlines
              Expanded(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : deadlines.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.folder_open_rounded,
                                  size: 80,
                                  color: theme.colorScheme.outline.withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'لا توجد مواعيد محفوظة حتى الآن',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.outline,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'قم بحساب ميعاد قانوني من الشاشة الرئيسية واضغط على حفظ.',
                                  style: theme.textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: deadlines.length,
                            padding: const EdgeInsets.only(bottom: 88),
                            itemBuilder: (context, index) {
                              final DeadlineItem item = deadlines[index];
                              final int remaining = item.remainingDays;
                              final bool expired = item.isExpired;

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                                  side: const BorderSide(color: AppTheme.secondaryColor, width: 0.8),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.title,
                                              style: theme.textTheme.titleMedium,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                                            onPressed: () {
                                              provider.deleteDeadline(item.id);
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('تم حذف الميعاد بنجاح')),
                                              );
                                            },
                                            tooltip: 'حذف',
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 16),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('تاريخ البدء: ${item.formattedStartDate}', style: theme.textTheme.bodyMedium),
                                          Text('المدة: ${item.daysCount} يوم', style: theme.textTheme.labelMedium?.copyWith(color: AppTheme.secondaryColor)),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('آخر يوم: ${item.formattedEndDate}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: expired
                                                  ? Colors.red.withValues(alpha: 0.15)
                                                  : remaining <= 3
                                                      ? Colors.orange.withValues(alpha: 0.15)
                                                      : Colors.green.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                color: expired
                                                    ? Colors.red
                                                    : remaining <= 3
                                                        ? Colors.orange
                                                        : Colors.green,
                                              ),
                                            ),
                                            child: Text(
                                              expired
                                                  ? 'انتهى الميعاد'
                                                  : 'متبقي $remaining يوم',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: expired
                                                    ? Colors.red
                                                    : remaining <= 3
                                                        ? Colors.orange.shade800
                                                        : Colors.green.shade800,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (item.isWeekendAdjusted) ...[
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.info_outline_rounded, size: 14, color: AppTheme.secondaryColor),
                                            const SizedBox(width: 4),
                                            Text(
                                              'تم تعديل الميعاد للعطلة الأسبوعية',
                                              style: theme.textTheme.labelMedium?.copyWith(color: AppTheme.secondaryColor),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
