import 'package:flutter/material.dart';

import 'models.dart';

// ═════════════════════════ GÖREV KÜTÜPHANESİ ═════════════════════════

class LibCategory {
  final String name;
  final IconData icon;
  final Color color;
  const LibCategory(this.name, this.icon, this.color);
}

const libCategories = [
  LibCategory('Beden', Icons.fitness_center, Color(0xFFFF5C5C)),
  LibCategory('Zihin', Icons.psychology_outlined, Color(0xFF4FA8FF)),
  LibCategory('Disiplin', Icons.shield_outlined, Color(0xFFB47CFF)),
  LibCategory('Sağlık', Icons.favorite_border, Color(0xFF4CE0A0)),
  LibCategory('Odak', Icons.center_focus_strong, Color(0xFFFFC94D)),
  LibCategory('Kariyer', Icons.work_outline, Color(0xFF5CE1E6)),
  LibCategory('Ruh', Icons.self_improvement, Color(0xFFFF8AC8)),
  LibCategory('Sosyal', Icons.groups_outlined, Color(0xFFFF8A3D)),
  LibCategory('Finans', Icons.savings_outlined, Color(0xFF9BE15D)),
  LibCategory('Yaratıcılık', Icons.palette_outlined, Color(0xFFE6E6FF)),
  LibCategory('Üniversite', Icons.school_outlined, Color(0xFF6FB6FF)),
];

LibCategory categoryByName(String n) {
  for (final c in libCategories) {
    if (c.name == n) return c;
  }
  return const LibCategory('Özel', Icons.star_outline, Color(0xFF7D93AD));
}

class LibQuest {
  final String title;
  final Stat stat;
  final Rank rank;
  final String cat;
  final int target;
  final String unit;
  final Area? _area;
  const LibQuest(this.title, this.stat, this.rank, this.cat, {this.target = 1, this.unit = '', Area? area})
      : _area = area;

  Area get area => _area ?? areaForCategory(cat);
}

Area areaForCategory(String cat) => switch (cat) {
      'Beden' => Area.body,
      'Zihin' => Area.mind,
      'Disiplin' => Area.purpose,
      'Sağlık' => Area.fuel,
      'Odak' => Area.mind,
      'Kariyer' => Area.mind,
      'Ruh' => Area.rest,
      'Sosyal' => Area.bond,
      'Finans' => Area.purpose,
      'Yaratıcılık' => Area.mind,
      'Üniversite' => Area.mind,
      _ => Area.purpose,
    };

LibQuest? libByTitle(String t) {
  for (final l in questLibrary) {
    if (l.title == t) return l;
  }
  return null;
}

