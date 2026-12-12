import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';

/// English, Hinglish (Roman Urdu/Hindi) and Urdu.
enum Lang { en, hi, ur }

const _langNames = {Lang.en: 'EN', Lang.hi: 'Hinglish', Lang.ur: 'اردو'};
const _langFull = {Lang.en: 'English', Lang.hi: 'Hinglish', Lang.ur: 'اردو'};

class LangController extends ChangeNotifier {
  Lang _lang = Lang.en;
  Lang get lang => _lang;

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString('lang');
      _lang = Lang.values.firstWhere((l) => l.name == s, orElse: () => Lang.en);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> set(Lang l) async {
    _lang = l;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('lang', l.name);
    } catch (_) {}
  }
}

class LangScope extends InheritedNotifier<LangController> {
  const LangScope({super.key, required LangController controller, required super.child})
      : super(notifier: controller);

  static LangController of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<LangScope>()!.notifier!;
}

extension TrX on BuildContext {
  Lang get lang => LangScope.of(this).lang;

  String tr(String key) {
    final v = _t[key];
    if (v == null) return key;
    final i = lang.index;
    return (i < v.length && v[i].isNotEmpty) ? v[i] : v[0];
  }
}

/// Picks the right entry from a [en, hi, ur] list.
String pick(BuildContext c, List<String> v) => v[c.lang.index];

class LangMenuButton extends StatelessWidget {
  const LangMenuButton({super.key});

  @override
  Widget build(BuildContext context) => PopupMenuButton<Lang>(
        tooltip: context.tr('lang.title'),
        icon: const Icon(Icons.translate),
        onSelected: (l) => LangScope.of(context).set(l),
        itemBuilder: (_) => [
          for (final l in Lang.values)
            PopupMenuItem<Lang>(value: l, child: Text(_langFull[l]!)),
        ],
      );
}

