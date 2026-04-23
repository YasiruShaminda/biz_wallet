package com.example.chart_my_cash

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.apache.poi.ss.usermodel.CellType
import org.apache.poi.ss.usermodel.DateUtil
import org.apache.poi.ss.usermodel.WorkbookFactory
import java.io.FileInputStream
import java.io.File
import java.text.SimpleDateFormat
import java.util.Locale

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.chart_my_cash/xls_parser"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "parseXls") {
                val filePath = call.argument<String>("filePath")
                if (filePath != null) {
                    try {
                        val data = parseExcelFile(filePath)
                        result.success(data)
                    } catch (e: Exception) {
                        result.error("PARSE_ERROR", "Failed to parse Excel file: ${e.message}", null)
                    }
                } else {
                    result.error("INVALID_ARGUMENT", "File path is null", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun parseExcelFile(filePath: String): List<List<String>> {
        val file = File(filePath)
        val fis = FileInputStream(file)
        val workbook = WorkbookFactory.create(fis)
        val sheet = workbook.getSheetAt(0) // Assume first sheet
        val rowsData = mutableListOf<List<String>>()
        val dateFormatter = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US)

        for (row in sheet) {
            val cellsData = mutableListOf<String>()
            val lastCellNum = row.lastCellNum
            // Handle empty rows? Apache POI iterators sometimes skip them.
            // Using lastCellNum ensures we process up to the last column.
            
            for (cn in 0 until lastCellNum) {
                val cell = row.getCell(cn)
                val cellValue = if (cell == null) {
                    ""
                } else {
                    when (cell.cellType) {
                        CellType.STRING -> cell.stringCellValue
                        CellType.NUMERIC -> {
                            if (DateUtil.isCellDateFormatted(cell)) {
                                dateFormatter.format(cell.dateCellValue)
                            } else {
                                // Convert double to string, removing ".0" if integer-like?
                                val num = cell.numericCellValue
                                if (num % 1.0 == 0.0) {
                                    num.toInt().toString()
                                } else {
                                    num.toString()
                                }
                            }
                        }
                        CellType.BOOLEAN -> cell.booleanCellValue.toString()
                        CellType.FORMULA -> {
                            try {
                                cell.stringCellValue
                            } catch (e: Exception) {
                                try {
                                    cell.numericCellValue.toString()
                                } catch (e2: Exception) {
                                    cell.cellFormula
                                }
                            }
                        }
                        else -> ""
                    }
                }
                cellsData.add(cellValue)
            }
            rowsData.add(cellsData)
        }
        
        workbook.close()
        fis.close()
        return rowsData
    }
}
