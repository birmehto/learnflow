// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'learning_plan_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LearningPlan _$LearningPlanFromJson(Map<String, dynamic> json) => LearningPlan(
  topic: json['topic'] as String,
  description: json['description'] as String,
  difficulty: json['difficulty'] as String,
  totalMilestones: (json['total_milestones'] as num).toInt(),
  milestones: (json['milestones'] as List<dynamic>)
      .map((e) => DailyTask.fromJson(e as Map<String, dynamic>))
      .toList(),
  motivationalQuote: MotivationalQuote.fromJson(
    json['motivational_quote'] as Map<String, dynamic>,
  ),
  startDate: json['startDate'] == null
      ? null
      : DateTime.parse(json['startDate'] as String),
);

Map<String, dynamic> _$LearningPlanToJson(LearningPlan instance) =>
    <String, dynamic>{
      'topic': instance.topic,
      'description': instance.description,
      'difficulty': instance.difficulty,
      'total_milestones': instance.totalMilestones,
      'milestones': instance.milestones,
      'motivational_quote': instance.motivationalQuote,
      'startDate': instance.startDate.toIso8601String(),
    };

DailyTask _$DailyTaskFromJson(Map<String, dynamic> json) => DailyTask(
  taskNumber: (json['task_number'] as num).toInt(),
  focus: json['focus'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  estimatedMinutes: (json['estimated_minutes'] as num).toInt(),
  resource: Resource.fromJson(json['resource'] as Map<String, dynamic>),
  isCompleted: json['isCompleted'] as bool? ?? false,
);

Map<String, dynamic> _$DailyTaskToJson(DailyTask instance) => <String, dynamic>{
  'task_number': instance.taskNumber,
  'focus': instance.focus,
  'title': instance.title,
  'description': instance.description,
  'estimated_minutes': instance.estimatedMinutes,
  'resource': instance.resource,
  'isCompleted': instance.isCompleted,
};

Resource _$ResourceFromJson(Map<String, dynamic> json) =>
    Resource(label: json['label'] as String, url: json['url'] as String);

Map<String, dynamic> _$ResourceToJson(Resource instance) => <String, dynamic>{
  'label': instance.label,
  'url': instance.url,
};

MotivationalQuote _$MotivationalQuoteFromJson(Map<String, dynamic> json) =>
    MotivationalQuote(
      text: json['text'] as String,
      author: json['author'] as String,
    );

Map<String, dynamic> _$MotivationalQuoteToJson(MotivationalQuote instance) =>
    <String, dynamic>{'text': instance.text, 'author': instance.author};
