import 'package:flutter/material.dart';
import '../models/data_layer.dart';
import '../provider/plan_provider.dart';
import 'plan_screen.dart';

class PlanCreatorScreen extends StatefulWidget {
  const PlanCreatorScreen({super.key});

  @override
  State<PlanCreatorScreen> createState() => _PlanCreatorScreenState();
}

class _PlanCreatorScreenState extends State<PlanCreatorScreen> {
  final textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Master Plans Nita'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildListCreator(),
          Expanded(child: _buildMasterPlans()),
        ],
      ),
    );
  }

  // 🔹 CARD "Add a plan"
  Widget _buildListCreator() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(8),
        child: TextField(
          controller: textController,
          decoration: const InputDecoration(
            hintText: 'Add a plan',
            contentPadding: EdgeInsets.all(20),
            border: InputBorder.none,
          ),
          onEditingComplete: addPlan,
        ),
      ),
    );
  }

  // 🔹 LIST PLAN
  Widget _buildMasterPlans() {
    final planNotifier = PlanProvider.of(context);
    final plans = planNotifier.value;

    if (plans.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.note, size: 100, color: Colors.grey),
          Text(
            'Anda belum memiliki rencana apapun.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      );
    }

    return ListView.builder(
      itemCount: plans.length,
      itemBuilder: (context, index) {
        final plan = plans[index];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(
              plan.name,
              style: const TextStyle(fontSize: 18),
            ),
            subtitle: Text(plan.completenessMessage),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PlanScreen(plan: plan),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // 🔹 TAMBAH PLAN
  void addPlan() {
    final text = textController.text;

    if (text.isEmpty) return;

    final plan = Plan(name: text, tasks: []);

    final planNotifier = PlanProvider.of(context);

    planNotifier.value = List<Plan>.from(planNotifier.value)
      ..add(plan);

    textController.clear();

    FocusScope.of(context).requestFocus(FocusNode());
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }
}