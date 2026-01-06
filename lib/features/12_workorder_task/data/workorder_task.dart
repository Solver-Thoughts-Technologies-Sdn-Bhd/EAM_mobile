import 'dart:convert';

WorkOrderTask workOrderTaskFromJson(String str) => WorkOrderTask.fromJson(json.decode(str));

String workOrderTaskToJson(WorkOrderTask data) => json.encode(data.toJson());

class WorkOrderTask {
  final String? workOrderName;
  final String? taskTypeName;
  final String? taskTypeId;
  final String? workOrderId;
  final String? meterId;
  final String? taskName;
  final String? taskNo;
  final String? description;
  final String? sequenceNo;
  final double? taskDuration;
  final DateTime? actualStartDate;
  final DateTime? actualEndDate;
  final DateTime? targetStartDate;
  final DateTime? targetEndDate;
  final DateTime? plannedStartDate;
  final DateTime? plannedEndDate;
  final int? currentReading;
  final String? taskStatus;
  final String? dataInputTimeOfCompletion;
  final String? id;
  final bool? isActive;
  final bool? isDeleted;
  final DateTime? createdDate;
  final String? formattedSummary;

  // Additional fields for different task types
  final String? textValue;
  final double? numberValue;
  final String? multipleChoice;
  final String? selectedChoices;
  final bool? isMultipleChoice;
  final List<String>? listOfChoices;
  final List<String>? listOfSelectedChoices;
  final double? completionPercentage;
  final String? operationsFeedback;

  WorkOrderTask({
    this.workOrderName,
    this.taskTypeName,
    this.taskTypeId,
    this.workOrderId,
    this.meterId,
    this.taskName,
    this.taskNo,
    this.description,
    this.sequenceNo,
    this.taskDuration,
    this.actualStartDate,
    this.actualEndDate,
    this.targetStartDate,
    this.targetEndDate,
    this.plannedStartDate,
    this.plannedEndDate,
    this.currentReading,
    this.taskStatus,
    this.dataInputTimeOfCompletion,
    this.id,
    this.isActive,
    this.isDeleted,
    this.createdDate,
    this.formattedSummary,
    this.textValue,
    this.numberValue,
    this.multipleChoice,
    this.selectedChoices,
    this.isMultipleChoice,
    this.listOfChoices,
    this.listOfSelectedChoices,
    this.completionPercentage,
    this.operationsFeedback,
  });

  WorkOrderTask copyWith({
    String? workOrderName,
    String? taskTypeName,
    String? taskTypeId,
    String? workOrderId,
    String? meterId,
    String? taskName,
    String? taskNo,
    String? description,
    String? sequenceNo,
    double? taskDuration,
    DateTime? actualStartDate,
    DateTime? actualEndDate,
    DateTime? targetStartDate,
    DateTime? targetEndDate,
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    int? currentReading,
    String? taskStatus,
    String? dataInputTimeOfCompletion,
    String? id,
    bool? isActive,
    bool? isDeleted,
    DateTime? createdDate,
    String? formattedSummary,
    String? textValue,
    double? numberValue,
    String? multipleChoice,
    String? selectedChoices,
    bool? isMultipleChoice,
    List<String>? listOfChoices,
    List<String>? listOfSelectedChoices,
    double? completionPercentage,
    String? operationsFeedback,
  }) =>
      WorkOrderTask(
        workOrderName: workOrderName ?? this.workOrderName,
        taskTypeName: taskTypeName ?? this.taskTypeName,
        taskTypeId: taskTypeId ?? this.taskTypeId,
        workOrderId: workOrderId ?? this.workOrderId,
        meterId: meterId ?? this.meterId,
        taskName: taskName ?? this.taskName,
        taskNo: taskNo ?? this.taskNo,
        description: description ?? this.description,
        sequenceNo: sequenceNo ?? this.sequenceNo,
        taskDuration: taskDuration ?? this.taskDuration,
        actualStartDate: actualStartDate ?? this.actualStartDate,
        actualEndDate: actualEndDate ?? this.actualEndDate,
        targetStartDate: targetStartDate ?? this.targetStartDate,
        targetEndDate: targetEndDate ?? this.targetEndDate,
        plannedStartDate: plannedStartDate ?? this.plannedStartDate,
        plannedEndDate: plannedEndDate ?? this.plannedEndDate,
        currentReading: currentReading ?? this.currentReading,
        taskStatus: taskStatus ?? this.taskStatus,
        dataInputTimeOfCompletion: dataInputTimeOfCompletion ?? this.dataInputTimeOfCompletion,
        id: id ?? this.id,
        isActive: isActive ?? this.isActive,
        isDeleted: isDeleted ?? this.isDeleted,
        createdDate: createdDate ?? this.createdDate,
        formattedSummary: formattedSummary ?? this.formattedSummary,
        textValue: textValue ?? this.textValue,
        numberValue: numberValue ?? this.numberValue,
        multipleChoice: multipleChoice ?? this.multipleChoice,
        selectedChoices: selectedChoices ?? this.selectedChoices,
        isMultipleChoice: isMultipleChoice ?? this.isMultipleChoice,
        listOfChoices: listOfChoices ?? this.listOfChoices,
        listOfSelectedChoices: listOfSelectedChoices ?? this.listOfSelectedChoices,
        completionPercentage: completionPercentage ?? this.completionPercentage,
        operationsFeedback: operationsFeedback ?? this.operationsFeedback,
      );

