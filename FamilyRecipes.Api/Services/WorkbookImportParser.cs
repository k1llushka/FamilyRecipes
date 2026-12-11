using System.Globalization;
using System.IO.Compression;
using System.Text.RegularExpressions;
using System.Xml.Linq;

namespace FamilyRecipes.Api.Services;

public sealed record WorkbookScheduleRow(int SourceRow,string SourceColumn,DateOnly? PlannedDate,string MealTypeKey,string RawText,string? DishName,string? PreparationNote,string CategoryKey);
public sealed record WorkbookCompositionRow(int SourceRow,string Name,string Composition,string? PreparationTime,decimal? Calories=null,decimal? Protein=null,decimal? Fat=null,decimal? Carbs=null);
public sealed record WorkbookShoppingRow(int SourceRow,string? Category,string ProductName,string? RawQuantity,decimal? Quantity,string? Unit,decimal? UnitPrice,string? Formula,decimal? CalculatedLineTotal);
public sealed record WorkbookWeeklyRow(int SourceRow,int WeekNumber,string WeekLabel,string ProductName,string QuantityText,string? Purpose);
public sealed record WorkbookDishReference(string Name,string CategoryKey);
public sealed record WorkbookRecipeInfo(string Name,string CategoryName,decimal TotalMassGrams,decimal? Calories,decimal? Protein,decimal? Fat,decimal? Carbs);
public sealed record WorkbookRecipeIngredient(string DishName,string IngredientName,decimal Quantity4Portions,string Unit);
public sealed record ParsedWorkbook(IReadOnlyList<WorkbookScheduleRow> Schedule,IReadOnlyList<WorkbookCompositionRow> Compositions,IReadOnlyList<WorkbookShoppingRow> Shopping,IReadOnlyList<WorkbookWeeklyRow> Weekly,decimal? MonthlyTotal,string? MonthlyTotalFormula,IReadOnlyList<WorkbookDishReference> Dishes,IReadOnlyList<WorkbookRecipeInfo> Recipes,IReadOnlyList<WorkbookRecipeIngredient> RecipeIngredients);

/// <summary>Read-only parser for the established Family Recipes workbook layout. It never executes Excel formulas.</summary>
public sealed class WorkbookImportParser
{
    private const string MainNs="http://schemas.openxmlformats.org/spreadsheetml/2006/main";
    private const string OfficeRelNs="http://schemas.openxmlformats.org/officeDocument/2006/relationships";
    private const string PackageRelNs="http://schemas.openxmlformats.org/package/2006/relationships";
    private static readonly XNamespace S=MainNs;

