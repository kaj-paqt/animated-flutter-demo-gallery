import 'package:flutter/material.dart';

class HospitalArticle {
  const HospitalArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.categoryId,
    required this.level,
    required this.readMinutes,
    required this.tags,
    required this.sections,
  });

  final String id;
  final String title;
  final String summary;
  final String categoryId;
  final SkillLevel level;
  final int readMinutes;
  final List<String> tags;
  final List<ArticleSection> sections;

  bool matchesQuery(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return true;
    }

    final searchableText = <String>[
      title,
      summary,
      level.label,
      categoryId,
      ...tags,
      ...sections.expand((section) => [section.heading, section.body]),
    ].join(' ').toLowerCase();

    return searchableText.contains(normalizedQuery);
  }
}

class ArticleSection {
  const ArticleSection({required this.heading, required this.body});

  final String heading;
  final String body;
}

class HospitalCategory {
  const HospitalCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
}

enum SkillLevel { beginner, intermediate, advanced }

extension SkillLevelLabel on SkillLevel {
  String get label {
    switch (this) {
      case SkillLevel.beginner:
        return 'Beginner';
      case SkillLevel.intermediate:
        return 'Intermediate';
      case SkillLevel.advanced:
        return 'Advanced';
    }
  }
}
