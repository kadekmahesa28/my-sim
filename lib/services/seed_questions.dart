import '../models/question.dart';

class _SeedQuestion {
  const _SeedQuestion({
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.category,
    required this.explanation,
  });

  final String text;
  final List<String> options;
  final int correctIndex;
  final QuestionCategory category;
  final String explanation;
}

const List<_SeedQuestion> _seeds = <_SeedQuestion>[
  _SeedQuestion(
    text: 'Apa yang harus dilakukan saat melihat rambu STOP?',
    options: <String>[
      'Memperlambat, lalu langsung melaju.',
      'Berhenti penuh dan pastikan jalan aman.',
      'Membunyikan klakson sebelum melaju.',
      'Melaju jika tidak ada kendaraan di depan.',
    ],
    correctIndex: 1,
    category: QuestionCategory.rambu,
    explanation:
        'Rambu STOP mewajibkan pengemudi berhenti penuh. Lanjutkan perjalanan '
        'setelah memastikan persimpangan aman.',
  ),
  _SeedQuestion(
    text:
        'Rambu berbentuk lingkaran dengan warna dasar biru dan lambang putih '
        'termasuk jenis rambu apa?',
    options: <String>[
      'Rambu larangan',
      'Rambu perintah',
      'Rambu peringatan',
      'Rambu petunjuk',
    ],
    correctIndex: 1,
    category: QuestionCategory.rambu,
    explanation:
        'Rambu perintah umumnya berbentuk lingkaran berwarna dasar biru dengan '
        'lambang putih, dan wajib dipatuhi pengguna jalan.',
  ),
  _SeedQuestion(
    text:
        'Rambu berbentuk lingkaran dengan garis tepi merah dan lambang hitam '
        'termasuk kelompok rambu apa?',
    options: <String>[
      'Rambu larangan',
      'Rambu peringatan',
      'Rambu perintah',
      'Rambu petunjuk',
    ],
    correctIndex: 0,
    category: QuestionCategory.rambu,
    explanation:
        'Lingkaran bergaris tepi merah menandakan larangan, misalnya dilarang '
        'masuk atau batas kecepatan maksimum.',
  ),
  _SeedQuestion(
    text:
        'Rambu berbentuk belah ketupat dengan warna dasar kuning berfungsi '
        'sebagai apa?',
    options: <String>[
      'Rambu perintah',
      'Rambu petunjuk arah',
      'Rambu peringatan',
      'Rambu larangan',
    ],
    correctIndex: 2,
    category: QuestionCategory.rambu,
    explanation:
        'Rambu peringatan berbentuk belah ketupat kuning, misalnya peringatan '
        'jalan licin atau banyak anak sekolah.',
  ),
  _SeedQuestion(
    text:
        'Rambu persegi dengan warna dasar hijau atau biru umumnya berisi '
        'informasi apa?',
    options: <String>[
      'Larangan berhenti',
      'Batas kecepatan',
      'Perintah berbelok',
      'Petunjuk lokasi dan arah',
    ],
    correctIndex: 3,
    category: QuestionCategory.rambu,
    explanation:
        'Rambu petunjuk berwarna dasar hijau atau biru memberikan informasi '
        'lokasi, jarak, dan arah menuju suatu tempat.',
  ),
  _SeedQuestion(
    text: 'Apa arti marka jalan berupa garis utuh di tengah jalan raya?',
    options: <String>[
      'Kendaraan dilarang melintasi atau mendahului garis tersebut.',
      'Kendaraan boleh mendahului kapan saja.',
      'Garis tersebut hanya sebagai hiasan jalan.',
      'Kendaraan wajib memarkir di atas garis.',
    ],
    correctIndex: 0,
    category: QuestionCategory.rambu,
    explanation:
        'Garis utuh menunjukkan larangan melintas atau mendahului. Pengemudi '
        'tetap berada pada lajurnya.',
  ),
  _SeedQuestion(
    text: 'Marka garis putus-putus di tengah jalan menunjukkan bahwa pengemudi...',
    options: <String>[
      'wajib berhenti sebelum garis',
      'dilarang berpindah lajur',
      'boleh melintas jika keadaan aman',
      'harus menyalakan lampu hazard',
    ],
    correctIndex: 2,
    category: QuestionCategory.rambu,
    explanation:
        'Garis putus-putus memberi izin melintas atau mendahului selama '
        'situasi di jalan dinilai aman.',
  ),
  _SeedQuestion(
    text:
        'Ketika lampu lalu lintas berwarna kuning menyala, tindakan yang tepat '
        'adalah...',
    options: <String>[
      'Mempercepat kendaraan agar tidak tertinggal.',
      'Bersiap berhenti kecuali sudah terlalu dekat dengan garis henti.',
      'Berhenti dan memundurkan kendaraan.',
      'Melaju terus tanpa memperhatikan kondisi.',
    ],
    correctIndex: 1,
    category: QuestionCategory.rambu,
    explanation:
        'Lampu kuning adalah peringatan bahwa lampu merah akan menyala. '
        'Bersiaplah berhenti dengan aman, kecuali sudah terlalu dekat.',
  ),
  _SeedQuestion(
    text: 'Rambu berbentuk huruf P yang dicoret merah memiliki arti...',
    options: <String>[
      'Dilarang parkir',
      'Dilarang berhenti',
      'Area parkir wajib',
      'Parkir hanya untuk bus',
    ],
    correctIndex: 0,
    category: QuestionCategory.rambu,
    explanation:
        'Huruf P yang dicoret merah menandakan dilarang parkir. Rambu dilarang '
        'berhenti biasanya memakai tanda silang pada huruf P.',
  ),
  _SeedQuestion(
    text: 'Rambu lingkaran merah dengan garis putih melintang horizontal berarti...',
    options: <String>[
      'Jalan satu arah',
      'Batas kecepatan',
      'Dilarang berhenti',
      'Dilarang masuk',
    ],
    correctIndex: 3,
    category: QuestionCategory.rambu,
    explanation:
        'Rambu dilarang masuk melarang kendaraan memasuki jalan tersebut dari '
        'arah rambu dipasang.',
  ),
  _SeedQuestion(
    text: 'Rambu bulat dengan angka 60 di dalam lingkaran merah berarti...',
    options: <String>[
      'Jarak minimum antarkendaraan 60 meter',
      'Kecepatan maksimum 60 kilometer per jam',
      'Batas waktu melintas 60 detik',
      'Lebar jalan 60 sentimeter',
    ],
    correctIndex: 1,
    category: QuestionCategory.rambu,
    explanation:
        'Angka di dalam lingkaran merah menandakan batas kecepatan maksimum '
        'yang boleh dilampaui pengemudi.',
  ),
  _SeedQuestion(
    text:
        'Saat lampu lalu lintas berwarna merah, kendaraan harus berhenti di...',
    options: <String>[
      'Garis henti sebelum persimpangan',
      'Tengah persimpangan',
      'Bahu jalan di seberang',
      'Trotoar terdekat',
    ],
    correctIndex: 0,
    category: QuestionCategory.rambu,
    explanation:
        'Lampu merah mewajibkan kendaraan berhenti sebelum garis henti agar '
        'persimpangan tetap bebas dari kendaraan.',
  ),
  _SeedQuestion(
    text: 'Isyarat lampu sein wajib dinyalakan ketika pengemudi akan...',
    options: <String>[
      'Mengurangi kecepatan mendadak',
      'Berbelok atau berpindah lajur',
      'Berhenti di lampu merah',
      'Membunyikan klakson',
    ],
    correctIndex: 1,
    category: QuestionCategory.etika,
    explanation:
        'Lampu sein memberi tahu pengguna jalan lain tentang arah pergerakan '
        'kendaraan sebelum berbelok atau berpindah lajur.',
  ),
  _SeedQuestion(
    text:
        'Mengapa pengemudi perlu menjaga jarak aman dengan kendaraan di depan?',
    options: <String>[
      'Agar bisa mendahului dari lajur kiri',
      'Supaya kendaraan di depan menambah kecepatan',
      'Agar memiliki ruang untuk berhenti saat mendadak',
      'Agar klakson terdengar lebih jelas',
    ],
    correctIndex: 2,
    category: QuestionCategory.etika,
    explanation:
        'Jarak aman memberi waktu dan ruang bagi pengemudi untuk berhenti atau '
        'menghindar ketika kendaraan di depan mengerem mendadak.',
  ),
  _SeedQuestion(
    text: 'Sikap yang benar jika perlu menerima telepon saat berkendara adalah...',
    options: <String>[
      'Mengendarai dengan satu tangan sambil menelepon',
      'Menelepon hanya saat jalanan sedang sepi',
      'Meminta penumpang membaca pesan',
      'Berhenti di tempat aman terlebih dahulu',
    ],
    correctIndex: 3,
    category: QuestionCategory.etika,
    explanation:
        'Menggunakan ponsel saat berkendara mengalihkan perhatian. Berhentilah '
        'di tempat aman jika perlu menerima panggilan.',
  ),
  _SeedQuestion(
    text:
        'Helm yang layak dipakai pengendara dan penumpang sepeda motor adalah '
        'helm yang...',
    options: <String>[
      'Berstandar SNI dan terpasang dengan benar',
      'Hanya dipakai pengendara, penumpang tidak wajib',
      'Cukup ringan walaupun tidak bertali',
      'Memiliki warna yang sama dengan motor',
    ],
    correctIndex: 0,
    category: QuestionCategory.etika,
    explanation:
        'Helm berstandar SNI yang dikenakan dengan benar melindungi kepala '
        'baik pengendara maupun penumpang.',
  ),
  _SeedQuestion(
    text: 'Pengemudi dan penumpang mobil wajib menggunakan... sebelum berkendara.',
    options: <String>[
      'Kacamata hitam',
      'Sabuk keselamatan',
      'Sarung tangan',
      'Jaket tebal',
    ],
    correctIndex: 1,
    category: QuestionCategory.etika,
    explanation:
        'Sabuk keselamatan menahan tubuh saat terjadi benturan dan menjadi '
        'kewajiban bagi pengemudi serta penumpang.',
  ),
  _SeedQuestion(
    text: 'Apa reaksi yang tepat ketika diklakson pengendara lain di jalan?',
    options: <String>[
      'Membalas klakson dengan lebih keras',
      'Mempercepat kendaraan secara mendadak',
      'Tetap tenang dan fokus pada kondisi jalan',
      'Mengerem mendadak untuk menegur pengendara',
    ],
    correctIndex: 2,
    category: QuestionCategory.etika,
    explanation:
        'Klakson bukan ajang balas dendam. Tetap tenang dan fokus agar '
        'keselamatan semua pengguna jalan terjaga.',
  ),
  _SeedQuestion(
    text: 'Lampu utama sepeda motor sebaiknya dinyalakan kapan?',
    options: <String>[
      'Setiap kali berkendara, siang maupun malam',
      'Hanya saat malam tiba',
      'Hanya saat hujan',
      'Hanya ketika ada petugas jalan raya',
    ],
    correctIndex: 0,
    category: QuestionCategory.etika,
    explanation:
        'Lampu utama membantu pengendara lain melihat keberadaan sepeda motor, '
        'termasuk pada siang hari.',
  ),
  _SeedQuestion(
    text: 'Menyalip kendaraan lain sebaiknya dilakukan dari sisi mana?',
    options: <String>[
      'Sisi kiri jika jalan ramai',
      'Sisi mana saja yang kosong',
      'Sisi kiri dengan klakson panjang',
      'Sisi kanan setelah memastikan aman',
    ],
    correctIndex: 3,
    category: QuestionCategory.etika,
    explanation:
        'Menyalip dilakukan dari sisi kanan dan hanya setelah memastikan ruang, '
        'pandangan, serta kondisi lalu lintas aman.',
  ),
  _SeedQuestion(
    text:
        'Jika mulai merasa mengantuk saat mengemudi, tindakan paling aman '
        'adalah...',
    options: <String>[
      'Menambah kecepatan agar cepat sampai',
      'Berhenti di tempat aman dan beristirahat',
      'Membuka jendela lalu terus mengemudi',
      'Menyalakan musik dengan volume tinggi',
    ],
    correctIndex: 1,
    category: QuestionCategory.etika,
    explanation:
        'Mengantuk sangat menurunkan konsentrasi. Beristirahat di tempat aman '
        'lebih penting daripada melanjutkan perjalanan.',
  ),
  _SeedQuestion(
    text: 'Sebelum berpindah lajur, pengemudi wajib...',
    options: <String>[
      'Menyalakan sein dan memeriksa spion',
      'Mengerem mendadak',
      'Membunyikan klakson berkali-kali',
      'Mempercepat kendaraan tanpa isyarat',
    ],
    correctIndex: 0,
    category: QuestionCategory.etika,
    explanation:
        'Isyarat sein dan pemeriksaan spion memastikan lajur tujuan aman '
        'serta memberi tahu pengguna jalan lain.',
  ),
  _SeedQuestion(
    text:
        'Mengendarai kendaraan di bahu jalan untuk menghindari kemacetan '
        'termasuk tindakan yang...',
    options: <String>[
      'Diperbolehkan jika jalan sepi',
      'Diperbolehkan untuk sepeda motor',
      'Tidak boleh karena dapat membahayakan',
      'Wajib dilakukan saat lampu merah',
    ],
    correctIndex: 2,
    category: QuestionCategory.etika,
    explanation:
        'Bahu jalan bukan lajur kendaraan. Memakainya dapat membahayakan '
        'pengguna jalan lain dan melanggar aturan lalu lintas.',
  ),
  _SeedQuestion(
    text:
        'Saat melintas di dekat sekolah yang banyak anak-anak, pengemudi '
        'sebaiknya...',
    options: <String>[
      'Membunyikan klakson terus-menerus',
      'Mengurangi kecepatan dan lebih waspada',
      'Mempertahankan kecepatan tinggi',
      'Menyalip kendaraan di depannya',
    ],
    correctIndex: 1,
    category: QuestionCategory.etika,
    explanation:
        'Anak-anak dapat bergerak tanpa terduga. Kurangi kecepatan dan siap '
        'berhenti untuk mengantisipasi.',
  ),
  _SeedQuestion(
    text: 'Saat hujan membuat jalan licin, tindakan yang tepat adalah...',
    options: <String>[
      'Mempercepat kendaraan agar tidak tergelincir',
      'Mematikan lampu utama',
      'Menyalip semua kendaraan di depan',
      'Mengurangi kecepatan dan menambah jarak aman',
    ],
    correctIndex: 3,
    category: QuestionCategory.etika,
    explanation:
        'Jalan licin memperpanjang jarak pengereman. Kurangi kecepatan, '
        'nyalakan lampu, dan perbesar jarak aman.',
  ),
  _SeedQuestion(
    text: 'Kebiasaan membuang sampah dari kendaraan sebaiknya...',
    options: <String>[
      'Dihindari dan sampah dibawa sampai tempat sampah',
      'Dilakukan hanya jika sampah kecil',
      'Dilakukan saat jalanan lengang',
      'Dilakukan asalkan tidak mengenai kendaraan lain',
    ],
    correctIndex: 0,
    category: QuestionCategory.etika,
    explanation:
        'Membuang sampah sembarangan mengotori jalan dan dapat membahayakan '
        'pengguna jalan lain. Bawalah sampah hingga menemukan tempat sampah.',
  ),
  _SeedQuestion(
    text:
        'Kendaraan pemadam kebakaran yang sedang bertugas dengan sirene dan '
        'lampu isyarat menyala harus...',
    options: <String>[
      'Diberikan hak utama oleh pengguna jalan lain',
      'Dibiarkan menunggu di belakang antrean',
      'Diikuti dari belakang dengan kecepatan tinggi',
      'Dihentikan karena mengganggu lalu lintas',
    ],
    correctIndex: 0,
    category: QuestionCategory.prioritas,
    explanation:
        'Sesuai UU LLAJ, pemadam kebakaran yang sedang bertugas termasuk '
        'kendaraan yang wajib diberi hak utama di jalan.',
  ),
  _SeedQuestion(
    text:
        'Ambulans yang sedang mengangkut orang sakit dan menyalakan sirene '
        'berhak mendapatkan...',
    options: <String>[
      'Jalur paling kiri saja',
      'Hak utama untuk melintas',
      'Pengawalan dari kendaraan pribadi',
      'Denda dari pengguna jalan lain',
    ],
    correctIndex: 1,
    category: QuestionCategory.prioritas,
    explanation:
        'Ambulans yang mengangkut orang sakit termasuk kendaraan prioritas '
        'yang harus diberi jalan oleh pengguna jalan lain.',
  ),
  _SeedQuestion(
    text:
        'Kendaraan yang digunakan untuk pertolongan kecelakaan mendapat '
        'prioritas karena...',
    options: <String>[
      'Memiliki suara klakson yang lebih nyaring',
      'Selalu dikemudikan petugas kepolisian',
      'Membawa korban yang membutuhkan pertolongan cepat',
      'Berukuran lebih besar daripada kendaraan biasa',
    ],
    correctIndex: 2,
    category: QuestionCategory.prioritas,
    explanation:
        'Kendaraan pertolongan kecelakaan perlu segera mencapai lokasi atau '
        'fasilitas kesehatan sehingga mendapat prioritas.',
  ),
  _SeedQuestion(
    text:
        'Kendaraan pimpinan lembaga negara yang sedang dalam perjalanan resmi '
        'dengan pengawalan termasuk kendaraan yang...',
    options: <String>[
      'Tidak boleh didahului siapa pun di semua jalan',
      'Boleh melanggar semua rambu lalu lintas',
      'Hanya berhak atas lajur paling kanan',
      'Mendapat hak utama sesuai ketentuan',
    ],
    correctIndex: 3,
    category: QuestionCategory.prioritas,
    explanation:
        'Kendaraan pimpinan lembaga negara dengan pengawalan resmi termasuk '
        'dalam kelompok yang mendapat hak utama menurut peraturan lalu lintas.',
  ),
  _SeedQuestion(
    text:
        'Pada persimpangan empat yang sama besar tanpa APILL dan tanpa rambu, '
        'pengemudi wajib memberi hak utama kepada kendaraan yang datang dari...',
    options: <String>[
      'Arah kanan',
      'Arah belakang',
      'Arah kiri',
      'Lajur paling cepat',
    ],
    correctIndex: 2,
    category: QuestionCategory.prioritas,
    explanation:
        'Pasal 113 ayat (1) UU LLAJ mengatur bahwa pada persimpangan bercabang '
        'empat atau lebih yang sama besar, kendaraan dari cabang kiri diberi '
        'hak utama.',
  ),
  _SeedQuestion(
    text:
        'Saat memasuki persimpangan berbentuk bundaran, pengemudi harus '
        'mendahulukan kendaraan yang datang dari arah...',
    options: <String>['Kiri', 'Kanan', 'Belakang', 'Depan yang berhenti'],
    correctIndex: 1,
    category: QuestionCategory.prioritas,
    explanation:
        'Pada persimpangan dengan alat pengendali berbentuk bundaran, pengemudi '
        'wajib memberi hak utama kepada kendaraan yang datang dari arah kanan.',
  ),
  _SeedQuestion(
    text:
        'Ketika pejalan kaki sedang menyeberang di zebra cross, pengemudi '
        'sebaiknya...',
    options: <String>[
      'Berhenti dan memberi kesempatan pejalan kaki',
      'Membunyikan klakson agar pejalan kaki bergegas',
      'Melaju pelan sambil menyalip pejalan kaki',
      'Berhenti hanya jika ada petugas',
    ],
    correctIndex: 0,
    category: QuestionCategory.prioritas,
    explanation:
        'Pejalan kaki di zebra cross harus didahulukan. Pengemudi wajib '
        'berhenti dan memberi kesempatan mereka menyeberang dengan aman.',
  ),
  _SeedQuestion(
    text:
        'Di perlintasan sebidang yang dilengkapi palang dan sirene kereta api, '
        'pengguna jalan wajib...',
    options: <String>[
      'Melintas cepat sebelum kereta datang',
      'Mendahulukan kereta api dan berhenti sebelum palang',
      'Memutar arah di atas rel',
      'Menunggu petugas membuka jalan',
    ],
    correctIndex: 1,
    category: QuestionCategory.prioritas,
    explanation:
        'Kereta api selalu mendapat prioritas di perlintasan sebidang. '
        'Pengguna jalan berhenti sebelum palang ketika sirene berbunyi.',
  ),
  _SeedQuestion(
    text:
        'Pada jalan sempit yang menanjak dan hanya cukup untuk satu kendaraan, '
        'kendaraan yang menurun sebaiknya...',
    options: <String>[
      'Tetap melaju karena sudah berada di jalan',
      'Membunyikan klakson lalu menyalip',
      'Memberi kesempatan kendaraan yang menanjak',
      'Berhenti di tengah tanjakan',
    ],
    correctIndex: 2,
    category: QuestionCategory.prioritas,
    explanation:
        'Kendaraan menurun lebih mudah mengatur posisi dan berhenti dengan '
        'aman, sehingga memberi kesempatan kepada kendaraan yang menanjak.',
  ),
  _SeedQuestion(
    text:
        'Kendaraan yang akan berbelok atau berbalik arah harus mendahulukan...',
    options: <String>[
      'Kendaraan yang berhenti di bahu jalan',
      'Kendaraan yang melaju lurus',
      'Kendaraan yang parkir di tepi jalan',
      'Pejalan kaki yang berada di trotoar',
    ],
    correctIndex: 1,
    category: QuestionCategory.prioritas,
    explanation:
        'Kendaraan yang berbelok atau berbalik arah memotong jalur kendaraan '
        'lurus, sehingga wajib memberi kesempatan lebih dahulu.',
  ),
  _SeedQuestion(
    text:
        'Kendaraan yang keluar dari pekarangan atau jalan kecil menuju jalan '
        'utama wajib...',
    options: <String>[
      'Mendahulukan kendaraan di jalan utama',
      'Langsung masuk tanpa memperhatikan arus',
      'Menyalakan lampu hazard sepanjang jalan',
      'Membunyikan klakson agar jalan utama berhenti',
    ],
    correctIndex: 0,
    category: QuestionCategory.prioritas,
    explanation:
        'Menurut Pasal 113 UU LLAJ, pengemudi yang datang dari pekarangan atau '
        'cabang jalan yang lebih kecil wajib memberi hak utama kepada kendaraan '
        'di jalan utama.',
  ),
  _SeedQuestion(
    text:
        'Pada persimpangan tiga yang tegak lurus tanpa semboyan lalu lintas, '
        'kendaraan dari jalan lurus berhak...',
    options: <String>[
      'Didahulukan dibanding kendaraan yang berbelok',
      'Selalu berhenti lebih dahulu',
      'Melaju paling cepat di persimpangan',
      'Memutar arah tanpa isyarat',
    ],
    correctIndex: 0,
    category: QuestionCategory.prioritas,
    explanation:
        'Pasal 113 ayat (1) huruf e UU LLAJ memberi hak utama kepada kendaraan '
        'yang datang dari cabang persimpangan yang lurus pada persimpangan tiga '
        'tegak lurus.',
  ),
];

