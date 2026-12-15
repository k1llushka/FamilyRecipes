using FamilyRecipes.Api.Data;
using FamilyRecipes.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace FamilyRecipes.Api.Controllers;

[ApiController,Authorize,ServiceFilter(typeof(RequireActiveHouseholdFilter)),Route("api/imports")]
public sealed class ImportsController(ExcelWorkbookImportService importer,FamilyRecipesContext db):ControllerBase
{
    [HttpPost("excel"),Consumes("multipart/form-data"),RequestSizeLimit(15_000_000)]
    public async Task<IActionResult> ImportExcel(IFormFile? file,CancellationToken ct)
    {
        if(file is null||file.Length==0)return BadRequest(new{error="Прикрепите книгу Excel (.xlsx) в поле file."});
        if(file.Length>15_000_000)return StatusCode(StatusCodes.Status413PayloadTooLarge,new{error="Размер книги превышает 15 МБ."});
        if(!string.Equals(Path.GetExtension(file.FileName),".xlsx",StringComparison.OrdinalIgnoreCase))return BadRequest(new{error="Поддерживается только формат .xlsx."});
        try
        {
            await using var stream=file.OpenReadStream();
            var result=await importer.ImportAsync(stream,file.FileName,ct);
            return result.AlreadyImported?Ok(result):CreatedAtAction(nameof(GetBatch),new{id=result.BatchId},result);
        }
        catch(UnauthorizedAccessException){return Forbid();}
        catch(InvalidDataException ex){return BadRequest(new{error=ex.Message});}
    }

    [HttpGet]
    public async Task<IActionResult> List(CancellationToken ct)=>Ok(await db.SourceImportBatches.AsNoTracking().OrderByDescending(x=>x.ImportedAt)
        .Select(x=>new{id=x.Id,sourceFile=x.SourceFile,sourceHash=x.SourceHash,importedAt=x.ImportedAt,notes=x.Notes}).ToListAsync(ct));

    [HttpGet("{id:int}")]
    public async Task<IActionResult> GetBatch(int id,CancellationToken ct)
    {
        var batch=await db.SourceImportBatches.AsNoTracking().FirstOrDefaultAsync(x=>x.Id==id,ct);
        if(batch is null)return NotFound();
        var schedule=await db.ImportedMenuSchedule.AsNoTracking().Where(x=>x.BatchId==id).OrderBy(x=>x.SourceRow).ThenBy(x=>x.SourceColumn).ToListAsync(ct);
        var shopping=await db.ImportedShoppingReferences.AsNoTracking().Where(x=>x.BatchId==id).OrderBy(x=>x.SourceRow).ToListAsync(ct);
        var weekly=await db.ImportedWeeklyShoppingItems.AsNoTracking().Where(x=>x.BatchId==id).OrderBy(x=>x.SourceRow).ToListAsync(ct);
        return Ok(new{batch.Id,batch.SourceFile,batch.SourceHash,batch.ImportedAt,schedule,shopping,weekly});
    }
}
