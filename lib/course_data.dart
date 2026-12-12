import 'package:flutter/material.dart';

/// Every text list is [English, Hinglish, Urdu].
class Course {
  const Course({
    required this.id,
    required this.fee,
    required this.icon,
    required this.name,
    required this.desc,
    required this.points,
  });
  final String id;
  final int fee; // monthly fee in INR
  final IconData icon;
  final List<String> name;
  final List<String> desc;
  final List<List<String>> points; // points[langIndex] = bullet list
}

const academyCourses = <Course>[
  Course(
    id: 'madani_qaida',
    fee: 399,
    icon: Icons.abc,
    name: ['Madani Qaida', 'Madani Qaida', 'مدنی قاعدہ'],
    desc: [
      'A strong beginning. Learn Arabic letters and build the foundations of correct Quran recitation.',
      'Mazboot aaghaaz. Arabic harf seekhein aur sahih Quran tilawat ki buniyaad banayein.',
      'ایک مضبوط آغاز۔ عربی حروف سیکھیں اور درست تلاوتِ قرآن کی بنیاد رکھیں۔',
    ],
    points: [
      ['Arabic letters and their sounds', 'Harakat and joining letters', 'Basic rules to start reading the Quran'],
      ['Arabic harf aur unki aawazein', 'Harakat aur harf milana', 'Quran padhna shuru karne ke buniyadi usool'],
      ['عربی حروف اور ان کی آوازیں', 'حرکات اور حروف کو جوڑنا', 'قرآن پڑھنا شروع کرنے کے بنیادی اصول'],
    ],
  ),
  Course(
    id: 'quran_nazra',
    fee: 499,
    icon: Icons.menu_book,
    name: ['Quran Nazra', 'Quran Nazra', 'قرآن ناظرہ'],
    desc: [
      'Read the Quran with clarity, confidence and attention to correct pronunciation.',
      'Quran ko wazahat, aitmaad aur sahih talaffuz ke saath padhein.',
      'قرآن کو وضاحت، اعتماد اور درست تلفظ کے ساتھ پڑھیں۔',
    ],
    points: [
      ['Reading the Quran fluently', 'Correct pronunciation of each letter', 'Steady daily practice with a teacher'],
      ['Quran rawani se padhna', 'Har harf ka sahih talaffuz', 'Ustaad ke saath rozana musalsal mashq'],
      ['قرآن روانی سے پڑھنا', 'ہر حرف کا درست تلفظ', 'استاد کے ساتھ روزانہ مسلسل مشق'],
    ],
  ),
  Course(
    id: 'hifz',
    fee: 999,
    icon: Icons.auto_stories,
    name: ['Hifz-ul-Quran', 'Hifz-ul-Quran', 'حفظ القرآن'],
    desc: [
      'A guided journey of memorisation, with consistent revision and careful recitation.',
      'Hifz ka rehnumai wala safar, musalsal dohrai aur ehtiyat wali tilawat ke saath.',
      'حفظ کا رہنمائی بھرا سفر، مسلسل دہرائی اور محتاط تلاوت کے ساتھ۔',
    ],
    points: [
      ['Daily new lesson (sabaq)', 'Regular revision of what you have memorised', 'Careful recitation while memorising'],
      ['Rozana naya sabaq', 'Jo yaad kiya hai uski baqaida dohrai', 'Yaad karte waqt ehtiyat se tilawat'],
      ['روزانہ نیا سبق', 'جو یاد کیا ہے اس کی باقاعدہ دہرائی', 'یاد کرتے وقت احتیاط سے تلاوت'],
    ],
  ),
  Course(
    id: 'tajweed',
    fee: 699,
    icon: Icons.record_voice_over,
    name: ['Ilm-ul-Tajweed (Riwayat-e-Hafs)', 'Ilm-ul-Tajweed (Riwayat-e-Hafs)', 'علم التجوید (روایتِ حفص)'],
    desc: [
      'Understand the art of correct recitation, taught personally by the founder.',
      'Sahih tilawat ke fan ko samjhein, jo bani khud padhate hain.',
      'درست تلاوت کے فن کو سمجھیں، جو بانی خود پڑھاتے ہیں۔',
    ],
    points: [
      ['Rules of Tajweed in Riwayat-e-Hafs', 'Makharij (where each letter is pronounced)', 'Applying the rules while reciting'],
      ['Riwayat-e-Hafs mein Tajweed ke usool', 'Makharij (har harf kahan se ada hota hai)', 'Tilawat karte waqt usoolon ka istemal'],
      ['روایتِ حفص میں تجوید کے اصول', 'مخارج (ہر حرف کہاں سے ادا ہوتا ہے)', 'تلاوت کرتے وقت اصولوں کا اطلاق'],
    ],
  ),
];

const kAdmissionFee = 100; // one-time, INR