const questLibrary = [
  // Beden
  LibQuest('Şınav', Stat.str, Rank.c, 'Beden', target: 50, unit: 'tekrar'),
  LibQuest('Mekik', Stat.str, Rank.c, 'Beden', target: 50, unit: 'tekrar'),
  LibQuest('Squat', Stat.str, Rank.c, 'Beden', target: 60, unit: 'tekrar'),
  LibQuest('Barfiks', Stat.str, Rank.b, 'Beden', target: 20, unit: 'tekrar'),
  LibQuest('Plank', Stat.str, Rank.d, 'Beden', target: 3, unit: 'dakika'),
  LibQuest('Koşu', Stat.vit, Rank.b, 'Beden', target: 5, unit: 'km'),
  LibQuest('Adım', Stat.vit, Rank.c, 'Beden', target: 10000, unit: 'adım'),
  LibQuest('Spor salonu antrenmanı', Stat.str, Rank.a, 'Beden'),
  LibQuest('15 dk esneme / mobilite', Stat.vit, Rank.e, 'Beden'),
  LibQuest('Merdiven çık (asansör yok)', Stat.vit, Rank.d, 'Beden'),
  LibQuest('İp atlama', Stat.vit, Rank.c, 'Beden', target: 500, unit: 'tekrar'),
  LibQuest('Bisiklet / yüzme 30 dk', Stat.vit, Rank.b, 'Beden'),
  // Zihin
  LibQuest('Kitap oku', Stat.intel, Rank.d, 'Zihin', target: 20, unit: 'sayfa'),
  LibQuest('1 saat ders çalış', Stat.intel, Rank.b, 'Zihin'),
  LibQuest('Yeni dil: 20 dk pratik', Stat.intel, Rank.c, 'Zihin'),
  LibQuest('Algoritma sorusu çöz', Stat.intel, Rank.c, 'Zihin', target: 2, unit: 'soru'),
  LibQuest('Bir makale / paper oku', Stat.intel, Rank.c, 'Zihin'),
  LibQuest('Öğrendiğin bir şeyi not al', Stat.intel, Rank.e, 'Zihin'),
  LibQuest('Online kurs: 1 ders', Stat.intel, Rank.c, 'Zihin'),
  LibQuest('Belgesel / ders videosu izle', Stat.intel, Rank.d, 'Zihin'),
  LibQuest('Kelime ezberle', Stat.intel, Rank.d, 'Zihin', target: 10, unit: 'kelime'),
  LibQuest('Satranç / strateji bulmacası', Stat.intel, Rank.e, 'Zihin'),
  // Disiplin
  LibQuest('Sosyal medya 1 saatten az', Stat.dis, Rank.c, 'Disiplin'),
  LibQuest('00:00\'dan önce yat', Stat.dis, Rank.d, 'Disiplin', area: Area.rest),
  LibQuest('07:00\'de kalk', Stat.dis, Rank.c, 'Disiplin'),
  LibQuest('Yatağını topla', Stat.dis, Rank.e, 'Disiplin'),
  LibQuest('Soğuk duş', Stat.dis, Rank.c, 'Disiplin'),
  LibQuest('Şekersiz gün', Stat.dis, Rank.b, 'Disiplin'),
  LibQuest('Fast food yok', Stat.dis, Rank.c, 'Disiplin'),
  LibQuest('Ertelediğin bir işi bitir', Stat.dis, Rank.b, 'Disiplin'),
  LibQuest('Telefon yatak odasına girmez', Stat.dis, Rank.c, 'Disiplin', area: Area.rest),
  LibQuest('Oyun / dizi en fazla 1 saat', Stat.dis, Rank.c, 'Disiplin'),
  // Sağlık
  LibQuest('Su iç', Stat.vit, Rank.e, 'Sağlık', target: 8, unit: 'bardak'),
  LibQuest('Sebze / meyve ye', Stat.vit, Rank.d, 'Sağlık', target: 3, unit: 'porsiyon'),
  LibQuest('7+ saat uyu', Stat.vit, Rank.c, 'Sağlık', area: Area.rest),
  LibQuest('Güneş ışığı al (15 dk dışarı)', Stat.vit, Rank.e, 'Sağlık', area: Area.rest),
  LibQuest('Evde yemek yap', Stat.vit, Rank.d, 'Sağlık'),
  LibQuest('Kafein 14:00\'ten sonra yok', Stat.vit, Rank.d, 'Sağlık', area: Area.rest),
  LibQuest('Duruşunu düzelt: 3 kontrol', Stat.vit, Rank.e, 'Sağlık', area: Area.body),
  LibQuest('Göz molası (20-20-20)', Stat.vit, Rank.e, 'Sağlık', target: 5, unit: 'mola'),
  // Odak
  LibQuest('Derin çalışma bloğu', Stat.foc, Rank.b, 'Odak', target: 2, unit: 'blok'),
  LibQuest('10 dk meditasyon', Stat.foc, Rank.d, 'Odak', area: Area.rest),
  LibQuest('Günü planla (sabah)', Stat.foc, Rank.e, 'Odak', area: Area.purpose),
  LibQuest('Telefonsuz 2 saat', Stat.foc, Rank.c, 'Odak'),
  LibQuest('Tek iş: bildirimler kapalı 1 saat', Stat.foc, Rank.c, 'Odak'),
  LibQuest('Masa / dijital düzen 15 dk', Stat.foc, Rank.e, 'Odak'),
  LibQuest('Akşam günü değerlendir', Stat.foc, Rank.e, 'Odak', area: Area.purpose),
  LibQuest('Nefes egzersizi (4-7-8)', Stat.foc, Rank.e, 'Odak', area: Area.rest),
  // Kariyer
  LibQuest('Portfolyo projesine 1 saat', Stat.intel, Rank.b, 'Kariyer'),
  LibQuest('GitHub\'a commit at', Stat.dis, Rank.d, 'Kariyer'),
  LibQuest('CV / LinkedIn güncelle', Stat.intel, Rank.c, 'Kariyer'),
  LibQuest('Bir iş / staj ilanına başvur', Stat.dis, Rank.b, 'Kariyer'),
  LibQuest('Sektörden biriyle konuş', Stat.dis, Rank.b, 'Kariyer'),
  LibQuest('Teknik blog yazısı yaz', Stat.intel, Rank.a, 'Kariyer'),
  LibQuest('Yeni bir araç / kütüphane öğren', Stat.intel, Rank.c, 'Kariyer'),
  LibQuest('Hackathon / yarışma hazırlığı', Stat.intel, Rank.a, 'Kariyer'),
  // Ruh
  LibQuest('Şükür listesi (3 madde)', Stat.foc, Rank.e, 'Ruh', area: Area.purpose),
  LibQuest('Günlük yaz', Stat.foc, Rank.d, 'Ruh', area: Area.purpose),
  LibQuest('Doğada yürüyüş', Stat.vit, Rank.d, 'Ruh'),
  LibQuest('Ekransız 1 saat', Stat.foc, Rank.c, 'Ruh'),
  LibQuest('Kendine bir iyilik yap', Stat.vit, Rank.e, 'Ruh'),
  LibQuest('Sessizlikte 15 dk otur', Stat.foc, Rank.d, 'Ruh'),
  // Sosyal
  LibQuest('Ailene vakit ayır', Stat.vit, Rank.d, 'Sosyal'),
  LibQuest('Bir arkadaşını ara', Stat.vit, Rank.e, 'Sosyal'),
  LibQuest('Birine yardım et', Stat.dis, Rank.d, 'Sosyal'),
  LibQuest('Yeni biriyle tanış', Stat.dis, Rank.c, 'Sosyal'),
  LibQuest('Teşekkür mesajı gönder', Stat.vit, Rank.e, 'Sosyal'),
  LibQuest('Topluluk / kulüp etkinliği', Stat.dis, Rank.c, 'Sosyal'),
  // Finans
  LibQuest('Harcamalarını kaydet', Stat.dis, Rank.e, 'Finans'),
  LibQuest('Gereksiz harcama yok', Stat.dis, Rank.c, 'Finans'),
  LibQuest('Birikime para ayır', Stat.dis, Rank.c, 'Finans'),
  LibQuest('Finans / yatırım üzerine oku', Stat.intel, Rank.d, 'Finans'),
  LibQuest('Aboneliklerini gözden geçir', Stat.dis, Rank.d, 'Finans'),
  // Yaratıcılık
  LibQuest('Çizim / tasarım 30 dk', Stat.foc, Rank.c, 'Yaratıcılık'),
  LibQuest('Müzik aleti çal', Stat.foc, Rank.c, 'Yaratıcılık', target: 30, unit: 'dakika'),
  LibQuest('Yazı yaz', Stat.intel, Rank.c, 'Yaratıcılık', target: 500, unit: 'kelime'),
  LibQuest('Yeni bir fikir defterine 5 fikir', Stat.intel, Rank.d, 'Yaratıcılık'),
  LibQuest('Fotoğraf çek / düzenle', Stat.foc, Rank.e, 'Yaratıcılık'),
  LibQuest('Kendi projen: 1 saat üret', Stat.intel, Rank.b, 'Yaratıcılık'),
  // Üniversite
  LibQuest('Derse zamanında gir', Stat.dis, Rank.d, 'Üniversite'),
  LibQuest('Ders notlarını temize çek', Stat.intel, Rank.c, 'Üniversite'),
  LibQuest('Bugünün dersini tekrar et (30 dk)', Stat.intel, Rank.c, 'Üniversite'),
  LibQuest('Ödev / proje: bir adım ilerlet', Stat.intel, Rank.b, 'Üniversite'),
  LibQuest('Sınav pomodorosu', Stat.foc, Rank.b, 'Üniversite', target: 4, unit: 'pomodoro'),
  LibQuest('Çıkmış soru çöz', Stat.intel, Rank.b, 'Üniversite', target: 10, unit: 'soru'),
  LibQuest('Hocaya soru sor / ofis saati', Stat.dis, Rank.c, 'Üniversite'),
  LibQuest('Kütüphanede çalış', Stat.foc, Rank.c, 'Üniversite'),
  LibQuest('Lab / rapor üzerinde çalış', Stat.intel, Rank.b, 'Üniversite'),
  LibQuest('Haftalık ders planı yap', Stat.foc, Rank.d, 'Üniversite'),
  LibQuest('Akademik İngilizce: 1 makale özeti', Stat.intel, Rank.c, 'Üniversite'),
  LibQuest('Çalışma grubuyla buluş', Stat.vit, Rank.c, 'Üniversite', area: Area.bond),
  // Beslenme
  LibQuest('Kahvaltı yap', Stat.vit, Rank.e, 'Sağlık'),
  LibQuest('Her öğünde protein', Stat.vit, Rank.d, 'Sağlık'),
  LibQuest('Şekerli içecek yok', Stat.dis, Rank.c, 'Sağlık'),
  LibQuest('Paketli atıştırmalık yok', Stat.dis, Rank.c, 'Sağlık'),
  LibQuest('Yarının yemeğini hazırla', Stat.dis, Rank.d, 'Sağlık'),
  LibQuest('Yemeği ekransız ve yavaş ye', Stat.foc, Rank.e, 'Sağlık'),
  // İlişkiler
  LibQuest('Biriyle telefonsuz sohbet', Stat.vit, Rank.d, 'Sosyal'),
  LibQuest('Sevdiğin biriyle kaliteli zaman', Stat.vit, Rank.c, 'Sosyal'),
  LibQuest('Eski bir arkadaşa yaz', Stat.vit, Rank.d, 'Sosyal'),
  LibQuest('Birini dinle, sözünü kesme', Stat.dis, Rank.d, 'Sosyal'),
  LibQuest('Birine içten iltifat et', Stat.vit, Rank.e, 'Sosyal'),
  // Ekstra
  LibQuest('Akşam yürüyüşü', Stat.vit, Rank.d, 'Beden'),
  LibQuest('Dumbbell / ağırlık seti', Stat.str, Rank.b, 'Beden', target: 5, unit: 'set'),
  LibQuest('Gün sonu: yarının 3 önceliğini yaz', Stat.foc, Rank.e, 'Odak', area: Area.purpose),
  LibQuest('Dijital gün batımı (22:00 ekran yok)', Stat.dis, Rank.c, 'Disiplin', area: Area.rest),
];

