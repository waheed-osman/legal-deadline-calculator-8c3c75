import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../core/app_theme.dart';
import '../models/deadline_model.dart';
import '../providers/app_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _customDaysController = TextEditingController();

  DateTime _startDate = DateTime.now();
  int _selectedDays = 10;
  bool _useCustomDays = false;

  @override
  void dispose() {
    _titleController.dispose();
    _customDaysController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  void _calculateAndSave(BuildContext context) {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال اسم القضية أو الميعاد')),
      );
      return;
    }

    int days = _selectedDays;
    if (_useCustomDays) {
      final custom = int.tryParse(_customDaysController.text.trim());
      if (custom == null || custom <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الرجاء إدخال عدد أيام صحيح أكبر من الصفر')),
        );
        return;
      }
      days = custom;
    }

    final calcResult = DeadlineCalculatorUtil.calculateDeadline(
      startDate: _startDate,
      days: days,
    );

    final endDate = calcResult['endDate'] as DateTime;
    bool isWeekendAdjusted = calcResult['isWeekendAdjusted'] as bool;

    final newItem = DeadlineItem(
      id: const Uuid().v4(),
      title: title,
      startDate: _startDate,
      daysCount: days,
      endDate: endDate,
      isWeekendAdjusted: isWeekendAdjusted,
      createdAt: DateTime.now(),
    );

    Provider.of<AppProvider>(context, listen: false).saveDeadline(newItem);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.green),
            const SizedBox(width: 8),
            Text('نتيجة الحساب', style: Theme.of(ctx).textTheme.titleMedium),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الميعاد: $title', style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('تاريخ البدء: ${newItem.formattedStartDate}'),
            Text('المدة القانونية: $days يوم'),
            const Divider(height: 24),
            Text(
              'آخر يوم لتقديم الطعن/الإجراء:',
              style: Theme.of(ctx).textTheme.labelMedium?.copyWith(color: AppTheme.secondaryColor),
            ),
            const SizedBox(height: 4),
            Text(
              newItem.formattedEndDate,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(color: AppTheme.secondaryColor),
            ),
            if (isWeekendAdjusted) ...[
              const SizedBox(height: 12),
              const Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: Colors.orange),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'تم ترحيل تاريخ الاستحقاق لتصادف نهايته مع عطلة أسبوعية (جمعة/سبت).',
                      style: TextStyle(fontSize: 12, color: Colors.orange),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _titleController.clear();
            },
            child: const Text('حفظ والانتقال للمحفوظات'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.pagePadding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Banner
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
                        Icons.balance_rounded,
                        size: 36,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'حاسبة المواعيد القانونية',
                            style: theme.textTheme.titleLarge?.copyWith(color: AppTheme.onHero),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'احسب مواعيد الطعن، المعارضة، والاستئناف بدقة',
                            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Form Card
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  side: const BorderSide(color: AppTheme.secondaryColor, width: 0.8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('بيانات الميعاد أو القضية', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'عنوان القضية أو الميعاد (مثال: استئناف مدني رقم 123)',
                          prefixIcon: Icon(Icons.edit_note_rounded),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('تاريخ بدء الميعاد (يوم الحكم أو الإعلان)', style: theme.textTheme.labelMedium),
                      const SizedBox(height: 8),
                      InkWell(
                        onPress: () => _pickDate(context),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: theme.colorScheme.outlineVariant),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.calendar_month_rounded, color: AppTheme.secondaryColor),
                                  const SizedBox(width: 12),
                                  Text(
                                    '${_startDate.year}/${_startDate.month.toString().padLeft(2, '0')}/${_startDate.day.toString().padLeft(2, '0')}',
                                    style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const Text('تغيير التاريخ', style: TextStyle(color: AppTheme.secondaryColor, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('نوع الميعاد القانوني', style: theme.textTheme.labelMedium),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: DeadlineCalculatorUtil.standardTypes.map((type) {
                          final isCustom = type.days == 0;
                          final isSelected = !_useCustomDays && _selectedDays == type.days;

                          return ChoiceChip(
                            label: Text(type.name),
                            selected: isCustom ? _useCustomDays : isSelected,
                            onSelected: (selected) {
                              if (!selected) return;
                              setState(() {
                                if (isCustom) {
                                  _useCustomDays = true;
                                } else {
                                  _useCustomDays = false;
                                  _selectedDays = type.days;
                                }
                              });
                            },
                            selectedColor: AppTheme.secondaryColor.withValues(alpha: 0.25),
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: (isCustom ? _useCustomDays : isSelected)
                                  ? AppTheme.secondaryColor
                                  : theme.colorScheme.onSurface,
                            ),
                          );
                        }).toList(),
                      ),
                      if (_useCustomDays) ...[
                        const SizedBox(height: 16),
                        TextField(
                          controller: _customDaysController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'عدد الأيام المخصصة',
                            prefixIcon: Icon(Icons.timer_rounded),
                          ),
                        ),
                      ],
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _calculateAndSave(context),
                          icon: const Icon(Icons.calculate_rounded),
                          label: const Text('حساب الميعاد وحفظه'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 88), // bottom padding for navigation bar
            ],
          ),
        ),
      ),
    );
  }
}
