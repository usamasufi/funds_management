import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:funds_management/models/transcation_model.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class HistoryViewModel extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();
  String _searchQuery = '';
  DateTimeRange? _dateRange;
  String? _selectedType; // 'donation' or 'expense'
  String? _selectedCategory;
  String? _expandedId;
  final Set<String> _selectedIds = {};

  String get searchQuery => _searchQuery;
  DateTimeRange? get dateRange => _dateRange;
  String? get selectedType => _selectedType;
  String? get selectedCategory => _selectedCategory;
  String? get expandedId => _expandedId;
  bool get isSelectionMode => _selectedIds.isNotEmpty;
  int get selectedCount => _selectedIds.length;
  Set<String> get selectedIds => _selectedIds;

  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      notifyListeners();
    }
  }

  void setDateRange(DateTimeRange? range) {
    if (_dateRange != range) {
      _dateRange = range;
      notifyListeners();
    }
  }

  void setSelectedType(String? type) {
    if (_selectedType != type) {
      _selectedType = type;
      _selectedCategory = null; // Important: Clear category when type changes
      notifyListeners();
    }
  }

  void setSelectedCategory(String? category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      notifyListeners();
    }
  }

  void setExpandedId(String? id) {
    if (_expandedId != id) {
      _expandedId = id;
      notifyListeners();
    }
  }

  void clearFilters() {
    _searchQuery = '';
    searchController.clear();
    _dateRange = null;
    _selectedType = null;
    _selectedCategory = null;
    _expandedId = null;
    notifyListeners();
  }

  bool isSelected(String id) => _selectedIds.contains(id);

  void enterSelectionMode([String? id]) {
    if (id != null) {
      _selectedIds.add(id);
    }
    if (_selectedIds.isNotEmpty) {
      notifyListeners();
    }
  }

  void exitSelectionMode() {
    if (_selectedIds.isNotEmpty) {
      _selectedIds.clear();
      notifyListeners();
    }
  }

  void toggleSelection(String id) {
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
    } else {
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  void selectAll(List<String> ids) {
    if (ids.isEmpty) return;
    _selectedIds.addAll(ids);
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<TransactionModel> getFilteredTransactions(
    List<TransactionModel> allTransactions,
  ) {
    return allTransactions.where((t) {
      // Date Range Filter
      if (_dateRange != null) {
        final dateObj = DateTime(t.date.year, t.date.month, t.date.day);
        final startObj = DateTime(
          _dateRange!.start.year,
          _dateRange!.start.month,
          _dateRange!.start.day,
        );
        final endObj = DateTime(
          _dateRange!.end.year,
          _dateRange!.end.month,
          _dateRange!.end.day,
        );

        // Date must be >= start and <= end
        if (dateObj.isBefore(startObj) || dateObj.isAfter(endObj)) {
          return false;
        }
      }

      // Type Filter
      if (_selectedType != null && t.type != _selectedType) {
        return false;
      }

      // Category Filter
      if (_selectedCategory != null && t.category != _selectedCategory) {
        return false;
      }

      // Search Filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final nameMatches = (t.name?.toLowerCase() ?? '').contains(query);
        final paidToMatches = (t.paidTo?.toLowerCase() ?? '').contains(query);
        final categoryMatches = t.category.toLowerCase().contains(query);
        final methodMatches = t.method.toLowerCase().contains(query);
        if (!nameMatches &&
            !paidToMatches &&
            !categoryMatches &&
            !methodMatches) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  Future<String?> exportToCSV(List<TransactionModel> transactions) async {
    try {
      final StringBuffer sb = StringBuffer();
      // CSV Header
      sb.writeln('DATE,TYPE,AMOUNT (PKR),CATEGORY,METHOD,DONOR/NOTES,PAID TO');

      double totalCredit = 0;
      double totalDebt = 0;

      for (final t in transactions) {
        final date = DateFormat('yyyy-MM-dd HH:mm').format(t.date);
        // Sanitize strings: remove newlines and commas
        String sanitize(String? s) {
          if (s == null) return '';
          return s
              .replaceAll('\n', ' - ')
              .replaceAll('\r', ' - ')
              .replaceAll(',', ';');
        }

        final name = sanitize(t.name);
        final paidTo = sanitize(t.paidTo);
        final category = sanitize(t.category);

        sb.writeln(
          '$date,${t.type},${t.amount},$category,${t.method},$name,$paidTo',
        );

        if (t.type == 'donation') {
          totalCredit += t.amount;
        } else {
          totalDebt += t.amount;
        }
      }

      // Add Summary Rows
      sb.writeln('');
      sb.writeln(',,,SUMMARY');
      sb.writeln(',,,Total Credit (Donations),PKR $totalCredit');
      sb.writeln(',,,Total Debt (Expenses),PKR $totalDebt');
      sb.writeln(',,,Net Balance,PKR ${totalCredit - totalDebt}');

      Directory? directory;
      // ... rest of the code remains same
      if (Platform.isAndroid) {
        // Target public Download folder on Android
        final downloadDir = Directory('/storage/emulated/0/Download');
        if (await downloadDir.exists()) {
          directory = downloadDir;
        } else {
          directory = await getExternalStorageDirectory();
        }
      } else if (Platform.isWindows) {
        directory = await getDownloadsDirectory();
      }

      directory ??= await getApplicationDocumentsDirectory();

      final fileName =
          'masjid_funds_backup_${DateTime.now().millisecondsSinceEpoch}.csv';
      final path = p.join(directory.path, fileName);
      final file = File(path);
      await file.writeAsString(sb.toString());
      return path;
    } catch (e) {
      return null;
    }
  }
}
