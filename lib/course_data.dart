import 'package:flutter/material.dart';

class Course {
  const Course(this.urdu, this.english, this.description, this.icon);
  final String urdu;
  final String english;
  final String description;
  final IconData icon;
}

const academyCourses = <Course>[
  Course('مدنی قاعدہ', 'Madni Qaida',
      'Foundation course for beginners: Arabic letters, correct pronunciation and basic reading rules.', Icons.abc),
  Course('ناظرۂ قرآن مع التجوید', 'Nazra Quran with Tajweed',
      'Learn to read the Quran fluently with correct tajweed under a qualified teacher.', Icons.menu_book),
  Course('تجوید کی چار کتابیں', 'Four Books of Tajweed',
      'A structured, step-by-step study of the rules of tajweed through four graded books.', Icons.library_books),
  Course('قراءتِ سبعہ', "Qira'at Sab'ah",
      'Advanced study of the seven recognised recitations of the Quran.', Icons.record_voice_over),
  Course('چالیس احادیث', 'Forty Ahadith',
      'Memorise and understand forty selected ahadith of the Prophet (peace be upon him).', Icons.auto_stories),
  Course('مسنون دعائیں', 'Masnoon Duain',
      'Learn the daily supplications of the Sunnah, with meanings.', Icons.favorite_border),
];