// ═════════════════════════ HEDEF ŞABLONLARI ═════════════════════════

class GoalTemplate {
  final String title;
  final String why;
  final Stat stat;
  final List<String> steps;
  const GoalTemplate(this.title, this.why, this.stat, this.steps);
}

const goalTemplates = [
  GoalTemplate('İlk 5K koşusu', 'Dayanıklılığımı kanıtlamak', Stat.vit, [
    '1 km durmadan koş',
    '2 km durmadan koş',
    '3 km durmadan koş',
    '5 km\'yi yürüyüşle tamamla',
    '5 km durmadan koş',
  ]),
  GoalTemplate('100 şınav tek seferde', 'Gücümü sınamak', Stat.str, [
    '20 şınav',
    '40 şınav',
    '60 şınav',
    '80 şınav',
    '100 şınav',
  ]),
  GoalTemplate('Bir kitap bitir', 'Her ay bir kitap', Stat.intel, [
    'Kitabı seç',
    '%25',
    '%50',
    '%75',
    'Bitir ve 5 cümlelik özet yaz',
  ]),
  GoalTemplate('Portfolyo projesi yayınla', 'Hocalara ve şirketlere göstermek', Stat.intel, [
    'Fikir ve kapsamı yaz',
    'Repo ve iskelet',
    'Çekirdek özellik çalışıyor',
    'README + ekran görüntüleri',
    'Demo / deploy',
    'LinkedIn\'de paylaş',
  ]),
  GoalTemplate('İngilizce bir seviye atla', 'Global fırsatlar', Stat.intel, [
    'Seviye testine gir',
    '30 gün kelime çalış',
    '10 konuşma pratiği',
    '1 İngilizce kitap bitir',
    'Tekrar test',
  ]),
  GoalTemplate('30 gün dijital detoks', 'Dikkatimi geri almak', Stat.dis, [
    'Ekran süresi ölç',
    'Gereksiz uygulamaları sil',
    '7 gün < 2 saat',
    '21 gün < 2 saat',
    '30 gün tamam',
  ]),
  GoalTemplate('Acil durum fonu', 'Güvende hissetmek', Stat.dis, [
    'Bütçe çıkar',
    'Hedef tutarı belirle',
    '%25 biriktir',
    '%50 biriktir',
    '%100 biriktir',
  ]),
  GoalTemplate('Sağlıklı beslenme düzeni', 'Enerjim günü taşısın', Stat.vit, [
    '7 gün kahvaltı',
    '14 gün şekerli içecek yok',
    'Haftalık yemek planı yap',
    '21 gün her gün 8 bardak su',
    '30 gün düzen',
  ]),
  GoalTemplate('İlişkilerimi güçlendir', 'Önemli insanlar hayatımda kalsın', Stat.vit, [
    'Önemli 5 kişiyi listele',
    'Her birine bu hafta ulaş',
    'Ailemle bir gün geçir',
    'Bir arkadaşla plan yap ve uygula',
    '30 gün kimseyi ihmal etme',
  ]),
  GoalTemplate('Dönemi yüksek ortalamayla bitir', 'Akademik hedefime ulaşmak', Stat.intel, [
    'Tüm derslerin sınav tarihlerini gir',
    'Haftalık çalışma planı',
    'Vizelere 2 hafta önceden başla',
    'Vizeler bitti',
    'Finallere hazırlık',
    'Dönem tamam',
  ]),
  GoalTemplate('Uyku düzenini kur', 'Sabahları dinç uyanmak', Stat.vit, [
    '7 gün aynı saatte yat',
    'Yatakta telefon yok: 7 gün',
    '14 gün 7+ saat uyku',
    '30 gün düzen',
  ]),
  GoalTemplate('Sabah rutini kur', 'Günü ben yöneteyim', Stat.foc, [
    '7 gün aynı saatte kalk',
    'Rutini yaz (5 adım)',
    '14 gün uygula',
    '30 gün uygula',
  ]),
];

