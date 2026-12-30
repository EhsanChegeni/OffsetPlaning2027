using System.Globalization;
using System.IO.Compression;
using System.Text;

namespace OffsetPlaning.Services.Export
{
    public sealed class ExcelColumn<T>
    {
        public string Header { get; init; } = string.Empty;
        public Func<T, object?> Value { get; init; } = _ => null;
        public double Width { get; init; } = 18;

        public static ExcelColumn<T> Text(string header, Func<T, object?> value, double width = 18) =>
            new() { Header = header, Value = value, Width = width };

        public static ExcelColumn<T> Number(string header, Func<T, object?> value, double width = 14) =>
            new() { Header = header, Value = value, Width = width };
    }

    /// <summary>
    /// تولیدکنندهٔ مشترک خروجی اکسل (XLSX). در هر صفحه یا Handler می‌توان با تعریف ستون‌ها از آن استفاده کرد:
    /// ExcelExporter.Create(rows, new[] { ExcelColumn&lt;T&gt;.Text("عنوان", x => x.Field) }, "نام شیت")
    /// </summary>
    public static class ExcelExporter
    {
        public const string ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
        private const string XmlHeader = "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>";

        public static byte[] Create<T>(IEnumerable<T> rows, IReadOnlyList<ExcelColumn<T>> columns, string sheetName = "Sheet1")
        {
            if (columns == null || columns.Count == 0)
                throw new ArgumentException("حداقل یک ستون برای خروجی اکسل لازم است.", nameof(columns));

            var rowList = rows as IReadOnlyList<T> ?? rows.ToList();
            if (string.IsNullOrWhiteSpace(sheetName))
                sheetName = "Sheet1";
            if (sheetName.Length > 31)
                sheetName = sheetName[..31];

            using var stream = new MemoryStream();
            using (var zip = new ZipArchive(stream, ZipArchiveMode.Create, leaveOpen: true))
            {
                WriteEntry(zip, "[Content_Types].xml", BuildContentTypes());
                WriteEntry(zip, "_rels/.rels", BuildRootRelationships());
                WriteEntry(zip, "xl/workbook.xml", BuildWorkbook(sheetName));
                WriteEntry(zip, "xl/_rels/workbook.xml.rels", BuildWorkbookRelationships());
                WriteEntry(zip, "xl/styles.xml", BuildStyles());
                WriteEntry(zip, "xl/worksheets/sheet1.xml", BuildSheet(rowList, columns));
            }
            return stream.ToArray();
        }

        private static void WriteEntry(ZipArchive zip, string path, string content)
        {
            var entry = zip.CreateEntry(path, CompressionLevel.Optimal);
            using var entryStream = entry.Open();
            using var writer = new StreamWriter(entryStream, new UTF8Encoding(encoderShouldEmitUTF8Identifier: false));
            writer.Write(content);
        }

        private static string BuildContentTypes() =>
            XmlHeader +
            "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">" +
            "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>" +
            "<Default Extension=\"xml\" ContentType=\"application/xml\"/>" +
            "<Override PartName=\"/xl/workbook.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\"/>" +
            "<Override PartName=\"/xl/worksheets/sheet1.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/>" +
            "<Override PartName=\"/xl/styles.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml\"/>" +
            "</Types>";

        private static string BuildRootRelationships() =>
            XmlHeader +
            "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">" +
            "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" Target=\"xl/workbook.xml\"/>" +
            "</Relationships>";

        private static string BuildWorkbook(string sheetName) =>
            XmlHeader +
            "<workbook xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\" " +
            "xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\">" +
            "<sheets><sheet name=\"" + Escape(sheetName) + "\" sheetId=\"1\" r:id=\"rId1\"/></sheets>" +
            "</workbook>";

        private static string BuildWorkbookRelationships() =>
            XmlHeader +
            "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">" +
            "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet1.xml\"/>" +
            "<Relationship Id=\"rId2\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles\" Target=\"styles.xml\"/>" +
            "</Relationships>";

        private static string BuildStyles() =>
            XmlHeader +
            "<styleSheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\">" +
            "<fonts count=\"2\">" +
            "<font><sz val=\"11\"/><name val=\"Calibri\"/></font>" +
            "<font><b/><sz val=\"11\"/><color rgb=\"FFFFFFFF\"/><name val=\"Calibri\"/></font>" +
            "</fonts>" +
            "<fills count=\"3\">" +
            "<fill><patternFill patternType=\"none\"/></fill>" +
            "<fill><patternFill patternType=\"gray125\"/></fill>" +
            "<fill><patternFill patternType=\"solid\"><fgColor rgb=\"FF1F4E78\"/><bgColor indexed=\"64\"/></patternFill></fill>" +
            "</fills>" +
            "<borders count=\"1\"><border><left/><right/><top/><bottom/><diagonal/></border></borders>" +
            "<cellStyleXfs count=\"1\"><xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\"/></cellStyleXfs>" +
            "<cellXfs count=\"2\">" +
            "<xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\" xfId=\"0\" applyAlignment=\"1\">" +
            "<alignment horizontal=\"right\" vertical=\"center\" readingOrder=\"2\"/></xf>" +
            "<xf numFmtId=\"0\" fontId=\"1\" fillId=\"2\" borderId=\"0\" xfId=\"0\" applyFont=\"1\" applyFill=\"1\" applyAlignment=\"1\">" +
            "<alignment horizontal=\"center\" vertical=\"center\" wrapText=\"1\" readingOrder=\"2\"/></xf>" +
            "</cellXfs>" +
            "<cellStyles count=\"1\"><cellStyle name=\"Normal\" xfId=\"0\" builtinId=\"0\"/></cellStyles>" +
            "</styleSheet>";

