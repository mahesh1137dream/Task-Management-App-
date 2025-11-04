import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:task_master_app/models/task_model.dart';
import '../providers/task_provider.dart';
import 'package:uuid/uuid.dart';
import 'dart:ui';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Set<String> _selectedTaskIds = {};
  final uuid = const Uuid();

  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).loadTasks().then((_) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      });
    });
  }

  void _addTask(BuildContext context, String taskText) {
    if (taskText.isNotEmpty) {
      final newTask = TaskModel(
        id: uuid.v4(),
        title: taskText,
        description: '',
        createdAt: DateTime.now(),
        status: TaskStatus.todo,
      );
      Provider.of<TaskProvider>(context, listen: false).addTask(newTask);
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Task added"),
          backgroundColor: Color(0xFF1BFFFF),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showAddTaskSheet(BuildContext context) {
    final TextEditingController addController = TextEditingController();
    final screenSize = MediaQuery.of(context).size;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1e1e2d),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.all(screenSize.width * 0.06),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade700,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              SizedBox(height: screenSize.height * 0.03),
              Text(
                "Add New Task",
                style: TextStyle(
                    fontSize: screenSize.width * 0.055,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              SizedBox(height: screenSize.height * 0.025),
              TextField(
                controller: addController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "What do you need to do?",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.2),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF1BFFFF)),
                  ),
                ),
                onSubmitted: (value) {
                   _addTask(context, value.trim());
                   Navigator.pop(ctx);
                },
              ),
              SizedBox(height: screenSize.height * 0.025),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1BFFFF),
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(
                        vertical: screenSize.height * 0.02),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final taskText = addController.text.trim();
                    _addTask(context, taskText);
                    Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.add_task),
                  label: Text(
                    "Add Task",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: screenSize.width * 0.04,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteTask(String id) {
    Provider.of<TaskProvider>(context, listen: false).deleteTask(id);
    setState(() {
      _selectedTaskIds.remove(id);
    });
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Task deleted"),
        backgroundColor: Colors.redAccent,
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _deleteSelectedTasks() {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    for (var id in _selectedTaskIds) {
      taskProvider.deleteTask(id);
    }
    setState(() {
      _selectedTaskIds.clear();
    });
    HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Selected tasks deleted"),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  void _editTask(BuildContext context, String id, String currentTitle) {
    HapticFeedback.lightImpact();
    final TextEditingController editController = TextEditingController(
      text: currentTitle,
    );
    final screenSize = MediaQuery.of(context).size;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1e1e2d),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.all(screenSize.width * 0.06),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade700,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              SizedBox(height: screenSize.height * 0.03),
              Text(
                "Edit Task",
                style: TextStyle(
                    fontSize: screenSize.width * 0.055,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              SizedBox(height: screenSize.height * 0.025),
              TextField(
                controller: editController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Enter new task",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.2),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF1BFFFF)),
                  ),
                ),
              ),
              SizedBox(height: screenSize.height * 0.025),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text("Cancel",
                          style: TextStyle(color: Colors.grey)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1BFFFF),
                        foregroundColor: Colors.black,
                        padding: EdgeInsets.symmetric(
                            vertical: screenSize.height * 0.015),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final newText = editController.text.trim();
                        if (newText.isNotEmpty) {
                          Provider.of<TaskProvider>(
                            context,
                            listen: false,
                          ).updateTask(id, newText);
                          Navigator.pop(ctx);
                          HapticFeedback.lightImpact();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Task updated"),
                              backgroundColor: Color(0xFF1BFFFF),
                            ),
                          );
                        }
                      },
                      child: Text(
                        "Update",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: screenSize.width * 0.04,
                        ),
                      ),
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

  void _showInfoSheet(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    const String githubUrl = "https://github.com/mahesh1137dream";

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1e1e2d),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.all(screenSize.width * 0.06),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade700,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            SizedBox(height: screenSize.height * 0.03),
            Text(
              "About Task Management",
              style: TextStyle(
                  fontSize: screenSize.width * 0.055,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            SizedBox(height: screenSize.height * 0.02),
            Text(
              "This app is a modern task manager built with Flutter & Provider.",
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: screenSize.width * 0.038,
                  color: Colors.grey.shade400),
            ),
            SizedBox(height: screenSize.height * 0.03),
            ListTile(
              leading: Icon(Icons.code_rounded,
                  color: Colors.white.withOpacity(0.7)),
              title: const Text(
                "View Source Code",
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                "github.com/mahesh1137dream",
                style: TextStyle(color: Colors.white.withOpacity(0.5)),
              ),
              trailing:
                  const Icon(Icons.open_in_new, color: Color(0xFF1BFFFF)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.white.withOpacity(0.2)),
              ),
              onTap: () {
                HapticFeedback.lightImpact();
                _launchURL(githubUrl);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Could not open link"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF2E3192),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "Task Management",
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: screenSize.width * 0.06),
        ),
        centerTitle: true,
        actions: [
          Tooltip(
            message: "About",
            child: IconButton(
              icon: Icon(Icons.info_outline_rounded,
                  color: Colors.white.withOpacity(0.7)),
              onPressed: () => _showInfoSheet(context),
            ),
          ),
          if (_selectedTaskIds.isNotEmpty)
            Tooltip(
              message: "Delete Selected",
              child: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: _deleteSelectedTasks,
              ),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2E3192),
              Color(0xFF1BFFFF),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildPageIndicator(screenSize),
              const SizedBox(height: 10),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      )
                    : PageView(
                        controller: _pageController,
                        onPageChanged: (index) {
                          setState(() {
                            _currentPage = index;
                          });
                        },
                        children: [
                          _TaskList(
                            status: TaskStatus.todo,
                            title: "To Do",
                            selectedTaskIds: _selectedTaskIds,
                            onEdit: _editTask,
                            onSelect: _toggleSelection,
                            onDelete: _deleteTask,
                          ),
                          _TaskList(
                            status: TaskStatus.inProgress,
                            title: "In Progress",
                            selectedTaskIds: _selectedTaskIds,
                            onEdit: _editTask,
                            onSelect: _toggleSelection,
                            onDelete: _deleteTask,
                          ),
                          _TaskList(
                            status: TaskStatus.done,
                            title: "Done",
                            selectedTaskIds: _selectedTaskIds,
                            onEdit: _editTask,
                            onSelect: _toggleSelection,
                            onDelete: _deleteTask,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskSheet(context),
        backgroundColor: const Color(0xFF1BFFFF),
        foregroundColor: Colors.black,
        tooltip: "Add Task",
        elevation: 4.0,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  void _toggleSelection(String taskId) {
    HapticFeedback.lightImpact();
    setState(() {
      if (_selectedTaskIds.contains(taskId)) {
        _selectedTaskIds.remove(taskId);
      } else {
        _selectedTaskIds.add(taskId);
      }
    });
  }

  Widget _buildPageIndicator(Size screenSize) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        bool isActive = _currentPage == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: screenSize.height * 0.01,
          width:
              isActive ? screenSize.width * 0.06 : screenSize.width * 0.02,
          decoration: BoxDecoration(
            color: isActive
                ? const Color(0xFF1BFFFF)
                : Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
        );
      }),
    );
  }
}