// ═════════════════════════ KAYIP KAYITLAR (HİKAYE) ═════════════════════════

class LoreChapter {
  final String id;
  final int level;
  final String title;
  final String body;
  const LoreChapter(this.id, this.level, this.title, this.body);
}

const loreChapters = [
  LoreChapter('l1', 1, 'Kayıt 001 · Mavi Pencere',
      'Çoğu insan uyurken yaşar. Gözleri açıktır ama günleri otomatik pilotta geçer: kalk, kaydır, ertele, pişman ol, tekrarla.\n\n'
          'O gece ekranında mavi bir pencere belirdi.\n\n'
          '[SİSTEM] Uyanma şartları karşılandı.\n\n'
          'Bir hata sandın, kapatmaya çalıştın. Pencere kapanmadı. Sadece bekledi. Sanki seni yıllardır tanıyormuş gibi.'),
  LoreChapter('l2', 3, 'Kayıt 002 · Küçük Kapılar',
      'İlk görevler gülünç derecede basitti. Şınav. Su. Birkaç sayfa kitap.\n\n'
          '"Bu mu?" diye sordun. "Güçlenmek bu kadar basit olamaz."\n\n'
          '[SİSTEM] Büyük kapılar küçük kapılardan geçenlere açılır.\n\n'
          'Görevleri yaptıkça bir şey fark ettin. Zor olan görevler değildi. Zor olan, her gün yeniden başlamaktı.'),
  LoreChapter('l3', 5, 'Kayıt 003 · Uyuyanlar Şehri',
      'Etrafına baktığında herkesin aynı döngüde olduğunu gördün. Herkes "yarın"dan bahsediyordu. Yarın başlarım, yarın değişirim.\n\n'
          '[SİSTEM] Döngü bir zindandır. Çoğu insan çıkışın var olduğunu bilmez.\n\n'
          'Bu sefer pencerenin altında küçük bir not daha vardı. Neredeyse görünmeyecek kadar soluk:\n\n'
          '"Sen biliyorsun."'),
  LoreChapter('l4', 8, 'Kayıt 004 · Sonsuz Merdiven',
      'Bir gün görevleri bıraktın. Sadece bir gün.\n\n'
          'O gece rüyanda bitmeyen bir merdiven gördün. Her basamağa ertelediğin bir şey yazılmıştı. Çıktıkça basamaklar ağırlaşıyordu.\n\n'
          '[SİSTEM] Ceza bir intikam değildir. Ertelediğin her şeyin gerçek ağırlığıdır.\n\n'
          'Uyandığında ilk iş görevleri açtın.'),
  LoreChapter('l5', 10, 'Kayıt 005 · İlk Rütbe',
      'D-Rütbe. Ekranda parlayan tek bir harf.\n\n'
          'Kimse fark etmedi. Ne ailen, ne arkadaşların. Ama sen fark ettin: merdivenleri artık nefes nefese çıkmıyordun. '
          'Sabahları alarmla kavga etmiyordun.\n\n'
          '[SİSTEM] Rütbe başkalarının seni nasıl gördüğü değildir. Kendine verdiğin sözü kaç kez tuttuğundur.'),
  LoreChapter('l6', 13, 'Kayıt 006 · Fısıltı',
      'Sistemin mesajlarında tanıdık bir ton yakaladın. Kullandığı kelimeler, cümle kuruşu... Senin gibiydi.\n\n'
          '"Sen kimsin?" diye yazdın.\n\n'
          '[ERİŞİM REDDEDİLDİ] Seviye yetersiz.\n\n'
          'Ama pencere kapanmadan önce bir saniyeliğine başka bir satır belirdi ve kayboldu:\n\n'
          '"...henüz değil."'),
  LoreChapter('l7', 16, 'Kayıt 007 · Gölgeden Doğanlar',
      'İlk bossunla karşılaştığında onu tanıdın. Aylardır ertelediğin o büyük hedefti. Sadece artık bir şekli vardı.\n\n'
          '[SİSTEM] Her boss ertelediğin bir kararın gölgesidir. Ne kadar beklersen o kadar büyür.\n\n'
          'Kılıcını kaldırdığında korkunun aslında bir uyarı değil, bir davet olduğunu anladın.'),
  LoreChapter('l8', 20, 'Kayıt 008 · Kırık Ayna',
      'Sabah aynaya baktığında bir anlığına başka birini gördün. Daha dik duran, gözleri daha net bakan biri.\n\n'
          'Göz kırptın, gitti.\n\n'
          '[SİSTEM] Gördüğün bir hayal değildi. Bir koordinattı.\n\n'
          'Neye ait bir koordinat olduğunu soramadan pencere kapandı.'),
  LoreChapter('l9', 25, 'Kayıt 009 · Arşiv',
      'Sistemin derinliklerinde bir arşiv buldun: senden önce uyanmış oyuncuların kayıtları.\n\n'
          'Çoğu yarım kalmıştı. En sık görülen son kayıt aynıydı: Gün 21.\n\n'
          '[SİSTEM] Ortalama bırakma günü: 21. Alışkanlık o gün en ağırdır, çünkü artık heyecan bitmiş ama karakter henüz oluşmamıştır.\n\n'
          'Sen 21. günü geçtin. Arşive yeni bir satır eklendi. Adın.'),
  LoreChapter('l10', 30, 'Kayıt 010 · Kural Sıfır',
      'Uzun zamandır merak ettiğin soruyu sordun: "Bana bu gücü sen mi veriyorsun?"\n\n'
          '[SİSTEM] Hayır.\n'
          '[SİSTEM] Sistem kimseyi güçlendirmez. Sadece görünür kılar.\n'
          '[SİSTEM] Her XP zaten yaptığın bir şeyin gölgesidir.\n\n'
          'O gün ilk kez seviye barına değil, kendine baktın.'),
  LoreChapter('l11', 40, 'Kayıt 011 · Kapının Öte Yanı',
      'Aynadaki koordinatı çözdün. Bir yer değildi. Bir tarihti.\n\n'
          'Gelecekten bir tarih.\n\n'
          '[SİSTEM] Kaynak doğrulandı. Gönderen: ████████\n\n'
          'Pencerenin rengi ilk kez değişti. Mavi değil, senin seçtiğin renkte parlıyordu.'),
  LoreChapter('l12', 50, 'Kayıt 012 · Uyanış',
      'Gerçeği öğrendin.\n\n'
          'Sistem bir yapay zeka değildi. Bir tanrı değildi. Bir hata değildi.\n\n'
          'Sistem, gelecekteki sendin. Bütün görevleri, bütün cezaları, bütün o "Kalk." mesajlarını zamanın içinden sana o göndermişti. '
          'Çünkü bir zamanlar biri de ona göndermişti.\n\n'
          '[SİSTEM] Şimdi sıra sende. Bir gün sen de geçmişe yazacaksın.'),
  LoreChapter('l13', 70, 'Kayıt 013 · Hükümdar',
      'Artık pencereye ihtiyacın yok. Görevleri sistem söylediği için değil, kim olduğun için yapıyorsun.\n\n'
          'Son bir mesaj geldi. İmzasızdı ama el yazısını tanıdın. Seninkiydi.\n\n'
          '"Teşekkür ederim. Vazgeçmediğin için."\n\n'
          '[SİSTEM] Oyuncu statüsü kalıcı hale getirildi.'),
];

