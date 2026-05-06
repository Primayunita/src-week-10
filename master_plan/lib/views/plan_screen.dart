import '../models/data_layer.dart';
import '../provider/plan_provider.dart';
import 'package:flutter/material.dart';

class PlanScreen extends StatefulWidget {
  final Plan plan;
  const PlanScreen({super.key, required this.plan});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late ScrollController scrollController;

  // 🔥 TAMBAHAN (controller per item)
  final Map<int, TextEditingController> _controllers = {};

  Plan get plan => widget.plan;

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController()
      ..addListener(() {
        FocusScope.of(context).unfocus();
      });
  }

  @override
  void dispose() {
    scrollController.dispose();

    // 🔥 dispose semua controller
    for (var c in _controllers.values) {
      c.dispose();
    }

    super.dispose();
  }

  void _updatePlan(Plan newPlan) {
    final plansNotifier = PlanProvider.of(context);

    int index = plansNotifier.value
        .indexWhere((p) => p.name == plan.name);

    plansNotifier.value = List<Plan>.from(plansNotifier.value)
      ..[index] = newPlan;
  }

  @override
  Widget build(BuildContext context) {
    final plansNotifier = PlanProvider.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(plan.name),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder<List<Plan>>(
        valueListenable: plansNotifier,
        builder: (context, plans, child) {
          final currentPlan =
              plans.firstWhere((p) => p.name == plan.name);

          return Column(
            children: [
              Expanded(child: _buildList(currentPlan)),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    currentPlan.completenessMessage,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: _buildAddTaskButton(),
    );
  }

  Widget _buildAddTaskButton() {
  return FloatingActionButton(
    child: const Icon(Icons.add),
    onPressed: () {
      final plansNotifier = PlanProvider.of(context);

      final currentPlan = plansNotifier.value
          .firstWhere((p) => p.name == plan.name);

      final updatedTasks = List<Task>.from(currentPlan.tasks)
        ..add(const Task());

      final newPlan = Plan(
        name: currentPlan.name,
        tasks: updatedTasks,
      );

      _updatePlan(newPlan);
    },
  );
  }

  Widget _buildList(Plan plan) {
    return ListView.builder(
      controller: scrollController,
      itemCount: plan.tasks.length,
      itemBuilder: (context, index) {
        return _buildTaskTile(plan, plan.tasks[index], index);
      },
    );
  }

  Widget _buildTaskTile(Plan currentPlan, Task task, int index) {
  final controller = _controllers.putIfAbsent(
    index,
    () => TextEditingController(text: task.description),
  );

  return ListTile(
    leading: Checkbox(
      value: task.complete,
      onChanged: (selected) {
        final updatedTasks = List<Task>.from(currentPlan.tasks);

        if (index < updatedTasks.length) {
          updatedTasks[index] = Task(
            description: controller.text,
            complete: selected ?? false,
          );
        }

        final newPlan = Plan(
          name: currentPlan.name,
          tasks: updatedTasks,
        );

        _updatePlan(newPlan);
      },
    ),
    title: TextField(
      controller: controller,
      decoration: const InputDecoration(
        hintText: 'Enter task...',
        border: InputBorder.none,
      ),
      onChanged: (text) {
        final updatedTasks = List<Task>.from(currentPlan.tasks);

        if (index < updatedTasks.length) {
          updatedTasks[index] = Task(
            description: text,
            complete: task.complete,
          );
        }

        final newPlan = Plan(
          name: currentPlan.name,
          tasks: updatedTasks,
        );

        _updatePlan(newPlan);
      },
    ),
  );
  }
}