    public ParsedWorkbook Parse(Stream stream)
    {
        using var archive=new ZipArchive(stream,ZipArchiveMode.Read,leaveOpen:true);
        if(archive.Entries.Count>500||archive.Entries.Sum(x=>x.Length)>100_000_000)
            throw new InvalidDataException("Workbook archive exceeds the supported expanded size.");
        var workbook=ReadXml(archive,"xl/workbook.xml");
        var rels=ReadXml(archive,"xl/_rels/workbook.xml.rels");
        var relationshipMap=rels.Root?.Elements(XNamespace.Get(PackageRelNs)+"Relationship")
            .ToDictionary(x=>(string)x.Attribute("Id")!,x=>(string)x.Attribute("Target")!,StringComparer.Ordinal)
            ??new Dictionary<string,string>(StringComparer.Ordinal);
        var shared=ReadSharedStrings(archive);
        var sheets=new Dictionary<string,Dictionary<(int Row,int Col),Cell>>(StringComparer.OrdinalIgnoreCase);
        foreach(var sheet in workbook.Root?.Element(S+"sheets")?.Elements(S+"sheet")??[])
        {
            var title=((string?)sheet.Attribute("name")??"").Trim();
            var relId=(string?)sheet.Attribute(XNamespace.Get(OfficeRelNs)+"id");
            if(string.IsNullOrWhiteSpace(title)||relId is null||!relationshipMap.TryGetValue(relId,out var target))continue;
            var normalized=ResolveSheetPath(target);
            var doc=ReadXml(archive,normalized);
            sheets[title]=ReadCells(doc,shared);
        }

        var sheetList=sheets.Values.ToList();
        Dictionary<(int Row,int Col),Cell> FindSheet(int index,params string[] keywords)
        {
            foreach(var kv in sheets)
            {
                if(keywords.Any(kw=>kv.Key.Contains(kw,StringComparison.OrdinalIgnoreCase)))
                    return kv.Value;
            }
            if(sheetList.Count>index)return sheetList[index];
            if(sheetList.Count>0)return sheetList[0];
            throw new InvalidDataException("Workbook contains no worksheets.");
        }

        Dictionary<(int Row,int Col),Cell>? FindSheetByKeyword(params string[] keywords)
        {
            foreach(var kv in sheets)
            {
                if(keywords.Any(kw=>kv.Key.Contains(kw,StringComparison.OrdinalIgnoreCase)))
                    return kv.Value;
            }
            return null;
        }

        var month=FindSheet(0,"месяц","на месяц","меню");
        var salads=FindSheet(1,"салат");
        var monthlyShopping=FindSheet(2,"покуп","список покупок","список");
        var weeklyShopping=FindSheet(3,"недел","спсиок по неделям","недели");

        var recipesSheet = FindSheetByKeyword("рецептур", "кбжу");
        var ingredientsSheet = FindSheetByKeyword("состав рецептур");

        var schedule=new List<WorkbookScheduleRow>();
        var dishes=new Dictionary<string,WorkbookDishReference>(StringComparer.OrdinalIgnoreCase);
        foreach(var rowNo in Rows(month).Where(x=>x>=2))
        {
            var date=ParseDate(Get(month,rowNo,1));
            foreach(var (column,meal,category) in new[]{(3,"Breakfast","Breakfasts"),(4,"Lunch","Soups"),(5,"Dinner","CombinedDinners"),(6,"Salads","Salads")})
            {
                var raw=Text(Get(month,rowNo,column));
                if(string.IsNullOrWhiteSpace(raw))continue;
                var isSkip=raw.Equals("пропуск",StringComparison.OrdinalIgnoreCase);
                var name=isSkip?null:DishName(raw);
                var note=name is null?null:raw.Length>name.Length?raw[name.Length..].Trim():null;
                if(!string.IsNullOrWhiteSpace(name))dishes[$"{category}|{name}"]=new WorkbookDishReference(name,category);
                schedule.Add(new WorkbookScheduleRow(rowNo,ColumnName(column),date,meal,raw,name,note,category));
            }
        }

        var recipes = new List<WorkbookRecipeInfo>();
        if (recipesSheet is not null)
        {
            foreach (var rowNo in Rows(recipesSheet).Where(x => x >= 2))
            {
                var name = Text(Get(recipesSheet, rowNo, 1));
                if (string.IsNullOrWhiteSpace(name)) continue;
                var cat = Text(Get(recipesSheet, rowNo, 2));
                var totalMass = Decimal(Get(recipesSheet, rowNo, 4)) ?? 1000m;
                var cal = ParseDecimalVal(Get(recipesSheet, rowNo, 13));
                var p = ParseDecimalVal(Get(recipesSheet, rowNo, 14));
                var f = ParseDecimalVal(Get(recipesSheet, rowNo, 15));
                var c = ParseDecimalVal(Get(recipesSheet, rowNo, 16));
                recipes.Add(new WorkbookRecipeInfo(name, cat, totalMass, cal, p, f, c));
                var categoryKey = MapCategoryKey(cat);
                dishes[$"{categoryKey}|{name}"] = new WorkbookDishReference(name, categoryKey);
            }
        }

        var recipeIngredients = new List<WorkbookRecipeIngredient>();
        if (ingredientsSheet is not null)
        {
            foreach (var rowNo in Rows(ingredientsSheet).Where(x => x >= 2))
            {
                var dishName = Text(Get(ingredientsSheet, rowNo, 1));
                if (string.IsNullOrWhiteSpace(dishName)) continue;
                var ingName = Text(Get(ingredientsSheet, rowNo, 2));
                if (string.IsNullOrWhiteSpace(ingName)) continue;
                var qty4 = Decimal(Get(ingredientsSheet, rowNo, 3)) ?? 0m;
                recipeIngredients.Add(new WorkbookRecipeIngredient(dishName, ingName, qty4, "г"));
            }
        }

        var compositionRows=new List<WorkbookCompositionRow>();
        int nameCol = 2, compCol = 3, timeCol = 4;
        int? calCol = null, pCol = null, fCol = null, cCol = null;

        for (int col = 1; col <= 20; col++)
        {
            var header = Text(Get(salads, 1, col)).ToLowerInvariant();
            if (string.IsNullOrWhiteSpace(header)) continue;
            if (header.Contains("назв") || header.Contains("блюдо") || header.Contains("наимен")) nameCol = col;
            else if (header.Contains("состав") || header.Contains("ингред") || header.Contains("рецепт")) compCol = col;
            else if (header.Contains("время")) timeCol = col;
            else if (header.Contains("ккал") || header.Contains("калори") || header.Contains("энерг") || header.Contains("kcal")) calCol = col;
            else if (header.Contains("белк") || header.Contains("белок") || header.Equals("б", StringComparison.OrdinalIgnoreCase) || header.Contains("protein")) pCol = col;
            else if (header.Contains("жир") || header.Equals("ж", StringComparison.OrdinalIgnoreCase) || header.Contains("fat")) fCol = col;
            else if (header.Contains("углев") || header.Equals("у", StringComparison.OrdinalIgnoreCase) || header.Contains("carbs") || header.Contains("carbohydrate")) cCol = col;
        }

        if (calCol is null && Get(salads, 1, 5) != Cell.Empty) calCol = 5;
        if (pCol is null && Get(salads, 1, 6) != Cell.Empty) pCol = 6;
        if (fCol is null && Get(salads, 1, 7) != Cell.Empty) fCol = 7;
        if (cCol is null && Get(salads, 1, 8) != Cell.Empty) cCol = 8;

        foreach(var rowNo in Rows(salads).Where(x=>x>=2))
        {
            var name=Text(Get(salads,rowNo,nameCol));
            var composition=Text(Get(salads,rowNo,compCol));
            var time=Text(Get(salads,rowNo,timeCol));
            var calories = calCol.HasValue ? ParseDecimalVal(Get(salads, rowNo, calCol.Value)) : null;
            var protein = pCol.HasValue ? ParseDecimalVal(Get(salads, rowNo, pCol.Value)) : null;
            var fat = fCol.HasValue ? ParseDecimalVal(Get(salads, rowNo, fCol.Value)) : null;
            var carbs = cCol.HasValue ? ParseDecimalVal(Get(salads, rowNo, cCol.Value)) : null;

            if(name.Length==0)continue;
            if(name.Length>160)name=name[..160];
            if(composition.Length>1000)composition=composition[..1000];
            if(time.Length>100)time=time[..100];
            dishes[$"Salads|{name}"]=new WorkbookDishReference(name,"Salads");
            compositionRows.Add(new WorkbookCompositionRow(rowNo,name,composition,time.Length==0?null:time,calories,protein,fat,carbs));
        }

        var shoppingRows=new List<WorkbookShoppingRow>();
        decimal? monthlyTotal=null;
        string? monthlyFormula=null;
        foreach(var rowNo in Rows(monthlyShopping).Where(x=>x>=2))
        {
            var product=Text(Get(monthlyShopping,rowNo,2));
            var total=Get(monthlyShopping,rowNo,6);
            var isGrandTotal=total.Formula?.StartsWith("SUM(",StringComparison.OrdinalIgnoreCase)==true;
            if(isGrandTotal){monthlyTotal=Decimal(total);monthlyFormula=total.Formula;total=Cell.Empty;}
            if(product.Length==0||product.Equals("итого",StringComparison.OrdinalIgnoreCase)||product.Equals("сумма",StringComparison.OrdinalIgnoreCase))continue;
            var qty=Get(monthlyShopping,rowNo,3);
            var unit=Text(Get(monthlyShopping,rowNo,4));
            var price=Get(monthlyShopping,rowNo,5);
            var category=Text(Get(monthlyShopping,rowNo,1));
            var rawQty=Text(qty);
            if(product.Length>180)product=product[..180];
            if(category.Length>120)category=category[..120];
            if(rawQty.Length>80)rawQty=rawQty[..80];
            if(unit.Length>30)unit=unit[..30];
            if(total.Formula?.Length>100)total=total with{Formula=total.Formula[..100]};
            var quantity=Decimal(qty);var unitPrice=Decimal(price);var lineTotal=Decimal(total);
            if(quantity<0||unitPrice<0||lineTotal<0)throw new InvalidDataException($"Shopping reference at row {rowNo} contains a negative amount.");
            shoppingRows.Add(new WorkbookShoppingRow(rowNo,category.Length==0?null:category,product,rawQty.Length==0?null:rawQty,quantity,unit.Length==0?null:unit,unitPrice,total.Formula is null?null:"="+total.Formula,lineTotal));
        }

        var weeklyRows=new List<WorkbookWeeklyRow>();
        var weekNumber=0;var weekLabel="";
        foreach(var rowNo in Rows(weeklyShopping))
        {
            var product=Text(Get(weeklyShopping,rowNo,1));
            var quantity=Text(Get(weeklyShopping,rowNo,2));
            var purpose=Text(Get(weeklyShopping,rowNo,3));
            if(product.Contains("НЕДЕЛЯ",StringComparison.OrdinalIgnoreCase)){weekNumber++;weekLabel=product;continue;}
            if(product.Equals("продукт",StringComparison.OrdinalIgnoreCase)||product.Length==0||quantity.Length==0)continue;
            if(weekNumber==0){weekNumber=1;weekLabel="Неделя 1";}
            if(product.Length>180)product=product[..180];
            if(quantity.Length>100)quantity=quantity[..100];
            if(purpose.Length>300)purpose=purpose[..300];
            if(weekLabel.Length>100)weekLabel=weekLabel[..100];
            weeklyRows.Add(new WorkbookWeeklyRow(rowNo,weekNumber,weekLabel,product,quantity,purpose.Length==0?null:purpose));
        }

        return new ParsedWorkbook(schedule,compositionRows,shoppingRows,weeklyRows,monthlyTotal,monthlyFormula,dishes.Values.ToList(),recipes,recipeIngredients);
    }

