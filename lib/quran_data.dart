class Para {
  const Para(this.no, this.arabic, this.english);
  final int no;
  final String arabic;
  final String english;
  String get asset => 'assets/quran/para-${no.toString().padLeft(2, '0')}.pdf';
}

const quranParas = <Para>[
  Para(1, 'الم', 'Alif Laam Meem'),
  Para(2, 'سيقول', 'Sayaqool'),
  Para(3, 'تلك الرسل', 'Tilkal Rusul'),
  Para(4, 'لن تنالوا', 'Lan Tanaaloo'),
  Para(5, 'والمحصنات', 'Wal Muhsanaat'),
  Para(6, 'لا يحب الله', 'La Yuhibbullah'),
  Para(7, 'وإذا سمعوا', 'Wa Iza Samiu'),
  Para(8, 'ولو أننا', 'Wa Lau Annana'),
  Para(9, 'قال الملأ', 'Qaalal Malao'),
  Para(10, 'واعلموا', "Wa A'lamu"),
  Para(11, 'يعتذرون', "Ya'tazeroon"),
  Para(12, 'وما من دابة', 'Wa Ma Min Daabbah'),
  Para(13, 'وما أبرئ', "Wa Ma Ubarri'u"),
  Para(14, 'ربما', 'Rubama'),
  Para(15, 'سبحان الذي', 'Subhanalladhi'),
  Para(16, 'قال ألم', 'Qaal Alam'),
  Para(17, 'اقترب', 'Iqtaraba'),
  Para(18, 'قد أفلح', 'Qad Aflaha'),
  Para(19, 'وقال الذين', 'Wa Qaalalladheena'),
  Para(20, 'أمن خلق', 'Amman Khalaq'),
  Para(21, 'اتل ما أوحي', 'Utlu Ma Oohiya'),
  Para(22, 'ومن يقنت', 'Wa Man Yaqnut'),
  Para(23, 'وما لي', 'Wa Maliya'),
  Para(24, 'فمن أظلم', 'Faman Azlamu'),
  Para(25, 'إليه يرد', 'Ilayhi Yuraddu'),
  Para(26, 'حم', 'Haa Meem'),
  Para(27, 'قال فما خطبكم', 'Qaala Fama Khatbukum'),
  Para(28, 'قد سمع الله', "Qad Sami'allahu"),
  Para(29, 'تبارك الذي', 'Tabaarakalladhi'),
  Para(30, 'عم', 'Amma'),
];
