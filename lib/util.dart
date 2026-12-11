String ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String ym(DateTime d) => ymd(d).substring(0, 7);

double toNum(dynamic v) => v is num ? v.toDouble() : (double.tryParse('$v') ?? 0);

String money(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
