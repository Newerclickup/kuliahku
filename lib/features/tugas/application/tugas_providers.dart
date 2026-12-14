import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/database/app_database.dart';
import 'package:kuliahku/core/database/database_provider.dart';
import 'package:kuliahku/features/tugas/data/tugas_repository.dart';

enum FilterStatusTugas { semua, belumSelesai, selesai }

final tugasRepositoryProvider = Provider<TugasRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TugasRepository(db);
});

final allTugasStreamProvider = StreamProvider<List<TugasWithMatkul>>((ref) {
  return ref.watch(tugasRepositoryProvider).watchAllTugas();
});

final allMatkulForTugasProvider = StreamProvider<List<MatkulData>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllMatkul();
});

class FilterStatusTugasNotifier extends Notifier<FilterStatusTugas> {
  @override
  FilterStatusTugas build() => FilterStatusTugas.belumSelesai;

  void setStatus(FilterStatusTugas value) => state = value;
}

final filterStatusTugasProvider =
    NotifierProvider<FilterStatusTugasNotifier, FilterStatusTugas>(
  FilterStatusTugasNotifier.new,
);

class SearchTugasQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

final searchTugasQueryProvider =
    NotifierProvider<SearchTugasQueryNotifier, String>(
  SearchTugasQueryNotifier.new,
);

class FilterMatkulTugasNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void setMatkul(int? value) => state = value;
}

final filterMatkulTugasProvider =
    NotifierProvider<FilterMatkulTugasNotifier, int?>(
  FilterMatkulTugasNotifier.new,
);

class FilterPrioritasTugasNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void setPrioritas(int? value) => state = value;
}

final filterPrioritasTugasProvider =
    NotifierProvider<FilterPrioritasTugasNotifier, int?>(
  FilterPrioritasTugasNotifier.new,
);

final filteredTugasProvider = Provider<AsyncValue<List<TugasWithMatkul>>>((ref) {
  final tugasAsync = ref.watch(allTugasStreamProvider);
  final status = ref.watch(filterStatusTugasProvider);
  final query = ref.watch(searchTugasQueryProvider).trim().toLowerCase();
  final matkulId = ref.watch(filterMatkulTugasProvider);
  final prioritas = ref.watch(filterPrioritasTugasProvider);

  return tugasAsync.whenData((items) {
    final filtered = items.where((item) {
      if (status == FilterStatusTugas.belumSelesai && item.tugas.selesai) {
        return false;
      }
      if (status == FilterStatusTugas.selesai && !item.tugas.selesai) {
        return false;
      }
      if (query.isNotEmpty &&
          !item.tugas.judul.toLowerCase().contains(query)) {
        return false;
      }
      if (matkulId != null && item.tugas.matkulId != matkulId) {
        return false;
      }
      if (prioritas != null && item.tugas.prioritas != prioritas) {
        return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (!a.tugas.selesai && !b.tugas.selesai) {
        return a.tugas.deadline.compareTo(b.tugas.deadline);
      } else if (a.tugas.selesai && b.tugas.selesai) {
        return b.tugas.deadline.compareTo(a.tugas.deadline);
      }
      return a.tugas.selesai ? 1 : -1;
    });

    return filtered;
  });
});