        private static string BuildSheet<T>(IReadOnlyList<T> rows, IReadOnlyList<ExcelColumn<T>> columns)
        {
            var sb = new StringBuilder();
            sb.Append(XmlHeader);
            sb.Append("<worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\">");
            sb.Append("<sheetViews><sheetView rightToLeft=\"1\" workbookViewId=\"0\">");
            sb.Append("<pane ySplit=\"1\" topLeftCell=\"A2\" activePane=\"bottomLeft\" state=\"frozen\"/>");
            sb.Append("</sheetView></sheetViews>");
            sb.Append("<sheetFormatPr defaultRowHeight=\"18\"/>");
            sb.Append("<cols>");
            for (var i = 0; i < columns.Count; i++)
            {
                var width = columns[i].Width > 0 ? columns[i].Width : 18;
                sb.Append("<col min=\"").Append(i + 1).Append("\" max=\"").Append(i + 1)
                  .Append("\" width=\"").Append(width.ToString(CultureInfo.InvariantCulture))
                  .Append("\" customWidth=\"1\"/>");
            }
            sb.Append("</cols><sheetData>");

            sb.Append("<row r=\"1\" ht=\"26\" customHeight=\"1\">");
            for (var i = 0; i < columns.Count; i++)
            {
                sb.Append("<c r=\"").Append(CellReference(i, 1)).Append("\" t=\"inlineStr\" s=\"1\"><is><t>")
                  .Append(Escape(columns[i].Header)).Append("</t></is></c>");
            }
            sb.Append("</row>");

            for (var r = 0; r < rows.Count; r++)
            {
                var rowNumber = r + 2;
                sb.Append("<row r=\"").Append(rowNumber).Append("\">");
                for (var i = 0; i < columns.Count; i++)
                {
                    var value = columns[i].Value(rows[r]);
                    if (value == null) continue;
                    var cellRef = CellReference(i, rowNumber);
                    if (TryGetNumber(value, out var number))
                    {
                        sb.Append("<c r=\"").Append(cellRef).Append("\"><v>").Append(number).Append("</v></c>");
                    }
                    else
                    {
                        var text = value is bool b
                            ? (b ? "بله" : "خیر")
                            : value is DateTime dt
                                ? dt.ToString("yyyy/MM/dd", CultureInfo.InvariantCulture)
                                : Convert.ToString(value, CultureInfo.InvariantCulture) ?? string.Empty;
                        text = SanitizeXmlText(text);
                        sb.Append("<c r=\"").Append(cellRef).Append("\" t=\"inlineStr\"><is><t xml:space=\"preserve\">")
                          .Append(Escape(text)).Append("</t></is></c>");
                    }
                }
                sb.Append("</row>");
            }

            sb.Append("</sheetData>");
            sb.Append("<autoFilter ref=\"A1:").Append(CellReference(columns.Count - 1, rows.Count + 1)).Append("\"/>");
            sb.Append("</worksheet>");
            return sb.ToString();
        }

        private static bool TryGetNumber(object value, out string text)
        {
            switch (value)
            {
                case byte b: text = b.ToString(CultureInfo.InvariantCulture); return true;
                case short s: text = s.ToString(CultureInfo.InvariantCulture); return true;
                case int i: text = i.ToString(CultureInfo.InvariantCulture); return true;
                case long l: text = l.ToString(CultureInfo.InvariantCulture); return true;
                case decimal d: text = d.ToString(CultureInfo.InvariantCulture); return true;
                case float f when !float.IsNaN(f) && !float.IsInfinity(f):
                    text = f.ToString(CultureInfo.InvariantCulture); return true;
                case double db when !double.IsNaN(db) && !double.IsInfinity(db):
                    text = db.ToString(CultureInfo.InvariantCulture); return true;
                default:
                    text = string.Empty;
                    return false;
            }
        }

        private static string CellReference(int columnIndex, int rowNumber) =>
            GetColumnName(columnIndex) + rowNumber.ToString(CultureInfo.InvariantCulture);

        private static string GetColumnName(int index)
        {
            var name = string.Empty;
            index++;
            while (index > 0)
            {
                var mod = (index - 1) % 26;
                name = (char)('A' + mod) + name;
                index = (index - mod - 1) / 26;
            }
            return name;
        }

        private static string SanitizeXmlText(string value)
        {
            var sb = new StringBuilder(value.Length);
            foreach (var ch in value)
            {
                if (ch == '\t' || ch == '\n' || ch == '\r' || ch >= 0x20)
                    sb.Append(ch);
            }
            return sb.ToString();
        }

        private static string Escape(string? value) =>
            (value ?? string.Empty)
                .Replace("&", "&amp;", StringComparison.Ordinal)
                .Replace("<", "&lt;", StringComparison.Ordinal)
                .Replace(">", "&gt;", StringComparison.Ordinal)
                .Replace("\"", "&quot;", StringComparison.Ordinal)
                .Replace("'", "&apos;", StringComparison.Ordinal);
    }
}