// ═════════════════════════ MEYDAN OKUMALAR ═════════════════════════

class ChallengeDef {
  final String id;
  final String text;
  final String counter; // quests, xp, focus, hard, side, journal, milestone, clear, str, intel, dis, vit, foc
  final int target;
  final Rarity reward;
  const ChallengeDef(this.id, this.text, this.counter, this.target, this.reward);
}

const dailyChallenges = [
  ChallengeDef('d_q3', '3 görev tamamla', 'quests', 3, Rarity.common),
  ChallengeDef('d_q5', '5 görev tamamla', 'quests', 5, Rarity.rare),
  ChallengeDef('d_xp100', 'Bugün 100 XP kazan', 'xp', 100, Rarity.common),
  ChallengeDef('d_xp200', 'Bugün 200 XP kazan', 'xp', 200, Rarity.rare),
  ChallengeDef('d_f25', 'Zindanda 25 dk geçir', 'focus', 25, Rarity.common),
  ChallengeDef('d_f60', 'Zindanda 60 dk geçir', 'focus', 60, Rarity.rare),
  ChallengeDef('d_hard', 'A veya S rütbe bir görev bitir', 'hard', 1, Rarity.rare),
  ChallengeDef('d_str', '2 STR görevi tamamla', 'str', 2, Rarity.common),
  ChallengeDef('d_int', '2 INT görevi tamamla', 'intel', 2, Rarity.common),
  ChallengeDef('d_dis', 'Bir DIS görevi tamamla', 'dis', 1, Rarity.common),
  ChallengeDef('d_vit', 'Bir VIT görevi tamamla', 'vit', 1, Rarity.common),
  ChallengeDef('d_foc', 'Bir FOC görevi tamamla', 'foc', 1, Rarity.common),
  ChallengeDef('d_journal', 'Savaş günlüğüne yaz', 'journal', 1, Rarity.common),
  ChallengeDef('d_side', 'Bir yan görev bitir', 'side', 1, Rarity.common),
  ChallengeDef('d_clear', 'Tüm zorunlu görevleri bitir', 'clear', 1, Rarity.common),
  ChallengeDef('d_ms', 'Bir hedef adımı tamamla', 'milestone', 1, Rarity.rare),
];

const weeklyChallenges = [
  ChallengeDef('w_q20', 'Bu hafta 20 görev', 'quests', 20, Rarity.epic),
  ChallengeDef('w_q35', 'Bu hafta 35 görev', 'quests', 35, Rarity.legendary),
  ChallengeDef('w_xp1000', 'Bu hafta 1000 XP', 'xp', 1000, Rarity.epic),
  ChallengeDef('w_f180', 'Zindanda 3 saat', 'focus', 180, Rarity.epic),
  ChallengeDef('w_c5', '5 temiz gün', 'clear', 5, Rarity.epic),
  ChallengeDef('w_c7', '7/7 temiz gün', 'clear', 7, Rarity.legendary),
  ChallengeDef('w_hard5', '5 tane A/S görev', 'hard', 5, Rarity.epic),
  ChallengeDef('w_j5', '5 gün günlük yaz', 'journal', 5, Rarity.rare),
  ChallengeDef('w_ms3', '3 hedef adımı', 'milestone', 3, Rarity.epic),
  ChallengeDef('w_str8', '8 STR görevi', 'str', 8, Rarity.rare),
  ChallengeDef('w_int8', '8 INT görevi', 'intel', 8, Rarity.rare),
];