  factory WorkOrderTask.fromJson(Map<String, dynamic> json) => WorkOrderTask(
    workOrderName: json["workOrderName"],
    taskTypeName: json["taskTypeName"],
    taskTypeId: json["taskTypeId"],
    meterId: json["meterId"],
    workOrderId: json["workOrderId"],
    taskName: json["taskName"],
    taskNo: json["taskNo"],
    description: json["description"],
    sequenceNo: json["sequenceNo"],
    taskDuration: json["taskDuration"]?.toDouble(),
    actualStartDate:
    json["actualStartDate"] == null ? null : DateTime.parse(json["actualStartDate"]),
    actualEndDate: json["actualEndDate"] == null ? null : DateTime.parse(json["actualEndDate"]),
    targetStartDate:
    json["targetStartDate"] == null ? null : DateTime.parse(json["targetStartDate"]),
    targetEndDate: json["targetEndDate"] == null ? null : DateTime.parse(json["targetEndDate"]),
    plannedStartDate:
    json["plannedStartDate"] == null ? null : DateTime.parse(json["plannedStartDate"]),
    plannedEndDate:
    json["plannedEndDate"] == null ? null : DateTime.parse(json["plannedEndDate"]),
    currentReading: json["currentReading"],
    taskStatus: json["taskStatus"],
    dataInputTimeOfCompletion: json["dataInputTimeOfCompletion"],
    id: json["id"],
    isActive: json["isActive"],
    isDeleted: json["isDeleted"],
    createdDate: json["createdDate"] == null ? null : DateTime.parse(json["createdDate"]),
    formattedSummary: json["formattedSummary"],
    textValue: json["textValue"],
    numberValue: json["numberValue"]?.toDouble(),
    multipleChoice: json["multipleChoice"],
    selectedChoices: json["selectedChoices"],
    isMultipleChoice: json["isMultipleChoice"],
    listOfChoices: json["listOfChoices"] != null
        ? List<String>.from(json["listOfChoices"].map((x) => x.toString()))
        : null,
    listOfSelectedChoices: json["listOfSelectedChoices"] != null
        ? List<String>.from(json["listOfSelectedChoices"].map((x) => x.toString()))
        : null,
    completionPercentage: json["completionPercentage"]?.toDouble(),
    operationsFeedback: json["operationsFeedback"],
  );

  Map<String, dynamic> toJson() => {
    "workOrderName": workOrderName,
    "taskTypeName": taskTypeName,
    "taskTypeId": taskTypeId,
    "workOrderId": workOrderId,
    "meterId": meterId,
    "taskName": taskName,
    "taskNo": taskNo,
    "description": description,
    "sequenceNo": sequenceNo,
    "taskDuration": taskDuration,
    "actualStartDate": actualStartDate?.toIso8601String(),
    "actualEndDate": actualEndDate?.toIso8601String(),
    "targetStartDate": targetStartDate?.toIso8601String(),
    "targetEndDate": targetEndDate?.toIso8601String(),
    "plannedStartDate": plannedStartDate?.toIso8601String(),
    "plannedEndDate": plannedEndDate?.toIso8601String(),
    "currentReading": currentReading,
    "taskStatus": taskStatus,
    "formattedSummary": formattedSummary,
    "dataInputTimeOfCompletion": dataInputTimeOfCompletion,
    "id": id,
    "isActive": isActive,
    "isDeleted": isDeleted,
    "createdDate": createdDate?.toIso8601String(),
    "textValue": textValue,
    "numberValue": numberValue,
    "multipleChoice": multipleChoice,
    "selectedChoices": selectedChoices,
    "isMultipleChoice": isMultipleChoice,
    "listOfChoices": listOfChoices,
    "listOfSelectedChoices": listOfSelectedChoices,
    "completionPercentage": completionPercentage,
    "operationsFeedback": operationsFeedback,
  };
}