import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hidroly/core/domain/value_objects/cup_value.dart';
import 'package:hidroly/core/ui/extensions/snack_bar_extension.dart';
import 'package:hidroly/features/hydration/ui/extensions/date_time_formatting.dart';
import 'package:hidroly/core/ui/extensions/unit_system_ui_extension.dart';
import 'package:hidroly/features/hydration/ui/state/hydration_state.dart';
import 'package:hidroly/features/hydration/ui/view/components/cup_button.dart';
import 'package:hidroly/features/hydration/ui/view/components/cup_creation_form.dart';
import 'package:hidroly/features/hydration/ui/view/components/history_modal.dart';
import 'package:hidroly/features/hydration/ui/view/components/hydration_progress_indicator.dart';
import 'package:hidroly/features/hydration/ui/view_model/hydration_view_model.dart';

class HydrationView extends ConsumerStatefulWidget {
  const HydrationView({super.key});

  @override
  ConsumerState<HydrationView> createState() => _HydrationViewState();
}

class _HydrationViewState extends ConsumerState<HydrationView> {
  late final TextEditingController _cupTextController;
  late final GlobalKey<FormState> _formKey;

  @override
  void initState() {
    super.initState();
    _cupTextController = TextEditingController();
    _formKey = GlobalKey<FormState>();
  }

  @override
  void dispose() {
    _cupTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(hydrationViewModelProvider);

    return state.when(
      data: (data) => Scaffold(
        appBar: AppBar(
          title: TextButton(
            onPressed: _loadDay,
            child: Row(
              mainAxisSize: .min,
              crossAxisAlignment: .center,
              mainAxisAlignment: .center,
              children: [
                Text(state.requireValue.day.createdAt.toRelativeDate(), style: Theme.of(context).textTheme.titleLarge,),
                Icon(Icons.arrow_drop_down, size: 24,),
              ],
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => showModalBottomSheet(context: context, builder: (_) => HistoryModal()),
              icon: Icon(Icons.history),
            ),
            IconButton(
              onPressed: () => context.push('/settings'),
              icon: Icon(Icons.settings),
            ),
          ],
        ),
        body: SafeArea(
          child: CustomScrollView(
            physics: ClampingScrollPhysics(),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          spacing: 48,
                          children: [
                            HydrationProgressIndicator(
                              currentAmount: data.day.currentAmount.valueIn(data.unitSystem),
                              dailyGoal: data.day.dailyGoal.valueIn(data.unitSystem),
                              unitText: data.unitSystem.unitLabel,
                            ),

                            SizedBox(
                              height: 36,
                              child: ListView.separated(
                                scrollDirection: .horizontal,
                                shrinkWrap: true,
                                itemCount: data.cups.length,
                                itemBuilder: (context, index) {
                                  final cup = data.cups[index];

                                  return InkWell(
                                    onLongPress: () => showModalBottomSheet(
                                      showDragHandle: true,
                                      context: context,
                                      builder: (_) {
                                        return SafeArea(
                                          minimum: EdgeInsets.all(8),
                                          child: Column(
                                            mainAxisSize: .min,
                                            children: [
                                              ListTile(
                                                leading: CircleAvatar(backgroundColor: Colors.redAccent, child: Icon(Icons.delete)),
                                                title: Text('delete'.tr()),
                                                onTap: () async {
                                                  Navigator.pop(context);
                                                  await ref.read(hydrationViewModelProvider.notifier).deleteCup(cup.id);
                                                },
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(24))
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                    child: CupButton(
                                      amount: cup.amount.toWater().valueIn(data.unitSystem),
                                      unit: data.unitSystem.unitLabel,
                                      onPressed: () => ref
                                          .read(
                                            hydrationViewModelProvider.notifier,
                                          )
                                          .addWater(
                                            cup.amount.value,
                                            cupId: cup.id,
                                            onSyncError: (_, _) {
                                              if (context.mounted) {
                                                context.showSnackBar(
                                                  'healthConnectSyncError'.tr(),
                                                  true,
                                                );
                                              }
                                            },
                                          ),
                                    ),
                                  );
                                },
                                separatorBuilder: (_, _) => SizedBox(width: 12),
                              ),
                            )
                          ]
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => showCupCreationModal(context, data),
          child: const Icon(Icons.add),
        ),
      ),
      error: (_, error) => Scaffold(body: Center(child: Text(error.toString()))),
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }

  void _loadDay() async {
    final firstDay = await 
      ref.read(hydrationViewModelProvider.notifier).getFirstDay();

    if(!mounted) return;

    final selectedDate = await showDatePicker(
      context: context, 
      firstDate: firstDay.createdAt, 
      lastDate: DateTime.now(),
      initialDate: DateTime.now(),
    );

    if(selectedDate != null) {
      ref.read(hydrationViewModelProvider.notifier).loadByDate(selectedDate);
    }
  }

  void showCupCreationModal(BuildContext context, HydrationState data) {
    _cupTextController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: CupCreationForm(
          formKey: _formKey,
          controller: _cupTextController,
          unitSystem: data.unitSystem,
          validator: (value) {
            final status = ref
              .read(hydrationViewModelProvider.notifier)
              .validateCupValue(value);

            switch(status) {
              case .noInput:
                return 'inputRequired'.tr(namedArgs: {'requiredInput': 'cupValue'.tr().toLowerCase()});
              case .outOfBoundaries:
                return 'inputRequirement'.tr(namedArgs: {'minValue': CupValue.minValueFor(data.unitSystem).toString(), 'maxValue': CupValue.maxValueFor(data.unitSystem).toString()});
              default: return null;
            }
          },
          onCreatePressed: () async {
            if (_formKey.currentState == null ||
                !_formKey.currentState!.validate()) {
              return;
            }

            await ref
                .read(hydrationViewModelProvider.notifier)
                .createCup(_cupTextController.text);

            if(context.mounted) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
    );
  }
}