// ═════════════════════════ YETENEK AĞACI ═════════════════════════

class SkillDef {
  final String id;
  final String name;
  final String desc;
  final IconData icon;
  final int level;
  final int cost;
  final String? requires;
  const SkillDef(this.id, this.name, this.desc, this.icon, this.level, this.cost, [this.requires]);
}

const skillDefs = [
  SkillDef('second_wind', 'İkinci Nefes', 'Günün ilk görevi 2x XP verir.', Icons.air, 3, 1),
  SkillDef('xp1', 'Savaşçı Ruhu I', 'Tüm görevlerden +%10 XP.', Icons.trending_up, 4, 1),
  SkillDef('str_m', 'Kas Hafızası', 'STR görevleri +1 ekstra stat verir.', Icons.fitness_center, 5, 1),
  SkillDef('int_m', 'Keskin Zihin', 'INT görevleri +1 ekstra stat verir.', Icons.menu_book, 5, 1),
  SkillDef('dis_m', 'Çelik İrade', 'DIS görevleri +1 ekstra stat verir.', Icons.shield_outlined, 6, 1),
  SkillDef('vit_m', 'Yenilenme', 'VIT görevleri +1 ekstra stat verir.', Icons.favorite_border, 6, 1),
  SkillDef('foc_m', 'Kartal Gözü', 'FOC görevleri +1 ekstra stat verir.', Icons.center_focus_strong, 6, 1),
  SkillDef('focus_m', 'Zindan Ustalığı', 'Zindan seanslarından 1.5x XP.', Icons.timer_outlined, 7, 2),
  SkillDef('resist', 'Acıya Dayanıklılık', 'Zor mod XP kayıpları yarıya iner.', Icons.healing, 8, 1),
  SkillDef('shield', 'Kalkan Ustası', 'Her hafta 1 seri kalkanı. Kaçırılan bir gün seriyi kırmaz.', Icons.security, 9, 2),
  SkillDef('slayer', 'Boss Katili', 'Bosslara 1.5x hasar.', Icons.whatshot, 10, 2),
  SkillDef('lucky', 'Şans Tılsımı', 'Sandıkların %25 ihtimalle bir üst nadirliğe yükselir.', Icons.casino_outlined, 12, 2),
  SkillDef('xp2', 'Savaşçı Ruhu II', 'Tüm görevlerden +%15 XP daha.', Icons.keyboard_double_arrow_up, 15, 2, 'xp1'),
  SkillDef('collector', 'Hazine Koleksiyoncusu', 'Temiz günler 1 ekstra sandık verir.', Icons.inventory_2_outlined, 18, 2),
  SkillDef('scholar', 'Kadim Bilgi', 'Hedef adımları 2x XP verir.', Icons.auto_stories, 22, 2),
  SkillDef('berserk', 'Öfke Modu', 'Bir boss %50 altına düşünce hasarın 2x olur.', Icons.flash_on, 28, 3, 'slayer'),
  SkillDef('monarch', 'Hükümdarın İradesi', 'Tüm görevlerden +%30 XP daha.', Icons.workspace_premium, 40, 4, 'xp2'),
];

SkillDef? skillById(String id) {
  for (final s in skillDefs) {
    if (s.id == id) return s;
  }
  return null;
}

// ═════════════════════════ BOSS FORMLARI ═════════════════════════

class BossKind {
  final String name;
  final IconData icon;
  final Color color;
  const BossKind(this.name, this.icon, this.color);
}

const bossKinds = [
  BossKind('Alev Ejderi', Icons.local_fire_department, Color(0xFFFF5C3B)),
  BossKind('Taş Golem', Icons.landscape, Color(0xFFB8A27A)),
  BossKind('Gölge Lordu', Icons.dark_mode, Color(0xFFA77BFF)),
  BossKind('Fırtına Hydrası', Icons.thunderstorm, Color(0xFF4FA8FF)),
  BossKind('Buz Titanı', Icons.ac_unit, Color(0xFFB8F1FF)),
  BossKind('Erteleme İblisi', Icons.hourglass_bottom, Color(0xFFFF3B5C)),
];

// ═════════════════════════ GİRİŞ ÖDÜLLERİ ═════════════════════════

const loginRewards = [
  '+30 XP',
  'Sıradan sandık',
  '+60 XP',
  'Sıradan sandık',
  '+1 stat puanı',
  'Nadir sandık',
  'Epik sandık',
];

// ═════════════════════════ REPLİKLER ═════════════════════════

