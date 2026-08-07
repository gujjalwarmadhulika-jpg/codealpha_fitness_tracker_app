import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const FitnessTrackerApp());
}

class FitnessTrackerApp extends StatelessWidget {
  const FitnessTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fitness Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
        ),
        useMaterial3: true,
      ),
      home: const FitnessHomeScreen(),
    );
  }
}

class FitnessHomeScreen extends StatefulWidget {
  const FitnessHomeScreen({super.key});

  @override
  State<FitnessHomeScreen> createState() => _FitnessHomeScreenState();
}

class _FitnessHomeScreenState extends State<FitnessHomeScreen> {
  int steps = 0;
  int calories = 0;
  int workoutMinutes = 0;

  final List<Map<String, dynamic>> activities = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('steps', steps);
    await prefs.setInt('calories', calories);
    await prefs.setInt('workoutMinutes', workoutMinutes);

    final activityData = activities.map((activity) {
      return '${activity['exercise']}|'
          '${activity['steps']}|'
          '${activity['calories']}|'
          '${activity['minutes']}';
    }).toList();

    await prefs.setStringList('activities', activityData);
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedSteps = prefs.getInt('steps') ?? 0;
    final savedCalories = prefs.getInt('calories') ?? 0;
    final savedMinutes = prefs.getInt('workoutMinutes') ?? 0;

    final savedActivities =
        prefs.getStringList('activities') ?? [];

    final loadedActivities = <Map<String, dynamic>>[];

    for (final item in savedActivities) {
      final parts = item.split('|');

      if (parts.length == 4) {
        loadedActivities.add({
          'exercise': parts[0],
          'steps': int.tryParse(parts[1]) ?? 0,
          'calories': int.tryParse(parts[2]) ?? 0,
          'minutes': int.tryParse(parts[3]) ?? 0,
        });
      }
    }

    if (!mounted) return;

    setState(() {
      steps = savedSteps;
      calories = savedCalories;
      workoutMinutes = savedMinutes;

      activities.clear();
      activities.addAll(loadedActivities);
    });
  }

  void addActivity() {
    final stepsController = TextEditingController();
    final caloriesController = TextEditingController();
    final minutesController = TextEditingController();

    String exerciseType = 'Walking';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: const Text('Add Activity'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: exerciseType,
                      decoration: const InputDecoration(
                        labelText: 'Exercise Type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Walking',
                          child: Text('Walking'),
                        ),
                        DropdownMenuItem(
                          value: 'Running',
                          child: Text('Running'),
                        ),
                        DropdownMenuItem(
                          value: 'Cycling',
                          child: Text('Cycling'),
                        ),
                        DropdownMenuItem(
                          value: 'Workout',
                          child: Text('Workout'),
                        ),
                        DropdownMenuItem(
                          value: 'Yoga',
                          child: Text('Yoga'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          dialogSetState(() {
                            exerciseType = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: stepsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Steps',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: caloriesController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Calories',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: minutesController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Workout Minutes',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),

                FilledButton(
                  onPressed: () async {
                    final enteredSteps =
                        int.tryParse(stepsController.text) ?? 0;

                    final enteredCalories =
                        int.tryParse(caloriesController.text) ?? 0;

                    final enteredMinutes =
                        int.tryParse(minutesController.text) ?? 0;

                    setState(() {
                      steps += enteredSteps;
                      calories += enteredCalories;
                      workoutMinutes += enteredMinutes;

                      activities.add({
                        'exercise': exerciseType,
                        'steps': enteredSteps,
                        'calories': enteredCalories,
                        'minutes': enteredMinutes,
                      });
                    });

                    await saveData();

                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  double get progress {
    double value = steps / 10000;

    if (value > 1) {
      value = 1;
    }

    return value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Tracker'),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              "Today's Progress",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  children: [
                    const Text(
                      'Daily Steps',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      borderRadius: BorderRadius.circular(10),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      '$steps / 10000 steps',
                      style: const TextStyle(
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),

                      child: Column(
                        children: [
                          const Icon(
                            Icons.local_fire_department,
                            size: 32,
                          ),

                          const SizedBox(height: 8),

                          const Text('Calories'),

                          const SizedBox(height: 5),

                          Text(
                            '$calories kcal',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),

                      child: Column(
                        children: [
                          const Icon(
                            Icons.timer,
                            size: 32,
                          ),

                          const SizedBox(height: 8),

                          const Text('Workout'),

                          const SizedBox(height: 5),

                          Text(
                            '$workoutMinutes min',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,

              child: FilledButton.icon(
                onPressed: addActivity,
                icon: const Icon(Icons.add),
                label: const Text('Add Activity'),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Today's Activities",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            if (activities.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),

                  child: Center(
                    child: Text(
                      'No activities added yet.',
                      style: TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics:
                const NeverScrollableScrollPhysics(),

                itemCount: activities.length,

                itemBuilder: (context, index) {
                  final activity = activities[index];

                  return Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.fitness_center,
                      ),

                      title: Text(
                        activity['exercise'].toString(),
                      ),

                      subtitle: Text(
                        '${activity['minutes']} min • '
                            '${activity['steps']} steps • '
                            '${activity['calories']} kcal',
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}