class _TaskList extends StatelessWidget {
  final TaskStatus status;
  final String title;
  final Set<String> selectedTaskIds;
  final Function(BuildContext, String, String) onEdit;
  final Function(String) onSelect;
  final Function(String) onDelete;

  const _TaskList({
    required this.status,
    required this.title,
    required this.selectedTaskIds,
    required this.onEdit,
    required this.onSelect,
    required this.onDelete,
  });

  void _handleDrop(BuildContext context, TaskModel task) {
    if (task.status != status) {
      Provider.of<TaskProvider>(
        context,
        listen: false,
      ).updateTaskStatus(task.id, status);
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Task moved to '$title'"),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = Provider.of<TaskProvider>(context).getTasksByStatus(status);
    final screenSize = MediaQuery.of(context).size;

    return DragTarget<TaskModel>(
      onAccept: (task) => _handleDrop(context, task),
      builder: (context, candidateData, rejectedData) {
        bool isTargeted = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color:
                isTargeted ? Colors.white.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.symmetric(horizontal: screenSize.width * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "$title (${tasks.length})",
                style: TextStyle(
                  fontSize: screenSize.width * 0.045,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Lottie.asset(
                              'assets/animations/Task_Done.json',
                              height: screenSize.height * 0.25,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(height: screenSize.height * 0.02),
                            Text(
                              "No tasks in '$title'",
                              style: TextStyle(
                                fontSize: screenSize.width * 0.04,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.only(
                          bottom: screenSize.height * 0.1,
                        ),
                        itemCount: tasks.length,
                        itemBuilder: (ctx, index) {
                          final task = tasks[index];
                          final isSelected = selectedTaskIds.contains(
                            task.id,
                          );

                          return Dismissible(
                            key: Key(task.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (direction) {
                              onDelete(task.id);
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              margin: const EdgeInsets.only(bottom: 10.0),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    color: Colors.white,
                                  ),
                                  Text(
                                    "Delete",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            child: _TaskCard(
                              task: task,
                              isSelected: isSelected,
                              onEdit:
                                  () => onEdit(context, task.id, task.title),
                              onSelect: () => onSelect(task.id),
                              onMoveForward: (task.status == TaskStatus.done)
                                  ? null
                                  : () {
                                      TaskStatus nextStatus;
                                      if (task.status == TaskStatus.todo) {
                                        nextStatus = TaskStatus.inProgress;
                                      } else {
                                        nextStatus = TaskStatus.done;
                                      }
                                      
                                      Provider.of<TaskProvider>(context, listen: false)
                                          .updateTaskStatus(task.id, nextStatus);

                                      HapticFeedback.lightImpact();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Task moved to '${nextStatus.toString().split('.').last}'"
                                          ),
                                          backgroundColor: Colors.green,
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskModel task;
  final bool isSelected;
  final VoidCallback onEdit;
  final VoidCallback onSelect;
  final VoidCallback? onMoveForward;

  const _TaskCard({
    required this.task,
    required this.isSelected,
    required this.onEdit,
    required this.onSelect,
    this.onMoveForward,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return LongPressDraggable<TaskModel>(
      data: task,
      feedback: Opacity(
        opacity: 0.8,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: screenSize.width - (screenSize.width * 0.08 + 32),
            padding: EdgeInsets.all(screenSize.width * 0.04),
            decoration: BoxDecoration(
              color: const Color(0xFF1BFFFF).withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              task.title,
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: screenSize.width * 0.04,
              ),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: _buildCardContent(context)),
      child: _buildCardContent(context),
    );
  }

  Widget _buildCardContent(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: EdgeInsets.all(screenSize.width * 0.04),
            decoration: BoxDecoration(
              color:
                  isSelected
                      ? const Color(0xFF1BFFFF).withOpacity(0.4)
                      : Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isSelected
                        ? const Color(0xFF1BFFFF)
                        : Colors.white.withOpacity(0.2),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onSelect,
                  child: Icon(
                    isSelected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color:
                        isSelected ? const Color(0xFF1BFFFF) : Colors.white70,
                    size: screenSize.width * 0.06,
                  ),
                ),
                SizedBox(width: screenSize.width * 0.03),
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: screenSize.width * 0.04,
                      color: Colors.white,
                      decoration:
                          task.status == TaskStatus.done
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                      decorationColor: Colors.white70,
                      decorationThickness: 2.0,
                    ),
                  ),
                ),
                SizedBox(width: screenSize.width * 0.02),
                Tooltip(
                  message: "Edit Task",
                  child: InkWell(
                    onTap: onEdit,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: EdgeInsets.all(screenSize.width * 0.01),
                      child: Icon(
                        Icons.edit_note,
                        color: Colors.white,
                        size: screenSize.width * 0.08,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: screenSize.width * 0.01),
                if (onMoveForward != null)
                  Tooltip(
                    message: "Move to Next Step",
                    child: InkWell(
                      onTap: onMoveForward,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: EdgeInsets.all(screenSize.width * 0.01),
                        child: Icon(
                          Icons.arrow_circle_right_outlined,
                          color: Colors.white,
                          size: screenSize.width * 0.08,
                        ),
                      ),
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