const battleLines = [
  'Dün ne olduğun önemli değil. Bugün kılıcını kaldır.',
  'Zayıflık bir durum, kader değil. Kalk ve kas.',
  'Kimse seni kurtarmaya gelmiyor. Kendi ordun ol.',
  'Her tekrar, gelecekteki sana atılmış bir imza.',
  'Konfor alanı bir hücre. Kapıyı içeriden kır.',
  'Motivasyon gelir gider. Disiplin kalıcıdır.',
  'Bugün acı çek, yarın hükmet.',
  'Seviye atlamak isteyen, önce terlemeyi kabul eder.',
  'Sınırın dediğin şey, henüz zorlamadığın kapı.',
  'Yorgunluk geçer. Bıraktığın gün seninle kalır.',
  'Asıl düşman aynada. Onu her gün yen.',
  'Küçük görevler, büyük savaşçılar yaratır.',
  'Gölgede antrenman yap ki ışıkta parlayasın.',
  'Bahane üretenler E-rütbede kalır.',
  'Bir gün değil. Birinci gün.',
  'Ağır olan yük değil, ertelemek.',
  'Sistem seni seçti. Hakkını ver.',
  'Savaş zor diye geri çekilen hiçbir zaman güçlenmez.',
  'Bugünün terini yarının zaferi öder.',
  'Herkes güçlü olmak ister. Az kişi bedelini öder.',
  'Durmak yok. Yavaş gitmek serbest.',
  'Seri, karakterin kanıtıdır.',
  'İlk adım en ağırıdır. Sonrası sadece momentum.',
  'Kendi efsaneni yazmak için kalemi bugün eline al.',
  'Kas acısı geçicidir. Gurur kalıcı.',
  'Sen bir NPC değilsin. Ana karakter gibi yaşa.',
  'Bir gün daha kazan. Sonra bir gün daha.',
  'Karanlık ne kadar derinse, uyanış o kadar parlak.',
  'Pes etmek bir seçenek ama senin seçeneğin değil.',
  'Görevi tamamla. Sistem gerisini hatırlar.',
  'Kılıç bilenmeden keskinleşmez.',
  'Dünkü sen bugün seni izliyor. Utandırma.',
  'Herkes uyurken antrenman yapan kazanır.',
  'Sessizce çalış. Sonuçlar gürültü yapsın.',
  'Rahatlık seni öldürmez ama yaşatmaz da.',
  'Zirvede kalabalık yok. Gel.',
  'Bugün kimse görmese de sen gördün. Yeter.',
  'Korku bir duvar değil, bir kapı.',
  'Yenilmek son değil. Kalkmamak son.',
  'Kendi sınırını kır, başkasınınkini değil.',
];

const systemGreetings = [
  '[SİSTEM] Günlük görevler verildi.',
  '[SİSTEM] Oyuncu uyandı. Görevler bekliyor.',
  '[SİSTEM] Yeni gün. Yeni hasar. Yeni seviye.',
  '[SİSTEM] Zorunlu görevler tamamlanmazsa ceza uygulanır.',
  '[SİSTEM] Kapılar açık. Girmek sana kalmış.',
  '[SİSTEM] Bugün seni dünden güçlü görmek istiyorum.',
  '[SİSTEM] Sandıklar sabırsızlanıyor.',
];

const levelUpLines = [
  'Güç damarlarında dolaşıyor.',
  'Eski sen geride kaldı.',
  'Sistem ilerlemeni kaydetti.',
  'Bir basamak daha. Zirve bekliyor.',
  'Gölgen bile daha uzun artık.',
  'Bu daha başlangıç.',
];

const questDoneLines = [
  'Görev tamamlandı.',
  'Hasar verildi.',
  'Bir adım daha güçlü.',
  'Sistem onayladı.',
  'Temiz iş.',
  'Kritik vuruş.',
  'Düşman geriliyor.',
];


// ═════════════════════════ V3: TANIŞMA & KİŞİSELLEŞTİRME ═════════════════════════

class EnemyDef {
  final String id;
  final String label;
  final IconData icon;
  final List<String> lines;
  const EnemyDef(this.id, this.label, this.icon, this.lines);
}

const enemyDefs = [
  EnemyDef('erteleme', 'Erteleme', Icons.hourglass_empty, [
    '[SİSTEM] "Sonra yaparım" bugün yasak.',
    '[SİSTEM] Ertelemek, bugünün yükünü yarına faiziyle devretmektir.',
    '[SİSTEM] İlk 5 dakikayı başlat. Gerisi gelir.',
  ]),
  EnemyDef('telefon', 'Telefon / sosyal medya', Icons.phone_iphone, [
    '[SİSTEM] Telefon bugün de seni çağıracak. Cevap verme.',
    '[SİSTEM] Sonsuz kaydırma bir zindan. Çıkışı sen seçersin.',
    '[SİSTEM] Bildirimler başkasının gündemi. Seninki burada.',
  ]),
  EnemyDef('uyku', 'Düzensiz uyku', Icons.bedtime_off_outlined, [
    '[SİSTEM] Bu gece erken yat. Yarınki sen teşekkür edecek.',
    '[SİSTEM] Uyku bir zayıflık değil, en güçlü buff.',
  ]),
  EnemyDef('motivasyon', 'Motivasyon eksikliği', Icons.battery_1_bar, [
    '[SİSTEM] Motivasyon bekleme. Hareket et, motivasyon arkadan gelir.',
    '[SİSTEM] Bugün sadece bir görev. Bir tane. Başla.',
  ]),
  EnemyDef('daginiklik', 'Dağınıklık / plansızlık', Icons.shuffle, [
    '[SİSTEM] Planı olmayan gün, başkasının planına hizmet eder.',
    '[SİSTEM] 3 öncelik yaz. Gerisi gürültü.',
  ]),
  EnemyDef('stres', 'Stres / kaygı', Icons.waves, [
    '[SİSTEM] Nefes al. Kontrol edebildiğine odaklan.',
    '[SİSTEM] Zihin bir savaş alanı değil. Bugün 10 dakika sessizlik.',
  ]),
  EnemyDef('yalnizlik', 'Yalnızlık', Icons.person_outline, [
    '[SİSTEM] Bugün birine ulaş. Güç, bağlarla çoğalır.',
  ]),
  EnemyDef('beslenme', 'Kötü beslenme', Icons.fastfood_outlined, [
    '[SİSTEM] Yakıtın kaliteliyse motorun güçlü çalışır.',
    '[SİSTEM] Bugün su ve gerçek yemek. Basit.',
  ]),
];

EnemyDef? enemyById(String id) {
  for (final e in enemyDefs) {
    if (e.id == id) return e;
  }
  return null;
}

const valueOptions = [
  'Disiplin', 'Özgürlük', 'Aile', 'Başarı', 'Sağlık', 'Bilgi', 'Cesaret', 'Dürüstlük',
  'Üretkenlik', 'Huzur', 'Sadakat', 'Liderlik', 'Yaratıcılık', 'Merak', 'İnanç', 'Bağımsızlık',
];

