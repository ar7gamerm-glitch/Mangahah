import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class MangaEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceId => text()();
  TextColumn get url => text()();
  TextColumn get title => text()();
  TextColumn get coverUrl => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get genres => text().withDefault(const Constant(''))();
  TextColumn get type => text().withDefault(const Constant('manga'))();
  TextColumn get language => text().withDefault(const Constant('ar'))();
  TextColumn get status => text().withDefault(const Constant('unknown'))();
  RealColumn get sourceRating => real().nullable()();
  RealColumn get userRating => real().nullable()();
  BoolColumn get inLibrary => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {sourceId, url},
      ];
}

class ChapterEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get mangaId =>
      integer().references(MangaEntries, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get url => text()();
  RealColumn get chapterNumber => real().withDefault(const Constant(0))();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  IntColumn get lastPage => integer().withDefault(const Constant(0))();
}

class ReadingHistoryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get mangaId =>
      integer().references(MangaEntries, #id, onDelete: KeyAction.cascade)();
  IntColumn get chapterId => integer().nullable()();
  TextColumn get chapterTitle => text().withDefault(const Constant(''))();
  IntColumn get pageIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get readAt => dateTime().withDefault(currentDateAndTime)();
}

class SourceTemplates extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get baseUrl => text()();
  TextColumn get language => text().withDefault(const Constant('ar'))();
  TextColumn get configJson => text()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  MangaEntries,
  ChapterEntries,
  ReadingHistoryEntries,
  SourceTemplates,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'mangahah.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

