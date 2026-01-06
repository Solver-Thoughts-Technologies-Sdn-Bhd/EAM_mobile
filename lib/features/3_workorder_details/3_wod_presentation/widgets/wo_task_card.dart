import 'package:eam/features/12_workorder_task/data/workorder_task.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../12_workorder_task/presentation/bloc/work_order_task_cubit.dart';
import '../../1_wod_domain/workorder_update_api.dart';

enum TaskType {
  numberField,
  multipleChoice,
  meterReading,
  subTaskStatus,
  textField,
  unknown
}

TaskType getTaskType(WorkOrderTask task) {
  if (task.taskTypeName == 'Number field') return TaskType.numberField;
  if (task.taskTypeName == 'Multiple Choice') return TaskType.multipleChoice;
  if (task.taskTypeName == 'Meter Reading') return TaskType.meterReading;
  if (task.taskTypeName == 'Sub-task-status') return TaskType.subTaskStatus;
  if (task.taskTypeName == 'Text') return TaskType.textField;
  return TaskType.unknown;
}

class TasksCard extends StatefulWidget {
  final WorkOrderTaskCubit cubit;
  final String workOrderId;

  const TasksCard({
    super.key,
    required this.cubit,
    required this.workOrderId,
  });

  @override
  State<TasksCard> createState() => _TasksCardState();
}

class _TasksCardState extends State<TasksCard> {
  // Controllers for different input types
  Map<int, TextEditingController> textControllers = {};
  Map<int, TextEditingController> numberControllers = {};
  Map<int, TextEditingController> meterReadingControllers = {};
  Map<int, String?> multipleChoiceValues = {};

  @override
  void initState() {
    widget.cubit.fetchWorkOrderTasks(widget.workOrderId);
    super.initState();
  }

  @override
  void dispose() {
    // Dispose all text controllers
    textControllers.values.forEach((controller) => controller.dispose());
    numberControllers.values.forEach((controller) => controller.dispose());
    meterReadingControllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<int> segmentedControlGroupValues = [];

    return GestureDetector(
      child: BlocProvider(
        create: (context) => WorkOrderTaskCubit(),
        child: BlocBuilder<WorkOrderTaskCubit, WorkOrderTaskState>(
          bloc: widget.cubit,
          builder: (context, state) {
            if (state is WorkOrderTaskLoadingState) {
              Widget loadingIndicator = tasksUIHelper(
                child: const CupertinoActivityIndicator(),
              );
              return loadingIndicator;
            }

            if (state is WorkOrderTaskLoadedState) {
              segmentedControlGroupValues = List.generate(
                  state.workOrderTasks.length,
                      (index) => getSegmentValueFromTaskStatus(
                      state.workOrderTasks[index].taskStatus));

              List completed = state.workOrderTasks
                  .where((element) => element.taskStatus == "Complete")
                  .toList();

              return tasksCard(completed, state, segmentedControlGroupValues);
            } else {
              Widget noTaskWidget = tasksUIHelper(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(
                        top: 16.0, bottom: 8, left: 16, right: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Tasks",
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "No Tasks Available",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ),
              );
              return noTaskWidget;
            }
          },
        ),
      ),
      onTap: () {
        buildShowCupertinoModalPopup(context, segmentedControlGroupValues);
      },
    );
  }