    private static string MapCategoryKey(string rawCategory)
    {
        var lower = rawCategory.Trim().ToLowerInvariant();
        if (lower.Contains("завтрак")) return "Breakfasts";
        if (lower.Contains("обед")) return "Soups";
        if (lower.Contains("ужин")) return "Mains";
        if (lower.Contains("салат")) return "Salads";
        return "Mains";
    }

    private static XDocument ReadXml(ZipArchive archive,string path)
    {
        var entry=archive.GetEntry(path)??throw new InvalidDataException($"Workbook entry '{path}' was not found.");
        using var input=entry.Open();
        return XDocument.Load(input,LoadOptions.None);
    }

    private static string ResolveSheetPath(string target)
    {
        var rooted=target.StartsWith('/');
        var segments=new List<string>();
        var value=(rooted?target[1..]:"xl/"+target).Replace('\\','/');
        foreach(var segment in value.Split('/',StringSplitOptions.RemoveEmptyEntries))
        {
            if(segment==".")continue;
            if(segment=="..")
            {
                if(segments.Count==0)throw new InvalidDataException("Workbook worksheet relationship escapes the archive root.");
                segments.RemoveAt(segments.Count-1);continue;
            }
            segments.Add(segment);
        }
        return string.Join('/',segments);
    }

    private static List<string> ReadSharedStrings(ZipArchive archive)
    {
        var entry=archive.GetEntry("xl/sharedStrings.xml");
        if(entry is null)return [];
        using var stream=entry.Open();var doc=XDocument.Load(stream);
        return doc.Root?.Elements(S+"si").Select(si=>string.Concat(si.Descendants(S+"t").Select(t=>t.Value))).ToList()??[];
    }

