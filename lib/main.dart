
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
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'My Study Planner',
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          scaffoldBackgroundColor: const Color.fromARGB(255, 248, 246, 246),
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

// STATIC: Reusable card for displaying statistics.
class StatCard extends StatelessWidget {
  final String title;
  final int value;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F6F3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ],
        ),
      );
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
  final List<Map<String, dynamic>> goals = [];
  final TextEditingController _searchController = TextEditingController();
  bool isSearching = false, isLoading = true;
  String searchQuery = '';
  String? loadError;

  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // LOGIC: Loads saved goals from Firebase; refresh keeps the list visible.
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
        goals
          ..clear()
          ..addAll(savedGoals);
        isLoading = false;
        loadError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        loadError = 'Could not load your goals. Please try again.';
      });
    }
  }

  // LOGIC: Filters goals by the entered search text.
  List<Map<String, dynamic>> get filteredGoals => searchQuery.trim().isEmpty
      ? goals
      : goals
          .where((goal) => (goal['subject'] as String)
              .toLowerCase()
              .contains(searchQuery.trim().toLowerCase()))
          .toList();

  // LOGIC: Calculates statistics from all saved goals.
  int get totalHours =>
      goals.fold(0, (sum, goal) => sum + (goal['hours'] as int));
  int get completedGoals =>
      goals.where((goal) => goal['done'] == true).length;
  int get remainingGoals =>
      goals.where((goal) => goal['done'] == false).length;

  void showError(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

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
    final index = goals.indexWhere((goal) => goal['id'] == id);
    if (index == -1) return;
    final newStatus = !(goals[index]['done'] as bool);

    try {
      await _databaseHelper.updateGoal(id, newStatus);
      if (!mounted) return;
      setState(() => goals[index]['done'] = newStatus);
    } catch (_) {
      showError('Could not update the goal. Please try again.');
    }
  }

  // LOGIC: Deletes a selected goal from Firebase.
  Future<void> deleteGoal(String id) async {
    try {
      await _databaseHelper.deleteGoal(id);
      if (!mounted) return;
      setState(() => goals.removeWhere((goal) => goal['id'] == id));
    } catch (_) {
      showError('Could not delete the goal. Please try again.');
    }
  }

  // LOGIC: Opens the Add Goal screen and saves the new goal.
  Future<void> addGoal() async {
    final newGoal = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddGoalScreen()),
    );
    if (!mounted || newGoal == null) return;

    try {
      final id = await _databaseHelper.addGoal(
        newGoal['subject'] as String,
        newGoal['hours'] as int,
      );
      if (!mounted) return;
      setState(() => goals.add({'id': id, ...newGoal}));
    } catch (_) {
      showError('Could not save your goal. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleGoals = filteredGoals;

    return Scaffold(
      backgroundColor: Colors.white,
      // STATIC: App bar with search button.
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
                onChanged: (value) => setState(() => searchQuery = value),
              )
            : const Text(
                'My Study Planner',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.black87),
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Total Hours',
                    value: totalHours,
                    color: const Color(0xFF4F8790),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    title: 'Completed',
                    value: completedGoals,
                    color: const Color(0xFF729879),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    title: 'Remaining',
                    value: remainingGoals,
                    color: const Color(0xFFC18B58),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            const Text(
              'My Study Goals',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            const SizedBox(height: 12),
            // CONNECTION: Pull down to reload goals from Firebase.
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () => loadGoals(showLoading: false),
                      child: loadError != null
                          ? ListView(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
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
                                              color: Colors.black54),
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
                                              fontSize: 16),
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
                                    final id = goal['id'] as String;
                                    final isDone = goal['done'] as bool;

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
                                        // CONNECTION: Tap a goal or checkbox to mark it complete.
                                        onTap: () => toggleGoal(id),
                                        leading: Checkbox(
                                          value: isDone,
                                          activeColor:
                                              const Color(0xFF729879),
                                          onChanged: (_) => toggleGoal(id),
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
                                              color: Colors.black54),
                                        ),
                                        // CONNECTION: Deletes the goal from Firebase.
                                        trailing: IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.redAccent,
                                          ),
                                          onPressed: () => deleteGoal(id),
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
        child: const Icon(Icons.add, color: Colors.white),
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
  final _subjectController = TextEditingController();
  final _hoursController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // LOGIC: Validates the form and returns the new goal.
  void saveGoal() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, {
      'subject': _subjectController.text.trim(),
      'hours': int.parse(_hoursController.text.trim()),
      'done': false,
    });
  }

  // LOGIC: Releases controllers when the screen is closed.
  @override
  void dispose() {
    _subjectController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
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
                      color: Colors.black87),
                ),
                const SizedBox(height: 25),
                // STATIC: Subject input field.
                TextFormField(
                  controller: _subjectController,
                  style: const TextStyle(color: Colors.black87),
                  decoration: InputDecoration(
                    labelText: 'Enter Subject',
                    labelStyle:
                        const TextStyle(color: Colors.black54),
                    hintStyle:
                        const TextStyle(color: Colors.black38),
                   
                    filled: true,
                    fillColor: const Color(0xFFF3F6F3),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  // LOGIC: Checks that the subject is not empty.
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Please enter a subject name'
                          : null,
                ),
                const SizedBox(height: 20),
                // STATIC: Study hours input field.
                TextFormField(
                  controller: _hoursController,
                  keyboardType: TextInputType.number,
                  // CONNECTION: Allows digits only in the hours field.
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly
                  ],
                  style: const TextStyle(color: Colors.black87),
                  decoration: InputDecoration(
                    labelText: 'Hours',
                    labelStyle:
                        const TextStyle(color: Colors.black54),
                    hintText: 'Example: 3',
                    hintStyle:
                        const TextStyle(color: Colors.black38),
                   
                    filled: true,
                    fillColor: const Color(0xFFF3F6F3),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  // LOGIC: Checks that hours are greater than zero.
                  validator: (value) {
                    final hours = int.tryParse(value?.trim() ?? '');
                    if (hours == null) {
                      return 'Please enter the study hours';
                    }
                    if (hours <= 0) {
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
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        // CONNECTION: Validates and returns the new goal.
                        onPressed: saveGoal,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 6, 6, 6),
                          foregroundColor: const Color.fromARGB(255, 248, 246, 246),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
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
