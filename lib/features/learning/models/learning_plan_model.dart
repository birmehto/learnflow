import 'package:json_annotation/json_annotation.dart';

part 'learning_plan_model.g.dart';

@JsonSerializable()
class LearningPlan {
  LearningPlan({
    required this.topic,
    required this.description,
    required this.difficulty,
    required this.totalMilestones,
    required this.milestones,
    required this.motivationalQuote,
    DateTime? startDate,
  }) : startDate = startDate ?? DateTime.now();

  factory LearningPlan.fromJson(Map<String, dynamic> json) =>
      _$LearningPlanFromJson(json);
  final String topic;
  final String description;
  final String difficulty;
  @JsonKey(name: 'total_milestones')
  final int totalMilestones;
  @JsonKey(name: 'milestones')
  final List<DailyTask> milestones;
  @JsonKey(name: 'motivational_quote')
  final MotivationalQuote motivationalQuote;
  final DateTime startDate;

  Map<String, dynamic> toJson() => _$LearningPlanToJson(this);
}

@JsonSerializable()
class DailyTask {
  DailyTask({
    required this.taskNumber,
    required this.focus,
    required this.title,
    required this.description,
    required this.estimatedMinutes,
    required this.resource,
    this.isCompleted = false,
    this.notes = '',
  });

  factory DailyTask.fromJson(Map<String, dynamic> json) =>
      _$DailyTaskFromJson(json);
  @JsonKey(name: 'task_number')
  final int taskNumber;
  final String focus;
  final String title;
  final String description;
  @JsonKey(name: 'estimated_minutes')
  final int estimatedMinutes;
  final Resource resource;
  @JsonKey(defaultValue: false)
  bool isCompleted;
  @JsonKey(defaultValue: '')
  String notes;

  Map<String, dynamic> toJson() => _$DailyTaskToJson(this);
}

@JsonSerializable()
class Resource {
  Resource({required this.label, required this.url});

  factory Resource.fromJson(Map<String, dynamic> json) =>
      _$ResourceFromJson(json);
  final String label;
  final String url;

  Map<String, dynamic> toJson() => _$ResourceToJson(this);
}

@JsonSerializable()
class MotivationalQuote {
  MotivationalQuote({required this.text, required this.author});

  factory MotivationalQuote.fromJson(Map<String, dynamic> json) =>
      _$MotivationalQuoteFromJson(json);
  final String text;
  final String author;

  Map<String, dynamic> toJson() => _$MotivationalQuoteToJson(this);
}