  Widget tasksCard(List<dynamic> completed, WorkOrderTaskLoadedState state,
      List<int> segmentedControlGroupValues) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: const BorderSide(color: Colors.grey, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
                top: 16.0, bottom: 8, left: 16, right: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Tasks", style: TextStyle(color: Colors.grey.shade600)),
                const SizedBox(height: 10),
                Text(
                  "${getTaskCompletionStatus(state.workOrderTasks)} Complete:${getAverageCompletionPercentage(state.workOrderTasks).toStringAsFixed(0)}%",
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 5),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String getTaskCompletionStatus(List<WorkOrderTask> tasks) {
    if (tasks.isEmpty) return "0/0";
    int totalTasks = tasks.length;
    int completedCount =
        tasks.where((task) => task.taskStatus == "Complete").length;
    return "$completedCount/$totalTasks";
  }

  double getAverageCompletionPercentage(List<WorkOrderTask> tasks) {
    if (tasks.isEmpty) return 0.0;
    double totalPercentage = 0;
    for (var task in tasks) {
      if (task.taskStatus == "Complete") {
        totalPercentage += 100;
      }
    }
    return totalPercentage / tasks.length;
  }

  Widget tasksUIHelper({required Widget child}) {
    return SizedBox(
      height: 100,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
          side: const BorderSide(color: Colors.grey, width: 1.0),
        ),
        child: child,
      ),
    );
  }

  Future<dynamic> buildShowCupertinoModalPopup(
      BuildContext context, List<int> segmentedControlGroupValues) {
    return showCupertinoModalPopup(
      context: context,
      builder: (BuildContext builder) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Card(
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.zero,
                      bottomRight: Radius.zero)),
              child: CupertinoPopupSurface(
                child: Container(
                  color: CupertinoColors.white,
                  alignment: Alignment.center,
                  width: double.infinity,
                  height: 730,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close),
                            ),
                            const Text(
                              "Tasks",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 50)
                          ],
                        ),
                        const Divider(thickness: 1.5),
                        Expanded(
                          child: BlocConsumer<WorkOrderTaskCubit,
                              WorkOrderTaskState>(
                            bloc: widget.cubit,
                            listener: (context, state) {
                              if (state is WorkOrderTaskErrorState) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(state.error),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                            builder: (context, state) {
                              if (state is WorkOrderTaskLoadingState) {
                                return const Center(
                                    child: CupertinoActivityIndicator());
                              }
                              if (state is WorkOrderTaskLoadedState) {
                                // Initialize controllers for tasks
                                _initializeControllers(state.workOrderTasks);

                                return ListView.separated(
                                  itemCount: state.workOrderTasks.length,
                                  itemBuilder: (BuildContext context, int index) {
                                    final task = state.workOrderTasks[index];
                                    final taskType = getTaskType(task);


                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          _buildTaskHeader(task, index),
                                          const SizedBox(height: 15),

                                          // Conditional UI based on task type
                                          _buildTaskInputWidget(
                                            task,
                                            taskType,
                                            index,
                                            segmentedControlGroupValues,
                                            setModalState,
                                            state,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  separatorBuilder: (context, index) =>
                                  const Divider(),
                                );
                              }
                              return const Center(
                                  child: Text('No tasks available'));
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _initializeControllers(List<WorkOrderTask> tasks) {
    for (int i = 0; i < tasks.length; i++) {
      final task = tasks[i];
      final taskType = getTaskType(task);

      // Initialize text controllers only once
      if (taskType == TaskType.textField && !textControllers.containsKey(i)) {
        textControllers[i] = TextEditingController(text: task.textValue ?? '');
      }
      if (taskType == TaskType.numberField &&
          !numberControllers.containsKey(i)) {
        numberControllers[i] = TextEditingController(
            text: task.numberValue?.toString() ?? '');
      }
      if (taskType == TaskType.meterReading &&
          !meterReadingControllers.containsKey(i)) {
        meterReadingControllers[i] = TextEditingController(
            text: task.currentReading?.toString() ?? '');
      }
      if (taskType == TaskType.multipleChoice &&
          !multipleChoiceValues.containsKey(i)) {
        multipleChoiceValues[i] = task.selectedChoices;
      }
    }
  }

  Widget _buildTaskHeader(WorkOrderTask task, int index) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "${task.taskNo}.${task.taskName}",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                "Type: ${task.taskTypeName ?? 'Unknown'}",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.image_outlined, color: Colors.grey.shade400),
            ),
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.note_outlined, color: Colors.grey.shade400),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildTaskInputWidget(
      WorkOrderTask task,
      TaskType taskType,
      int index,
      List<int> segmentedControlGroupValues,
      StateSetter setModalState,
      WorkOrderTaskLoadedState state,
      ) {
    switch (taskType) {
      case TaskType.subTaskStatus:
        return _buildSubTaskStatusWidget(
          task,
          index,
          segmentedControlGroupValues,
          setModalState,
          state,
        );

      case TaskType.textField:
        return _buildTextFieldWidget(task, index, state);

      case TaskType.numberField:
        return _buildNumberFieldWidget(task, index, state);

      case TaskType.meterReading:
        return _buildMeterReadingWidget(task, index, state);

      case TaskType.multipleChoice:
        return _buildMultipleChoiceWidget(task, index, setModalState, state);

      default:
        return _buildSubTaskStatusWidget(
          task,
          index,
          segmentedControlGroupValues,
          setModalState,
          state,
        );
    }
  }

  // SubTaskStatus Widget
  Widget _buildSubTaskStatusWidget(
      WorkOrderTask task,
      int index,
      List<int> segmentedControlGroupValues,
      StateSetter setModalState,
      WorkOrderTaskLoadedState state,
      ) {
    final Map<int, Widget> myTabs = <int, Widget>{
      0: const Text("Open"),
      1: const Text("On Hold"),
      2: const Text("In Progress"),
      3: const Text("Complete")
    };

    return CupertinoSlidingSegmentedControl<int>(
      groupValue: segmentedControlGroupValues[index],
      children: myTabs,
      onValueChanged: (int? newValue) {
        if (newValue != null) {
          setModalState(() {
            segmentedControlGroupValues[index] = newValue;
          });

          _updateTaskStatusInAPI(task, getStatusFromSegment(newValue), null);
        }
      },
    );
  }

  // Text Field Widget
  Widget _buildTextFieldWidget(
      WorkOrderTask task, int index, WorkOrderTaskLoadedState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CupertinoTextField(
          controller: textControllers[index],
          placeholder: 'Enter text value',
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: CupertinoButton(
            color: CupertinoColors.activeBlue,
            padding: const EdgeInsets.symmetric(vertical: 12),
            onPressed: () {
              final textValue = textControllers[index]?.text ?? '';
              _updateTaskStatusInAPI(task, 'Complete', {
                'textValue': textValue,
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Text value saved'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Save',style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }

  // Number Field Widget
  Widget _buildNumberFieldWidget(
      WorkOrderTask task, int index, WorkOrderTaskLoadedState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CupertinoTextField(
          controller: numberControllers[index],
          placeholder: 'Enter number value',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: CupertinoButton(
            color: CupertinoColors.activeBlue,
            padding: const EdgeInsets.symmetric(vertical: 12),
            onPressed: () {
              final numberValue =
                  int.tryParse(numberControllers[index]?.text ?? '') ?? 0;
              _updateTaskStatusInAPI(task,'Complete', {
                'numberValue': numberValue,
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Number value saved'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Save',style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }

  // Meter Reading Widget
  Widget _buildMeterReadingWidget(
      WorkOrderTask task, int index, WorkOrderTaskLoadedState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CupertinoTextField(
          controller: meterReadingControllers[index],
          placeholder: 'Enter meter reading',
          keyboardType: TextInputType.number,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: CupertinoButton(
            color: CupertinoColors.activeBlue,
            padding: const EdgeInsets.symmetric(vertical: 12),
            onPressed: () {
              final reading =
                  int.tryParse(meterReadingControllers[index]?.text ?? '') ?? 0;
              _updateTaskStatusInAPI(task, 'Complete', {
                'currentReading': reading,
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Meter reading saved'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Save',style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }

  // Multiple Choice Widget
  Widget _buildMultipleChoiceWidget(WorkOrderTask task, int index,
      StateSetter setModalState, WorkOrderTaskLoadedState state) {
    final choices = task.listOfChoices ?? [];
    final choices1 = task.multipleChoice ?? [];
    final choices2 = task.listOfSelectedChoices ?? [];

    print("choices${choices1}");
    print("choices${choices2}");

    if (choices.isEmpty) {
      return const Text(
        'No choices available',
        style: TextStyle(color: Colors.grey),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...choices.map((choice) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: GestureDetector(
              onTap: () {
                setModalState(() {
                  multipleChoiceValues[index] = choice;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: multipleChoiceValues[index] == choice
                        ? CupertinoColors.activeBlue
                        : Colors.grey,
                    width: multipleChoiceValues[index] == choice ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  color: multipleChoiceValues[index] == choice
                      ? CupertinoColors.activeBlue.withOpacity(0.1)
                      : Colors.transparent,
                ),
                child: Row(
                  children: [
                    Icon(
                      multipleChoiceValues[index] == choice
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: multipleChoiceValues[index] == choice
                          ? CupertinoColors.activeBlue
                          : Colors.grey,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(choice)),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: CupertinoButton(
            color: CupertinoColors.activeBlue,
            padding: const EdgeInsets.symmetric(vertical: 12),
            onPressed: () {
              final selectedChoice = multipleChoiceValues[index];
              if (selectedChoice != null) {
                _updateTaskStatusInAPI(task,'Complete', {
                  'listOfChoices':task.listOfChoices,
                  'multipleChoice':selectedChoice,
                  'selectedChoices':selectedChoice,
                  'listOfSelectedChoices':[selectedChoice]
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Choice saved'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please select a choice'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            child: const Text('Save',style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }

  // API Update Function
  void _updateTaskStatusInAPI(
      WorkOrderTask task, String status, Map<String, dynamic>? additionalData) {
    WorkOrderStatusUpdateApi.updateWorkOrderTaskStatus(
      taskId: task.id!,
      status: status,
      workOrderId: task.workOrderId!,
      currentReading: task.currentReading ?? 0,
      meterId: task.meterId ?? '9b6dfe7d-eac9-4efe-ab75-cb7147cf29bd',
      additionalData: additionalData,
    ).then((message) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
        ),
      );
      // Refresh tasks after update
      widget.cubit.fetchWorkOrderTasks(widget.workOrderId);
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update: $error'),
          backgroundColor: Colors.red,
        ),
      );
    });
  }

  String getStatusFromSegment(int segmentValue) {
    switch (segmentValue) {
      case 0:
        return "Open";
      case 1:
        return "OnHold";
      case 2:
        return "InProgress";
      case 3:
        return "Complete";
      default:
        return "Open";
    }
  }

  int getSegmentValueFromTaskStatus(String? taskStatus) {
    switch (taskStatus) {
      case "Open":
        return 0;
      case "OnHold":
        return 1;
      case "InProgress":
        return 2;
      case "Complete":
        return 3;
      default:
        return 0;
    }
  }
}