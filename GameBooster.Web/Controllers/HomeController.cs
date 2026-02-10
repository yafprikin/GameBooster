using System.Diagnostics;
using Microsoft.AspNetCore.Mvc;
using GameBooster.Web.Models;
using GameBooster.Core.Interfaces;
using Microsoft.EntityFrameworkCore.Metadata.Internal;
using Microsoft.AspNetCore.Identity;
using GameBooster.Core.Entities;

namespace GameBooster.Web.Controllers;

public class HomeController : Controller
{
    private readonly IHardwareService _hardwareService;
    private readonly ISystemRequirementService _systemRequiredService;
    private readonly UserManager<AppUser> _userManager;

    public HomeController(IHardwareService hardwareService, ISystemRequirementService systemRequiredService, UserManager<AppUser> userManager)
    {
        _hardwareService = hardwareService;
        _systemRequiredService = systemRequiredService;
        _userManager = userManager;
    }

    public async Task<IActionResult> Index()
{
    var model = new HomeIndexViewModel
    {
        GpuList = await _hardwareService.GetGPUsAsync(),
        CpuList = await _hardwareService.GetCPUsAsync(),
        GameList = await _hardwareService.GetGamesAsync(),
    };

    // EĞER GİRİŞ YAPMIŞSA SİSTEMLERİNİ ÇEK
    if (User.Identity?.IsAuthenticated == true)
    {
        var userId = int.Parse(_userManager.GetUserId(User)!);
        model.UserSystems = await _hardwareService.GetUserSystemsAsync(userId);
    }

    return View(model);
}
    [HttpPost]
    public async Task<IActionResult> Index(HomeIndexViewModel model) 
    {
        if (model.SelectedGpuId == 0 || model.SelectedCpuId == 0 || model.SelectedGameId == 0) 
        {
            //Listeler post işleminden sonra kaybolur dolayısıyla tekrar vermeliyiz.
            model.GpuList = await _hardwareService.GetGPUsAsync();
            model.CpuList = await _hardwareService.GetCPUsAsync();
            model.GameList = await _hardwareService.GetGamesAsync();


            ViewBag.Error = "Lütfen tüm Seçimleri yapınız!";
            return View(model);
        }

        var games = await _hardwareService.GetGamesAsync();
        var selectedGame = games.FirstOrDefault(g=> g.Id == model.SelectedGameId);
        string gameName = selectedGame != null ? selectedGame.Name : "Bilinmeyen Oyun";

        string requirementResult = _systemRequiredService.CheckRequirement(gameName, model.RamAmount);

        TempData["Requirement_Result"] = requirementResult;

        double fps = 0;

        if(requirementResult.Contains("YETERSİZ")) 
        {
            fps = 0;
        }
        else 
        {
            fps = await _hardwareService.CalculateFpsAsync(
            model.SelectedGpuId,
            model.SelectedCpuId,
            model.SelectedGameId,
            model.RamAmount
            );

        }

        TempData["FPS_Result"] = fps.ToString(); //TempData veriyi Cookie içinde tutar.
        // Double türü doğrudan cookie'ye giderse bazen kafa kartıştırabilir.ToString() yapmazsak hata alabiliriz.

        return RedirectToAction("Index");
    }
}