List<Question> buildSeedQuestions({DateTime? now}) {
  final anchor = now ?? DateTime.now();
  final midnight = DateTime(anchor.year, anchor.month, anchor.day);

  // Urutan tanggal dibuat selang-seling kategori agar daftar awal bank soal
  // menampilkan campuran Rambu, Etika, dan Prioritas.
  final indexesByCategory = <QuestionCategory, List<int>>{
    for (final category in QuestionCategory.values) category: <int>[],
  };
  for (var index = 0; index < _seeds.length; index++) {
    indexesByCategory[_seeds[index].category]!.add(index);
  }
  final dateRank = <int, int>{};
  final maxCount = indexesByCategory.values
      .map((indexes) => indexes.length)
      .reduce((a, b) => a > b ? a : b);
  var rank = 0;
  for (var position = 0; position < maxCount; position++) {
    for (final category in QuestionCategory.values) {
      final indexes = indexesByCategory[category]!;
      if (position < indexes.length) {
        dateRank[indexes[position]] = rank++;
      }
    }
  }

  return List<Question>.generate(_seeds.length, (index) {
    final seed = _seeds[index];
    final createdAt = midnight.subtract(Duration(days: dateRank[index]! + 6));
    final updatedAt = createdAt.add(const Duration(days: 5));

    return Question(
      text: seed.text,
      options: List<String>.unmodifiable(seed.options),
      correctIndex: seed.correctIndex,
      category: seed.category,
      explanation: seed.explanation,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  });
}