    private static Dictionary<(int Row,int Col),Cell> ReadCells(XDocument doc,IReadOnlyList<string> shared)
    {
        var result=new Dictionary<(int Row,int Col),Cell>();
        foreach(var node in doc.Root?.Element(S+"sheetData")?.Elements(S+"row")??[])
        foreach(var cell in node.Elements(S+"c"))
        {
            var address=(string?)cell.Attribute("r");if(address is null)continue;
            var match=Regex.Match(address,"^([A-Z]+)([0-9]+)$",RegexOptions.CultureInvariant);
            if(!match.Success)continue;
            var column=0;foreach(var ch in match.Groups[1].Value)column=checked(column*26+ch-'A'+1);
            var row=int.Parse(match.Groups[2].Value,CultureInfo.InvariantCulture);
            var type=(string?)cell.Attribute("t");
            var value=cell.Element(S+"v")?.Value??"";
            if(type=="s"&&int.TryParse(value,NumberStyles.None,CultureInfo.InvariantCulture,out var index)&&index>=0&&index<shared.Count)value=shared[index];
            else if(type=="inlineStr")value=string.Concat(cell.Element(S+"is")?.Descendants(S+"t").Select(t=>t.Value)??[]);
            var formula=cell.Element(S+"f")?.Value;
            result[(row,column)]=new Cell(value,formula,type);
        }
        return result;
    }