/// Her alan için sistemin önerdiği görevler (öncelik sırasıyla)
List<String> areaPicks(Area a, Profile p) {
  switch (a) {
    case Area.body:
      if (p.exerciseDays <= 1) return ['Adım', '15 dk esneme / mobilite', 'Şınav', 'Plank', 'Akşam yürüyüşü'];
      if (p.exerciseDays <= 3) return ['Şınav', 'Koşu', 'Squat', 'Plank', 'İp atlama'];
      return ['Spor salonu antrenmanı', 'Barfiks', 'Koşu', 'Dumbbell / ağırlık seti', 'Şınav'];
    case Area.mind:
      if (p.isStudent) {
        return ['1 saat ders çalış', 'Bugünün dersini tekrar et (30 dk)', 'Derse zamanında gir', 'Kitap oku',
          'Ödev / proje: bir adım ilerlet', 'Algoritma sorusu çöz'];
      }
      return ['Kitap oku', 'Online kurs: 1 ders', 'Derin çalışma bloğu', 'Yeni dil: 20 dk pratik', 'Bir makale / paper oku'];
    case Area.rest:
      if (p.sleepHours < 7) {
        return ['7+ saat uyu', '00:00\'dan önce yat', 'Telefon yatak odasına girmez', '10 dk meditasyon',
          'Dijital gün batımı (22:00 ekran yok)'];
      }
      return ['10 dk meditasyon', 'Ekransız 1 saat', 'Nefes egzersizi (4-7-8)', 'Doğada yürüyüş', '00:00\'dan önce yat'];
    case Area.fuel:
      return ['Su iç', 'Kahvaltı yap', 'Sebze / meyve ye', 'Şekerli içecek yok', 'Her öğünde protein', 'Evde yemek yap'];
    case Area.bond:
      return ['Biriyle telefonsuz sohbet', 'Ailene vakit ayır', 'Bir arkadaşını ara', 'Teşekkür mesajı gönder',
        'Sevdiğin biriyle kaliteli zaman'];
    case Area.purpose:
      final list = <String>[];
      if (p.enemies.contains('telefon') || p.screenHours >= 5) list.add('Sosyal medya 1 saatten az');
      if (p.enemies.contains('erteleme')) list.add('Ertelediğin bir işi bitir');
      if (p.enemies.contains('daginiklik')) list.add('Günü planla (sabah)');
      list.addAll(['Günü planla (sabah)', 'Ertelediğin bir işi bitir', 'Yatağını topla',
        'Gün sonu: yarının 3 önceliğini yaz', 'Şükür listesi (3 madde)']);
      return list;
  }
  // ignore: dead_code
  return const [];
}

String goalForArea(Area a, Profile p) => switch (a) {
      Area.body => p.exerciseDays <= 1 ? 'İlk 5K koşusu' : '100 şınav tek seferde',
      Area.mind => p.isStudent ? 'Dönemi yüksek ortalamayla bitir' : 'Bir kitap bitir',
      Area.rest => 'Uyku düzenini kur',
      Area.fuel => 'Sağlıklı beslenme düzeni',
      Area.bond => 'İlişkilerimi güçlendir',
      Area.purpose => p.enemies.contains('telefon') ? '30 gün dijital detoks' : 'Sabah rutini kur',
    };

GoalTemplate? goalTemplateByTitle(String t) {
  for (final g in goalTemplates) {
    if (g.title == t) return g;
  }
  return null;
}

const areaTips = {
  Area.body: [
    'Seriyi korumak için kötü günlerde bile 5 dakika hareket yeter.',
    'Antrenmandan sonra kaydet: gördüğün ilerleme seni geri getirir.',
    'Güç kademeli gelir. Her hafta küçük bir artış hedefle.',
  ],
  Area.mind: [
    'Sınav tarihlerini gir; sistem geri sayımı senin yerine tutar.',
    '25 dakikalık zindan seansları büyük konuları parçalar.',
    'Dersten sonraki 24 saat içinde tekrar, unutmayı ciddi azaltır.',
  ],
  Area.rest: [
    'Her gün aynı saatte kalkmak, uykuyu düzeltmenin en hızlı yolu.',
    'Yatmadan önceki 30 dakika ekransız olsun.',
    'Stresliyken 4-4-4-4 kutu nefesi dene: Araçlar → Nefes.',
  ],
  Area.fuel: [
    'Önce su. Yorgunluğun bir kısmı susuzluktur.',
    'Mükemmel diyet yok; tutarlı düzen var.',
    'Yarının yemeğini bugünden planlamak kötü seçimleri azaltır.',
  ],
  Area.bond: [
    'Önemli insanlarını ekle; sistem uzun süre konuşmadığında hatırlatır.',
    'Kısa bir mesaj bile bağı canlı tutar.',
    'Telefonsuz sohbet, bağ kurmanın en güçlü hali.',
  ],
  Area.purpose: [
    'Nedenini yaz. Zor anlarda sistem sana gösterecek.',
    'Bıraktığın alışkanlıkları ekle: temiz gün sayacı motive eder.',
    'Haftalık analizdeki önerileri uygula; sistem seninle birlikte öğrenir.',
  ],
};

const workoutTypes = ['Koşu', 'Ağırlık', 'Vücut ağırlığı', 'Yürüyüş', 'Bisiklet', 'Yüzme', 'Futbol / basketbol', 'Yoga / esneme', 'Dövüş sporu', 'Diğer'];

const analysisSteps = [
  'Uyku düzeni analiz ediliyor...',
  'Fiziksel kapasite ölçülüyor...',
  'Zihinsel yük hesaplanıyor...',
  'Düşmanlar tespit ediliyor...',
  'Zayıf noktalar haritalanıyor...',
  'Görevler seçiliyor...',
  'Zorluk kalibre ediliyor...',
  'Kişisel program oluşturuldu.',
];