class LangPill extends StatelessWidget {
  const LangPill({super.key, this.onDark = true});
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final ctl = LangScope.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: onDark ? AqaColors.cream.withValues(alpha: 0.5) : AqaColors.gold),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final l in Lang.values)
            GestureDetector(
              onTap: () => ctl.set(l),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: ctl.lang == l
                    ? BoxDecoration(color: AqaColors.gold, borderRadius: BorderRadius.circular(20))
                    : null,
                child: Text(
                  _langNames[l]!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ctl.lang == l
                        ? AqaColors.greenDark
                        : (onDark ? AqaColors.cream : AqaColors.green),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Order in every list: [English, Hinglish, Urdu]
const Map<String, List<String>> _t = {
  // app / nav
  'app.name': ["Azizi Quran Academy", "Azizi Quran Academy", "عزیزی قرآن اکیڈمی"],
  'nav.home': ["Home", "Home", "ہوم"],
  'nav.quran': ["Quran", "Quran", "قرآن"],
  'nav.courses': ["Courses", "Courses", "کورسز"],
  'nav.apply': ["Apply", "Apply", "داخلہ"],
  'nav.more': ["More", "Aur", "مزید"],
  'lang.title': ["Language", "Zubaan", "زبان"],
  'ok': ["OK", "Theek hai", "ٹھیک ہے"],

  // home
  'tagline': ["Learn · Recite · Practice · Excel", "Seekhein · Tilawat karein · Mashq karein · Aage badhein", "سیکھیں · تلاوت کریں · مشق کریں · آگے بڑھیں"],
  'hero.text': [
    "Connect with the Quran. Learn with care, recite with confidence, and build a lifelong connection, wherever you are.",
    "Quran se judiye. Dhyan se seekhiye, aitmaad se tilawat kijiye, aur jahan bhi hon, Quran se umr bhar ka rishta banaiye.",
    "قرآن سے جڑیے۔ توجہ سے سیکھیے، اعتماد سے تلاوت کیجیے، اور جہاں بھی ہوں، قرآن سے عمر بھر کا رشتہ بنائیے۔"
  ],
  'btn.admission': ["Apply for admission", "Admission ke liye apply karein", "داخلے کے لیے درخواست دیں"],
  'btn.demo': ["Free demo class", "Free demo class", "مفت ڈیمو کلاس"],
  'btn.inquiry': ["Course inquiry", "Course ke baare mein poochhein", "کورس کے بارے میں پوچھیں"],
  'quran.card': ["Holy Quran", "Quran-e-Majeed", "قرآنِ مجید"],
  'quran.card_sub': ["30 Paras · Colour-coded tajweed", "30 Paras · Rang wale tajweed ke saath", "30 پارے · رنگین تجوید کے ساتھ"],
  'free': ["FREE", "FREE", "مفت"],
  'start_reading': ["Start reading", "Padhna shuru karein", "پڑھنا شروع کریں"],
  'qa.quran': ["Quran", "Quran", "قرآن"],
  'qa.courses': ["Courses", "Courses", "کورسز"],
  'qa.verify': ["Verify", "Tasdeeq", "تصدیق"],
  'qa.login': ["Login", "Login", "لاگ اِن"],
  'sec.features': ["Why Azizi Quran Academy", "Azizi Quran Academy kyun", "عزیزی قرآن اکیڈمی کیوں"],
  'f1.t': ["Live online classes", "Live online classes", "لائیو آن لائن کلاسز"],
  'f1.d': ["Learn from anywhere, with a real teacher.", "Kahin se bhi seekhein, asli ustaad ke saath.", "کہیں سے بھی سیکھیں، حقیقی استاد کے ساتھ۔"],
  'f2.t': ["Correct Tajweed", "Sahih Tajweed", "درست تجوید"],
  'f2.d': ["Learn to recite with care and correctness.", "Ehtiyat aur durustgi se tilawat karna seekhein.", "احتیاط اور درستگی کے ساتھ تلاوت کرنا سیکھیں۔"],
  'f3.t': ["Clear course path", "Saaf course path", "واضح تعلیمی سفر"],
  'f3.d': ["From your first letter to deeper study.", "Pehle harf se gehri padhai tak.", "پہلے حرف سے گہرے مطالعے تک۔"],
  'reminder.t': ["Today's reminder", "Aaj ki yaad-dehani", "آج کی یاد دہانی"],
  'reminder.d': ["Keep the Quran in a clean, respectful place.", "Quran ko saaf, izzat wali jagah par rakhein.", "قرآن کو صاف اور باادب جگہ پر رکھیں۔"],
  'how.title': ["How to begin", "Kaise shuru karein", "کیسے شروع کریں"],
  'how.1': ["Select your course.", "Apna course chunein.", "اپنا کورس منتخب کریں۔"],
  'how.2': ["Fill out the admission form.", "Admission form bharein.", "داخلہ فارم بھریں۔"],
  'how.3': ["The academy will contact you with the next steps.", "Academy aap se agle qadam ke saath rabta karegi.", "اکیڈمی اگلے مراحل کے ساتھ آپ سے رابطہ کرے گی۔"],
  'faq.title': ["Questions", "Sawalaat", "سوالات"],
  'faq.1q': ["Can I apply for more than one course?", "Kya main ek se zyada course ke liye apply kar sakta/sakti hoon?", "کیا میں ایک سے زیادہ کورس کے لیے درخواست دے سکتا/سکتی ہوں؟"],
  'faq.1a': ["Yes. In the admission form you can tick as many courses as you want.", "Ji haan. Admission form mein aap jitne chahein course chun sakte hain.", "جی ہاں۔ داخلہ فارم میں آپ جتنے چاہیں کورس منتخب کر سکتے ہیں۔"],
  'faq.2q': ["How do I get started?", "Main kaise shuru karoon?", "میں کیسے شروع کروں؟"],
  'faq.2a': ["Choose your course, fill out the admission form, and the academy will contact you with the next steps.", "Course chunein, admission form bharein, aur academy aap se agle qadam ke saath rabta karegi.", "کورس منتخب کریں، داخلہ فارم بھریں، اور اکیڈمی اگلے مراحل کے ساتھ آپ سے رابطہ کرے گی۔"],
  'faq.3q': ["Are the classes online?", "Kya classes online hoti hain?", "کیا کلاسز آن لائن ہوتی ہیں؟"],
  'faq.3a': ["Yes. Classes are live and online, so you can learn from home, wherever you live.", "Ji haan. Classes live aur online hoti hain, is liye aap jahan bhi rehte hon, ghar baithe seekh sakte hain.", "جی ہاں۔ کلاسز لائیو اور آن لائن ہوتی ہیں، اس لیے آپ جہاں بھی رہتے ہوں، گھر بیٹھے سیکھ سکتے ہیں۔"],
  'free.note': [
    "Reading the Holy Quran in this app is free for everyone. Fees apply only for taught courses and live classes.",
    "Is app mein Quran padhna sab ke liye muft hai. Fees sirf taleemi courses aur live classes ke liye hai.",
    "اس ایپ میں قرآن پڑھنا سب کے لیے مفت ہے۔ فیس صرف تدریسی کورسز اور لائیو کلاسز کی ہے۔"
  ],
  'see_all': ["See all", "Sab dekhein", "سب دیکھیں"],

  // courses
  'courses.title': ["Our courses", "Hamare courses", "ہمارے کورسز"],
  'courses.sub': [
    "Start with the foundations or deepen your knowledge. Tap a course to see details.",
    "Buniyaad se shuru karein ya apna ilm gehra karein. Tafseel ke liye course par tap karein.",
    "بنیاد سے آغاز کریں یا اپنے علم کو گہرا کریں۔ تفصیل کے لیے کورس پر ٹیپ کریں۔"
  ],
  'btn.apply_course': ["Apply for this course", "Is course ke liye apply karein", "اس کورس کے لیے درخواست دیں"],

  // about
  'about.title': ["About the academy", "Academy ke baare mein", "اکیڈمی کے بارے میں"],
  'about.p1': [
    "Azizi Quran Academy brings thoughtful, structured Quran education to your home through live online classes. From your first Arabic letter to deeper study of Tajweed, we focus on correct recitation, steady practice and meaningful learning.",
    "Azizi Quran Academy live online classes ke zariye aap ke ghar tak soch-samajh kar tarteeb di hui Quran ki taleem pahunchati hai. Pehle Arabic harf se le kar Tajweed ki gehri padhai tak, hamara focus sahih tilawat, musalsal mashq aur ba-maqsad seekhne par hai.",
    "عزیزی قرآن اکیڈمی لائیو آن لائن کلاسز کے ذریعے آپ کے گھر تک سوچی سمجھی اور منظم قرآنی تعلیم پہنچاتی ہے۔ پہلے عربی حرف سے لے کر تجوید کے گہرے مطالعے تک، ہماری توجہ درست تلاوت، مسلسل مشق اور بامقصد سیکھنے پر ہے۔"
  ],
  'about.quote': [
    "We want every person to receive correct Quran education and to grow closer to the Quran.",
    "Hum chahte hain ke har shakhs ko sahih Quran ki taleem mile aur woh Quran se qareeb ho.",
    "ہم چاہتے ہیں کہ ہر شخص کو درست قرآنی تعلیم ملے اور وہ قرآن سے قریب ہو۔"
  ],
  'about.p2': [
    "Classes are live and online, so students can learn from home, wherever they live.",
    "Classes live aur online hain, is liye students jahan bhi rehte hon, ghar se seekh sakte hain.",
    "کلاسز لائیو اور آن لائن ہیں، اس لیے طلبہ جہاں بھی رہتے ہوں، گھر سے سیکھ سکتے ہیں۔"
  ],
  'teachers.title': ["Our teachers", "Hamare ustaad", "ہمارے اساتذہ"],
  't1.name': ["Qari Abdul Rab Azizi", "Qari Abdul Rab Azizi", "قاری عبدالرب عزیزی"],
  't1.role': ["Founder, Hafiz and Qari", "Bani, Hafiz aur Qari", "بانی، حافظ اور قاری"],
  't1.bio': [
    "Founder of Azizi Quran Academy. Hafiz-e-Quran and Qari. Our aim is that correct Quran education reaches every person. He personally teaches Ilm-ul-Tajweed (Riwayat-e-Hafs).",
    "Azizi Quran Academy ke bani. Hafiz-e-Quran aur Qari. Hamara maqsad hai ke sahih Quran ki taleem har shakhs tak pahunche. Woh Ilm-ul-Tajweed (Riwayat-e-Hafs) khud padhate hain.",
    "عزیزی قرآن اکیڈمی کے بانی۔ حافظِ قرآن اور قاری۔ ہمارا مقصد ہے کہ درست قرآنی تعلیم ہر شخص تک پہنچے۔ وہ علم التجوید (روایتِ حفص) خود پڑھاتے ہیں۔"
  ],
  't2.name': ["Qari Shahnawaz Sahab", "Qari Shahnawaz Sahab", "قاری شاہنواز صاحب"],
  't2.role': ["Hafiz and Qari", "Hafiz aur Qari", "حافظ اور قاری"],
  't2.bio': [
    "Hafiz-e-Quran and Qari with more than 3 years of teaching experience. Teaches correct recitation and Tajweed with patience and care, building each student's foundation step by step.",
    "Hafiz-e-Quran aur Qari, 3 saal se zyada padhane ka tajurba. Sabr aur ehtiyat ke saath sahih tilawat aur Tajweed sikhate hain, har student ki buniyaad qadam ba qadam mazboot karte hain.",
    "حافظِ قرآن اور قاری، تین سال سے زیادہ تدریسی تجربہ۔ صبر اور احتیاط کے ساتھ درست تلاوت اور تجوید سکھاتے ہیں اور ہر طالب علم کی بنیاد قدم بہ قدم مضبوط کرتے ہیں۔"
  ],
  't3.name': ["Qari Farhan Sahab", "Qari Farhan Sahab", "قاری فرحان صاحب"],
  't3.role': ["Hafiz and Qari", "Hafiz aur Qari", "حافظ اور قاری"],
  't3.bio': [
    "Hafiz-e-Quran and Qari with more than 3 years of experience. Teaches in a simple, friendly way so children and adults can both learn the Quran with confidence.",
    "Hafiz-e-Quran aur Qari, 3 saal se zyada tajurba. Aasaan aur dostana andaaz mein padhate hain taake bachche aur bade dono aitmaad ke saath Quran seekh saken.",
    "حافظِ قرآن اور قاری، تین سال سے زیادہ تجربہ۔ آسان اور دوستانہ انداز میں پڑھاتے ہیں تاکہ بچے اور بڑے دونوں اعتماد کے ساتھ قرآن سیکھ سکیں۔"
  ],

  // contact
  'contact.title': ["Contact us", "Humse rabta karein", "ہم سے رابطہ کریں"],
  'contact.sub': ["Message us anytime.", "Kabhi bhi message karein.", "کسی بھی وقت پیغام کریں۔"],
  'email': ["Email", "Email", "ای میل"],
  'live.join': ["Join class", "Class join karein", "کلاس میں شامل ہوں"],
  'live.now': ["Live now", "Abhi live hai", "ابھی لائیو ہے"],
  'live.none': ["No classes scheduled.", "Koi class schedule nahi hai.", "کوئی کلاس شیڈول نہیں۔"],
  'live.none_student': ["No classes yet. Ask the academy to add you to a batch.", "Abhi koi class nahi. Academy se batch mein shamil karne ko kahein.", "ابھی کوئی کلاس نہیں۔ اکیڈمی سے بیچ میں شامل کرنے کو کہیں۔"],
  'live.at': ["Starts", "Shuru hoti hai", "آغاز"],
  'live.dur': ["min", "minute", "منٹ"],
  'whatsapp': ["WhatsApp", "WhatsApp", "واٹس ایپ"],
  'instagram': ["Instagram", "Instagram", "انسٹاگرام"],
  'share.friend': ["Share with a friend", "Dost ko share karein", "دوست کے ساتھ شیئر کریں"],
  'share.text': [
    "Azizi Quran Academy: live online Quran classes. WhatsApp +919234695027 · Instagram @aziziquranacademy",
    "Azizi Quran Academy: live online Quran classes. WhatsApp +919234695027 · Instagram @aziziquranacademy",
    "عزیزی قرآن اکیڈمی: لائیو آن لائن قرآن کلاسز۔ واٹس ایپ +919234695027 · انسٹاگرام @aziziquranacademy"
  ],
  'wa.greeting': [
    "Assalamu Alaikum, I would like to know about Azizi Quran Academy.",
    "Assalamu Alaikum, mujhe Azizi Quran Academy ke baare mein maloomat chahiye.",
    "السلام علیکم، مجھے عزیزی قرآن اکیڈمی کے بارے میں معلومات چاہیے۔"
  ],
  'cannot_open': ["Could not open the link.", "Link nahi khul saka.", "لنک نہیں کھل سکا۔"],

  // apply
  'apply.title': ["Admission and inquiry", "Admission aur inquiry", "داخلہ اور استفسار"],
  'apply.sub': ["Share a few details and the academy will contact you.", "Kuch tafseelat bhejein, academy aap se rabta karegi.", "چند تفصیلات بھیجیں، اکیڈمی آپ سے رابطہ کرے گی۔"],
  'tab.admission': ["Admission", "Admission", "داخلہ"],
  'tab.inquiry': ["Inquiry", "Inquiry", "استفسار"],
  'demo.banner': ["You are requesting a free demo class.", "Aap free demo class ki darkhwast kar rahe hain.", "آپ مفت ڈیمو کلاس کی درخواست کر رہے ہیں۔"],
  'f.name': ["Full name", "Poora naam", "پورا نام"],
  'f.guardian': ["Parent / Guardian name", "Walid / Sarparast ka naam", "والد / سرپرست کا نام"],
  'f.phone': ["Phone / WhatsApp number", "Phone / WhatsApp number", "فون / واٹس ایپ نمبر"],
  'f.gender': ["Gender", "Jins", "جنس"],
  'f.select': ["Select", "Chunein", "منتخب کریں"],
  'f.male': ["Male", "Mard", "مرد"],
  'f.female': ["Female", "Aurat", "عورت"],
  'f.age': ["Age of student", "Student ki umr", "طالب علم کی عمر"],
  'f.city': ["City", "Shehar", "شہر"],
  'f.courses': ["Courses you want", "Aap ke matloob courses", "آپ کے مطلوبہ کورسز"],
  'f.message': ["Anything else you want to tell us", "Aur kuch jo aap batana chahein", "کچھ اور جو آپ بتانا چاہیں"],
  'btn.send': ["Send application", "Application bhejein", "درخواست بھیجیں"],
  'apply.err_req': ["Please enter the student's name and a phone number.", "Student ka naam aur phone number likhein.", "براہِ کرم طالب علم کا نام اور فون نمبر لکھیں۔"],
  'apply.err_course': ["Please choose at least one course.", "Kam az kam ek course chunein.", "کم از کم ایک کورس منتخب کریں۔"],
  'apply.err_send': ["Could not send. You can send the same details on WhatsApp.", "Bhej nahi sake. Yehi tafseelat WhatsApp par bhej sakte hain.", "بھیجی نہ جا سکی۔ یہی تفصیلات واٹس ایپ پر بھیج سکتے ہیں۔"],
  'btn.send_wa': ["Send on WhatsApp", "WhatsApp par bhejein", "واٹس ایپ پر بھیجیں"],
  'thanks.t': ["Application sent", "Application bhej di gayi", "درخواست بھیج دی گئی"],
  'thanks.b': ["JazakAllah! The academy will contact you soon.", "JazakAllah! Academy jaldi aap se rabta karegi.", "جزاک اللہ! اکیڈمی جلد آپ سے رابطہ کرے گی۔"],
  'btn.back': ["Back", "Wapas", "واپس"],

  // more
  'more.about': ["About us & teachers", "Hamare baare mein aur ustaad", "ہمارے بارے میں اور اساتذہ"],
  'more.contact': ["Contact us", "Humse rabta karein", "ہم سے رابطہ کریں"],
  'more.login': ["Login to your account", "Apne account mein login karein", "اپنے اکاؤنٹ میں لاگ اِن کریں"],
  'more.student': ["Student login", "Student login", "طالب علم لاگ اِن"],
  'more.teacher': ["Teacher login", "Teacher login", "استاد لاگ اِن"],
  'more.admin': ["Admin login", "Admin login", "ایڈمن لاگ اِن"],
  'more.register': ["New student? Register here", "Naye student? Yahan register karein", "نئے طالب علم؟ یہاں رجسٹر کریں"],
  'more.verify': ["Verify a certificate", "Certificate ki tasdeeq karein", "سرٹیفکیٹ کی تصدیق کریں"],
  'more.unavailable': ["Login is not available in this build.", "Is build mein login maujood nahi.", "اس ورژن میں لاگ اِن دستیاب نہیں۔"],

  // login / signup
  'login.title': ["Login", "Login", "لاگ اِن"],
  'login.email': ["Email", "Email", "ای میل"],
  'login.password': ["Password", "Password", "پاس ورڈ"],
  'login.btn': ["Login", "Login karein", "لاگ اِن کریں"],
  'login.err_empty': ["Enter your email and password.", "Email aur password likhein.", "ای میل اور پاس ورڈ درج کریں۔"],
  'login.err_net': ["Could not connect. Check your internet.", "Connect nahi ho paya. Internet check karein.", "رابطہ نہیں ہو سکا۔ انٹرنیٹ چیک کریں۔"],
  'role.student': ["Student", "Student", "طالب علم"],
  'role.teacher': ["Teacher", "Teacher", "استاد"],
  'role.admin': ["Admin", "Admin", "ایڈمن"],
  'su.title': ["Student Registration", "Student Registration", "طالب علم رجسٹریشن"],
  'su.pw': ["Password (min 8 characters)", "Password (kam az kam 8 huroof)", "پاس ورڈ (کم از کم 8 حروف)"],
  'su.confirm': ["Confirm password", "Password dobara likhein", "پاس ورڈ دوبارہ لکھیں"],
  'su.btn': ["Register as Student", "Student ke taur par register karein", "بطور طالب علم رجسٹر کریں"],
  'su.err_name': ["Enter your full name and email.", "Poora naam aur email likhein.", "پورا نام اور ای میل درج کریں۔"],
  'su.err_len': ["Password must be at least 8 characters.", "Password kam az kam 8 huroof ka hona chahiye.", "پاس ورڈ کم از کم 8 حروف کا ہو۔"],
  'su.err_match': ["Passwords do not match.", "Password mel nahi khate.", "پاس ورڈ آپس میں نہیں ملتے۔"],
  'su.done_t': ["Registration received", "Registration mil gayi", "رجسٹریشن موصول ہو گئی"],
  'su.done_b': [
    "The academy admin will review and approve your account. After approval, log in as Student with this email and password.",
    "Academy admin aap ka account dekh kar manzoor karega. Manzoori ke baad isi email aur password se Student ke taur par login karein.",
    "اکیڈمی ایڈمن آپ کا اکاؤنٹ دیکھ کر منظور کرے گا۔ منظوری کے بعد اسی ای میل اور پاس ورڈ سے طالب علم کے طور پر لاگ اِن کریں۔"
  ],
  'su.back': ["Back to login", "Login par wapas", "لاگ اِن پر واپس"],

  // verify certificate
  'v.title': ["Verify certificate", "Certificate ki tasdeeq", "سرٹیفکیٹ کی تصدیق"],
  'v.label': ["Certificate number", "Certificate number", "سرٹیفکیٹ نمبر"],
  'v.btn': ["Verify", "Tasdeeq karein", "تصدیق کریں"],
  'v.close': ["Close", "Band karein", "بند کریں"],
  'v.none': ["No certificate found with this number.", "Is number ka koi certificate nahi mila.", "اس نمبر کا کوئی سرٹیفکیٹ نہیں ملا۔"],
  'v.valid': ["VALID CERTIFICATE", "SAHIH CERTIFICATE", "درست سرٹیفکیٹ"],
  'v.issued': ["Issued", "Jaari hone ki tareekh", "اجرا"],
  'v.err': ["Could not verify. Check your internet.", "Tasdeeq nahi ho saki. Internet check karein.", "تصدیق نہیں ہو سکی۔ انٹرنیٹ چیک کریں۔"],

  // quran
  'quran.title': ["Holy Quran", "Quran-e-Majeed", "قرآنِ مجید"],
  'quran.continue': ["Continue reading", "Padhna jaari rakhein", "پڑھنا جاری رکھیں"],
  'quran.para': ["Para", "Para", "پارہ"],
  'quran.page': ["Page", "Page", "صفحہ"],
  'quran.all': ["All 30 Paras", "Tamam 30 Paras", "تمام 30 پارے"],
  'quran.free': ["Free to read. No login needed.", "Padhna muft hai. Login ki zaroorat nahi.", "پڑھنا مفت ہے۔ لاگ اِن کی ضرورت نہیں۔"],
  'quran.prev': ["Prev para", "Pichhla para", "پچھلا پارہ"],
  'quran.next': ["Next para", "Agla para", "اگلا پارہ"],

  // dashboard
  'greet': ["Assalamu Alaikum", "Assalamu Alaikum", "السلام علیکم"],
  'logout': ["Log out", "Logout", "لاگ آؤٹ"],
  'soon': ["Coming soon", "Jald aa raha hai", "جلد آ رہا ہے"],
  'tile.Quran Majeed': ["Quran Majeed", "Quran Majeed", "قرآنِ مجید"],
  'tile.Approvals': ["Approvals", "Approvals", "منظوریاں"],
  'tile.Applications': ["Applications", "Applications", "درخواستیں"],
  'tile.Students': ["Students", "Students", "طلبہ"],
  'tile.Teachers': ["Teachers", "Teachers", "اساتذہ"],
  'tile.Courses & Batches': ["Courses & Batches", "Courses aur Batches", "کورسز اور بیچز"],
  'tile.Enrollment': ["Enrollment", "Enrollment", "اندراج"],
  'tile.Attendance': ["Attendance", "Attendance", "حاضری"],
  'tile.Fees': ["Fees", "Fees", "فیس"],
  'tile.Study Material': ["Study Material", "Study Material", "تعلیمی مواد"],
  'tile.Certificates': ["Certificates", "Certificates", "سرٹیفکیٹس"],
  'tile.Notifications': ["Notifications", "Notifications", "اطلاعات"],
  'tile.Reports': ["Reports", "Reports", "رپورٹس"],
  'tile.Live Classes': ["Live Classes", "Live Classes", "لائیو کلاسز"],
  'tile.Backup': ["Backup", "Backup", "بیک اپ"],
  'tile.My Batches': ["My Batches", "Meri Batches", "میرے بیچز"],
  'tile.My Courses': ["My Courses", "Mere Courses", "میرے کورسز"],
  'tile.Quran & Books': ["Quran & Books", "Quran aur Kitaabein", "قرآن اور کتابیں"],
};
