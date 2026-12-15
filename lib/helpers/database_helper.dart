import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('lapor_bencana.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // CATATAN SKRIPSI: Versi dinaikkan ke 2 karena ada perubahan struktur tabel besar-besaran
    return await openDatabase(
      path, 
      version: 2, 
      onCreate: _createDB,
      onUpgrade: _onUpgrade
    );
  }

  // MEMBUAT TABEL SUPER LENGKAP (Strategi 2)
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE laporans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_pelapor TEXT,
        nomor_telepon TEXT,
        jenis_bencana TEXT,
        tanggal_kirim TEXT,
        jam_kirim TEXT,
        lokasi TEXT,
        provinsi TEXT,
        kabupaten TEXT,
        kecamatan TEXT,
        gps_koordinat TEXT,
        korban_meninggal INTEGER DEFAULT 0,
        korban_luka_berat INTEGER DEFAULT 0,
        korban_luka_ringan INTEGER DEFAULT 0,
        rusak_berat_rumah INTEGER DEFAULT 0,
        rusak_sedang_rumah INTEGER DEFAULT 0,
        rusak_ringan_rumah INTEGER DEFAULT 0,
        rusak_rumah_ibadah INTEGER DEFAULT 0,
        rusak_sekolah INTEGER DEFAULT 0,
        rusak_faskes INTEGER DEFAULT 0,
        rusak_infrastruktur INTEGER DEFAULT 0,
        foto TEXT,
        is_synced INTEGER DEFAULT 0 
      )
    ''');
  }

  // Fungsi mengantisipasi kalau aplikasi di-update oleh user
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS laporans');
      await _createDB(db, newVersion);
    }
  }

  // FUNGSI 1: Memasukkan Laporan Baru (Create)
  Future<int> insertLaporan(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('laporans', row);
  }

  // FUNGSI 2: Mengambil Laporan Terakhir untuk Ditampilkan di Halaman Status (Read)
  Future<Map<String, dynamic>?> getLaporanTerakhir() async {
    final db = await instance.database;
    final maps = await db.query(
      'laporans',
      orderBy: 'id DESC',
      limit: 1,
    );
    if (maps.isNotEmpty) return maps.first;
    return null;
  }

  // FUNGSI 3: Mengambil semua laporan yang BELUM sinkron (is_synced = 0)
  Future<List<Map<String, dynamic>>> getLaporanBelumSync() async {
    final db = await instance.database;
    return await db.query(
      'laporans',
      where: 'is_synced = ?',
      whereArgs: [0],
    );
  }

  // FUNGSI 4: Menandai laporan sudah sukses sinkron (Mengubah is_synced menjadi 1)
  Future<int> updateStatusSync(int id) async {
    final db = await instance.database;
    return await db.update(
      'laporans',
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // FUNGSI 5: Menghapus Semua Data (Reset)
  Future<int> clearDatabase() async {
    final db = await instance.database;
    return await db.delete('laporans');
  }
}