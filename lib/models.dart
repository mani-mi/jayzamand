import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';

class Question {
  const Question({required this.id, required this.title, required this.image, this.clearImage, this.category});
  final String id, title, image;
  final String? clearImage, category;
  factory Question.fromJson(Map<String, dynamic> j) => Question(
      id: j['id'] as String,
      title: j['title'] as String,
      image: j['image'] as String,
      clearImage: j['clear'] as String?,
      category: j['category'] as String?);
}

class QuestionBank {
  QuestionBank(this.all);
  final List<Question> all;

  /// فرمت assets/data/questions.json: لیستی از {id,title,image,clear?,category?}
  static Future<QuestionBank> load() async {
    final raw = await rootBundle.loadString('assets/data/questions.json');
    final list = (jsonDecode(raw) as List).map((e) => Question.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    assert(list.length >= 4, 'حداقل ۴ سؤال لازم است');
    return QuestionBank(list);
  }

  /// ۴ گزینه؛ گزینه‌های غلط ترجیحاً هم‌دسته‌اند.
  List<Question> optionsFor(Question q, Random r) {
    final same = all.where((x) => x.id != q.id && x.category != null && x.category == q.category).toList()..shuffle(r);
    final other = all.where((x) => x.id != q.id && !same.contains(x)).toList()..shuffle(r);
    final wrong = [...same, ...other].take(3).toList();
    return [q, ...wrong]..shuffle(r);
  }
}

class Profile {
  const Profile({required this.id, required this.firstName, required this.lastName, required this.phone});
  final String id, firstName, lastName, phone;
  String get fullName => '$firstName $lastName';
  Map<String, String> toJson() => {'id': id, 'firstName': firstName, 'lastName': lastName, 'phone': phone};
  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
      id: j['id'] as String, firstName: j['firstName'] as String, lastName: j['lastName'] as String, phone: j['phone'] as String);
}

class DailyEntry {
  const DailyEntry({required this.day, required this.name, required this.score, required this.elapsedMs, required this.at});
  final String day, name, at;
  final int score, elapsedMs;
  Map<String, Object> toJson() => {'day': day, 'name': name, 'score': score, 'elapsedMs': elapsedMs, 'at': at};
  factory DailyEntry.fromJson(Map<String, dynamic> j) => DailyEntry(
      day: j['day'] as String,
      name: (j['name'] as String?) ?? '',
      score: j['score'] as int,
      elapsedMs: j['elapsedMs'] as int,
      at: j['at'] as String);

  /// امتیاز بیشتر، سپس زمان کمتر.
  static int compare(DailyEntry a, DailyEntry b) {
    final s = b.score.compareTo(a.score);
    return s != 0 ? s : a.elapsedMs.compareTo(b.elapsedMs);
  }
}
