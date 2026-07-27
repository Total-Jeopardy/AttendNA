import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:invigil_app/core/database/database_helper.dart';
import 'package:share_plus/share_plus.dart';

class ExportRepository {
  ExportRepository({required DatabaseHelper databaseHelper})
    : _databaseHelper = databaseHelper;

  final DatabaseHelper _databaseHelper;

  static String _slotLetter(String slot) => switch (slot) {
    'morning' => 'M',
    'afternoon' => 'A',
    'evening' => 'E',
    _ => slot,
  };

  static String _ddMmYyyy(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/'
      '${d.year}';

  static int _slotOrder(String slot) => switch (slot) {
    'morning' => 0,
    'afternoon' => 1,
    'evening' => 2,
    _ => 3,
  };

  Future<void> shareAttendanceSpreadsheet({
    required String examPeriodId,
    required String examPeriodName,
  }) async {
    final bytes = await buildAttendanceXlsx(
      examPeriodId: examPeriodId,
      examPeriodName: examPeriodName,
    );
    final safeName = examPeriodName.replaceAll(RegExp(r'[^\w\-]+'), '_');
    await Share.shareXFiles(
      [
        XFile.fromData(
          bytes,
          name: 'attendance_$safeName.xlsx',
          mimeType:
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        ),
      ],
      subject: 'Attendance — $examPeriodName',
    );
  }

  Future<Uint8List> buildAttendanceXlsx({
    required String examPeriodId,
    required String examPeriodName,
  }) async {
    final db = await _databaseHelper.database;

    final sessionRows = await db.rawQuery(
      '''
SELECT id, date, slot, venue_id, opened_at
FROM sessions
WHERE exam_period_id = ? AND saved_at IS NOT NULL
''',
      [examPeriodId],
    );

    sessionRows.sort((a, b) {
      final da = DateTime.parse(a['date']! as String);
      final dbDate = DateTime.parse(b['date']! as String);
      final c = da.compareTo(dbDate);
      if (c != 0) return c;
      final sa = a['slot']! as String;
      final sb = b['slot']! as String;
      final cs = _slotOrder(sa).compareTo(_slotOrder(sb));
      if (cs != 0) return cs;
      final va = a['venue_id']! as String;
      final vb = b['venue_id']! as String;
      final cv = va.compareTo(vb);
      if (cv != 0) return cv;
      final oa = a['opened_at']! as String;
      final ob = b['opened_at']! as String;
      return oa.compareTo(ob);
    });

    final sessionIds = sessionRows
        .map((r) => r['id']! as String)
        .toList(growable: false);

    final presentRows = await db.rawQuery(
      '''
SELECT ar.session_id AS session_id, ar.invigilator_id AS invigilator_id
FROM attendance_records AS ar
INNER JOIN sessions AS s ON ar.session_id = s.id
WHERE s.exam_period_id = ?
  AND ar.is_superseded = 0
  AND ar.status = 'present'
''',
      [examPeriodId],
    );

    final presentBySession = <String, Set<String>>{};
    for (final r in presentRows) {
      final sid = r['session_id']! as String;
      final iid = r['invigilator_id']! as String;
      presentBySession.putIfAbsent(sid, () => <String>{}).add(iid);
    }

    final invigilatorRows = await db.rawQuery(
      '''
SELECT id, full_name, designation_group
FROM invigilators
WHERE is_active = 1
  AND designation_group IN (
    'senior_member',
    'invigilation_assistant',
    'support_staff'
  )
ORDER BY
 CASE designation_group
    WHEN 'senior_member' THEN 0
    WHEN 'invigilation_assistant' THEN 1
    ELSE 2
  END,
  full_name COLLATE NOCASE
''',
    );

    final excel = Excel.createExcel();
    excel.delete('Sheet1');
    final sheet = excel['Attendance'];

    final headerStyle = CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#0F2744'),
      fontColorHex: ExcelColor.white,
      bold: true,
    );

    final sectionStyle = CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#E8EEF4'),
      bold: true,
    );

    const nameCol = 0;
    final totalCol = 1 + sessionIds.length;
    const titleRow = 0;
    const slotRow = 1;
    var bodyRow = 2;

    void setCell(int col, int row, String text, {CellStyle? style}) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
      );
      cell.value = TextCellValue(text);
      if (style != null) {
        cell.cellStyle = style;
      }
    }

    setCell(nameCol, titleRow, 'Invigilator', style: headerStyle);
    setCell(nameCol, slotRow, '', style: headerStyle);
    setCell(totalCol, titleRow, 'Total', style: headerStyle);
    setCell(totalCol, slotRow, '', style: headerStyle);

    for (var i = 0; i < sessionIds.length; i++) {
      final sr = sessionRows[i];
      final date = DateTime.parse(sr['date']! as String);
      final slot = sr['slot']! as String;
      final col = i + 1;
      setCell(col, titleRow, _ddMmYyyy(date), style: headerStyle);
      setCell(col, slotRow, _slotLetter(slot), style: headerStyle);
    }

    String sectionTitle(String g) => switch (g) {
      'senior_member' => 'Senior members',
      'invigilation_assistant' => 'Invigilation assistants',
      'support_staff' => 'Support staff',
      _ => g,
    };

    String? currentGroup;
    for (final ir in invigilatorRows) {
      final group = ir['designation_group']! as String;
      if (currentGroup != group) {
        currentGroup = group;
        setCell(nameCol, bodyRow, sectionTitle(group), style: sectionStyle);
        for (var c = 1; c <= totalCol; c++) {
          sheet
              .cell(
                CellIndex.indexByColumnRow(columnIndex: c, rowIndex: bodyRow),
              )
              .cellStyle = sectionStyle;
        }
        bodyRow++;
      }

      final invId = ir['id']! as String;
      final name = ir['full_name']! as String;
      setCell(nameCol, bodyRow, name);

      var rowTotal = 0;
      for (var i = 0; i < sessionIds.length; i++) {
        final sid = sessionIds[i];
        final has = presentBySession[sid]?.contains(invId) ?? false;
        if (has) {
          setCell(i + 1, bodyRow, '1');
          rowTotal++;
        }
      }
      setCell(totalCol, bodyRow, '$rowTotal');
      bodyRow++;
    }

    final encoded = excel.encode();
    if (encoded == null) {
      throw StateError('Excel encode failed');
    }
    return Uint8List.fromList(encoded);
  }
}
