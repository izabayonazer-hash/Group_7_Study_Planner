
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyStudyPlannerApp());
}

// STATIC: Main application and app theme.
class MyStudyPlannerApp extends StatelessWidget {
  const MyStudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Study Planner',

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF376B68),
          brightness: Brightness.light,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
        ),
      ),

      home: const StudyPlannerHome(),
    );
  }
}

// STATIC: Reusable card for displaying statistics.
class StatCard extends StatelessWidget {
  final String title;
  final int value;
  final Color color;
  final IconData icon;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFFF3F6F3),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 12),

          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// STATIC: Main study planner screen.
class StudyPlannerHome extends StatefulWidget {
  const StudyPlannerHome({super.key});

  @override
  State<StudyPlannerHome> createState() => _StudyPlannerHomeState();
}

class _StudyPlannerHomeState extends State<StudyPlannerHome> {

  // CONNECTION: Connects this screen to the database helper.
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // LOGIC: Stores goals retrieved from Firebase.
  List<Map<String, dynamic>> goals = [];

  // LOGIC: Controls the search field at the top of the screen.
  final TextEditingController _searchController = TextEditingController();
  bool isSearching = false;
  String searchQuery = '';

  bool isLoading = true;
  String? loadError;

  // LOGIC: Loads saved goals when the screen opens.
  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  // LOGIC: Releases the search controller when the screen is closed.
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // LOGIC: Gets goals from Firebase.
  // showLoading is false during pull-to-refresh so the list stays visible.
  Future<void> loadGoals({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        isLoading = true;
        loadError = null;
      });
    }

    try {
      final savedGoals = await _databaseHelper.getGoals();

      if (!mounted) return;

      setState(() {
        goals = savedGoals;
        isLoading = false;
        loadError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = 'Could not load your goals. Please try again.';
      });
    }
  }

  // LOGIC: Returns goals that match the search text.
  List<Map<String, dynamic>> get filteredGoals {
    if (searchQuery.trim().isEmpty) {
      return goals;
    }

    return goals.where((goal) {
      final subject = (goal['subject'] as String).toLowerCase();
      return subject.contains(searchQuery.trim().toLowerCase());
    }).toList();
  }

  // LOGIC: Calculates the total study hours for all goals.
  int get totalHours {
    return goals.fold(
      0,
      (total, goal) => total + (goal['hours'] as int),
    );
  }

  // LOGIC: Counts completed goals.
  int get completedGoals {
    return goals.where((goal) => goal['done'] == true).length;
  }

  // LOGIC: Counts goals that are not completed.
  int get remainingGoals {
    return goals.where((goal) => goal['done'] == false).length;
  }

  // LOGIC: Displays an error message.
  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // LOGIC: Opens or closes the search field.
  void toggleSearch() {
    setState(() {
      isSearching = !isSearching;

      if (!isSearching) {
        _searchController.clear();
        searchQuery = '';
      }
    });
  }

  // LOGIC: Changes a goal's completion status in Firebase.
  Future<void> toggleGoal(String id) async {
    final int index = goals.indexWhere((goal) => goal['id'] == id);

    if (index == -1) return;

    final bool newStatus = !(goals[index]['done'] as bool);

    try {
      await _databaseHelper.updateGoal(id, newStatus);

      if (!mounted) return;

      setState(() {
        goals[index]['done'] = newStatus;
      });
    } catch (error) {
      showError('Could not update the goal. Please try again.');
    }
  }

  // LOGIC: Deletes a selected goal from Firebase.
  Future<void> deleteGoal(String id) async {
    try {
      await _databaseHelper.deleteGoal(id);

      if (!mounted) return;

      setState(() {
        goals.removeWhere((goal) => goal['id'] == id);
      });
    } catch (error) {
      showError('Could not delete the goal. Please try again.');
    }
  }

  // LOGIC: Opens the Add Goal screen and saves the new goal.
  Future<void> addGoal() async {
    final newGoal = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddGoalScreen(),
      ),
    );

    if (!mounted || newGoal == null) {
      return;
    }

    try {
      final String id = await _databaseHelper.addGoal(
        newGoal['subject'] as String,
        newGoal['hours'] as int,
      );

      if (!mounted) return;

      setState(() {
        goals.add({
          'id': id,
          ...newGoal,
        });
      });
    } catch (error) {
      showError('Could not save your goal. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleGoals = filteredGoals;

    return Scaffold(
      backgroundColor: Colors.white,

      // STATIC: App bar with a search button.
      appBar: AppBar(
        title: isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.black87),
                decoration: const InputDecoration(
                  hintText: 'Search your goals...',
                  hintStyle: TextStyle(color: Colors.black45),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              )
            : const Text(
                'My Study Planner',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
        centerTitle: !isSearching,
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: isSearching ? 'Close search' : 'Search goals',
            icon: Icon(
              isSearching ? Icons.close : Icons.search,
              color: Colors.black87,
            ),
            onPressed: toggleSearch,
          ),
        ],
      ),

      // STATIC: Main screen content.
      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Study Goals',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Study smart and stay on track.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 20),

            // STATIC: Three statistics cards.
            // CONNECTION: Each card receives its value from all saved goals.
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Total Hours',
                    value: totalHours,
                    color: const Color(0xFF4F8790),
                    icon: Icons.access_time,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: StatCard(
                    title: 'Completed',
                    value: completedGoals,
                    color: const Color(0xFF729879),
                    icon: Icons.check_circle,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: StatCard(
                    title: 'Remaining',
                    value: remainingGoals,
                    color: const Color(0xFFC18B58),
                    icon: Icons.pending_actions,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              'Your Goals',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 12),

            // CONNECTION: Pull down here to reload goals from Firebase.
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : RefreshIndicator(
                      onRefresh: () => loadGoals(showLoading: false),
                      child: loadError != null
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height: 220,
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          loadError!,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        ElevatedButton(
                                          onPressed: loadGoals,
                                          child: const Text('Try Again'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : visibleGoals.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    SizedBox(
                                      height: 220,
                                      child: Center(
                                        child: Text(
                                          searchQuery.trim().isNotEmpty
                                              ? 'No goals found for "$searchQuery".'
                                              : 'No study goals yet.\nTap + to add your first goal.',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.black54,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  itemCount: visibleGoals.length,
                                  itemBuilder: (context, index) {
                                    final goal = visibleGoals[index];
                                    final String goalId =
                                        goal['id'] as String;
                                    final bool isDone =
                                        goal['done'] as bool;

                                    return Card(
                                      color: const Color(0xFFF3F6F3),
                                      elevation: 0,
                                      margin:
                                          const EdgeInsets.only(bottom: 10),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      child: ListTile(
                                        // CONNECTION: Tapping the goal marks it complete.
                                        onTap: () => toggleGoal(goalId),

                                        // CONNECTION: Checkbox updates the goal status.
                                        leading: Checkbox(
                                          value: isDone,
                                          activeColor:
                                              const Color(0xFF729879),
                                          onChanged: (_) =>
                                              toggleGoal(goalId),
                                        ),

                                        title: Text(
                                          goal['subject'] as String,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            decoration: isDone
                                                ? TextDecoration.lineThrough
                                                : TextDecoration.none,
                                            color: isDone
                                                ? Colors.grey
                                                : Colors.black87,
                                          ),
                                        ),

                                        subtitle: Text(
                                          '${goal['hours']} study hours',
                                          style: const TextStyle(
                                            color: Colors.black54,
                                          ),
                                        ),

                                        // CONNECTION: Deletes the goal from Firebase.
                                        trailing: IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.redAccent,
                                          ),
                                          onPressed: () =>
                                              deleteGoal(goalId),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                    ),
            ),
          ],
        ),
      ),

      // CONNECTION: Opens the Add Goal screen.
      floatingActionButton: FloatingActionButton(
        onPressed: addGoal,
        backgroundColor: const Color(0xFF376B68),
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}

// STATIC: Screen for creating a new study goal.
class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {

  // LOGIC: Controllers read the information entered by the user.
  final TextEditingController _subjectController =
      TextEditingController();

  final TextEditingController _hoursController =
      TextEditingController();

  // LOGIC: Identifies and validates the form.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // LOGIC: Checks the form and returns the new goal.
  void saveGoal() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final newGoal = {
      'subject': _subjectController.text.trim(),
      'hours': int.parse(_hoursController.text.trim()),
      'done': false,
    };

    // CONNECTION: Sends the new goal back to the home screen.
    Navigator.pop(context, newGoal);
  }

  // LOGIC: Releases controllers when the screen is closed.
  @override
  void dispose() {
    _subjectController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // STATIC: Add Goal app bar.
      appBar: AppBar(
        title: const Text(
          'Add New Goal',
          style: TextStyle(color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),

      // STATIC: Add Goal form layout.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Create A Study Goal',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 25),

              // STATIC: Subject input field.
              TextFormField(
                controller: _subjectController,
                style: const TextStyle(color: Colors.black87),

                decoration: InputDecoration(
                  labelText: 'Subject or Goal Name',
                  labelStyle: const TextStyle(color: Colors.black54),
                  hintText: 'Example: Flutter Programming',
                  hintStyle: const TextStyle(color: Colors.black38),

                  prefixIcon: const Icon(
                    Icons.book,
                    color: Colors.black54,
                  ),

                  filled: true,
                  fillColor: const Color(0xFFF3F6F3),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                // LOGIC: Checks that the subject is not empty.
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a subject name';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              // STATIC: Study hours input field.
              TextFormField(
                controller: _hoursController,
                keyboardType: TextInputType.number,

                // CONNECTION: Allows digits only in the hours field.
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],

                style: const TextStyle(color: Colors.black87),

                decoration: InputDecoration(
                  labelText: 'Study Hours',
                  labelStyle: const TextStyle(color: Colors.black54),
                  hintText: 'Example: 3',
                  hintStyle: const TextStyle(color: Colors.black38),

                  prefixIcon: const Icon(
                    Icons.access_time,
                    color: Colors.black54,
                  ),

                  filled: true,
                  fillColor: const Color(0xFFF3F6F3),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                // LOGIC: Checks that hours are greater than zero.
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the study hours';
                  }

                  final hours = int.tryParse(value.trim());

                  if (hours == null || hours <= 0) {
                    return 'Enter a number greater than zero';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              // STATIC: Cancel and Save buttons.
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      // CONNECTION: Closes the form without saving.
                      onPressed: () {
                        Navigator.pop(context);
                      },

                      child: const Text('Cancel'),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton(
                      // CONNECTION: Validates and returns the new goal.
                      onPressed: saveGoal,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF376B68),
                        foregroundColor: Colors.white,

                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),

                      child: const Text('Save Goal'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