    private static IEnumerable<int> Rows(Dictionary<(int Row,int Col),Cell> cells)=>cells.Keys.Select(x=>x.Row).Distinct().Order();
    private static Cell Get(Dictionary<(int Row,int Col),Cell> cells,int row,int col)=>cells.TryGetValue((row,col),out var c)?c:Cell.Empty;
    private static string Text(Cell cell)=>cell.Value.Trim();
    private static string ColumnName(int column){var result="";while(column>0){column--;result=(char)('A'+column%26)+result;column/=26;}return result;}
    private static string DishName(string raw){var i=raw.IndexOf('(');var result=(i<0?raw:raw[..i]).Trim();return result.Length>160?result[..160]:result;}

    private static DateOnly? ParseDate(Cell cell)
    {
        if(cell.Type=="d"&&DateTime.TryParse(cell.Value,CultureInfo.InvariantCulture,DateTimeStyles.None,out var iso))return DateOnly.FromDateTime(iso);
        if(double.TryParse(cell.Value,NumberStyles.Float,CultureInfo.InvariantCulture,out var serial)&&serial>=1&&serial<=100000)
        {
            try{return DateOnly.FromDateTime(DateTime.FromOADate(serial));}catch(ArgumentException){return null;}
        }
        if(DateTime.TryParseExact(cell.Value,["dd.MM.yyyy","d.M.yyyy","yyyy-MM-dd"],CultureInfo.GetCultureInfo("ru-RU"),DateTimeStyles.None,out var parsed))return DateOnly.FromDateTime(parsed);
        return null;
    }

    private static decimal? Decimal(Cell cell)
    {
        if(decimal.TryParse(cell.Value,NumberStyles.Number,CultureInfo.InvariantCulture,out var value))return value;
        if(decimal.TryParse(cell.Value,NumberStyles.Number,CultureInfo.GetCultureInfo("ru-RU"),out value))return value;
        return null;
    }

    private static decimal? ParseDecimalVal(Cell cell)
    {
        if (string.IsNullOrWhiteSpace(cell.Value)) return null;
        var dec = Decimal(cell);
        if (dec.HasValue && dec.Value >= 0) return dec.Value;
        var match = Regex.Match(cell.Value, @"(\d+(?:[.,]\d+)?)", RegexOptions.CultureInvariant);
        if (match.Success)
        {
            var str = match.Groups[1].Value.Replace(',', '.');
            if (decimal.TryParse(str, NumberStyles.Number, CultureInfo.InvariantCulture, out var v) && v >= 0)
                return v;
        }
        return null;
    }

    private sealed record Cell(string Value,string? Formula,string? Type)
    {
        public static Cell Empty { get; }=new("",null,null);
    }
}
