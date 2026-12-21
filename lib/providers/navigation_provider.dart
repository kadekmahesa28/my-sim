import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Indeks tab aktif pada navigasi utama aplikasi.
class NavigationProvider extends ChangeNotifier {
  static const int homeTab = 0;
  static const int questionBankTab = 1;
  static const int practiceTab = 2;
  static const int historyTab = 3;
  static const int settingsTab = 4;

  int _index = homeTab;

  int get index => _index;

  void select(int index) {
    if (_index == index) return;
    _index = index;
    notifyListeners();
  }
}

extension NavigationContext on BuildContext {
  /// Pindah tab bila layar berada di dalam shell navigasi. Aman dipanggil
  /// dari layar yang diuji atau ditampilkan di luar shell.
  void selectNavigationTab(int index) {
    try {
      read<NavigationProvider>().select(index);
    } on ProviderNotFoundException {
      // Tidak ada shell navigasi pada pohon widget ini.
    }
  }
}
