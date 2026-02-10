using GameBooster.Core.Entities;
using GameBooster.Core.Interfaces;
using GameBooster.Data;
using GameBooster.Service;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using SoapCore;

var builder = WebApplication.CreateBuilder(args);

//Hangi context'i kullanacağımızı anlattık
builder.Services.AddDbContext<GameBoosterDbContext>(options =>
options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection"))
);

// Identity Ayarlarımız
builder.Services.AddIdentity<AppUser, IdentityRole<int>>(options =>
{
    options.Password.RequireDigit = false;
    options.Password.RequireLowercase = false;
    options.Password.RequireUppercase = false;
    options.Password.RequireNonAlphanumeric = false; // *! gibi karakterler istemiyoruz.
    options.Password.RequiredLength = 3; //En az 3 karakterli şifre

    options.User.RequireUniqueEmail = true; //Aynı email'e sahip en az 2 kullanıcı olmasın
})
.AddEntityFrameworkStores<GameBoosterDbContext>()
.AddDefaultTokenProviders();


builder.Services.AddScoped<IHardwareService, HardwareService>();


builder.Services.AddSoapCore(); // Yazdığımız SOAP servisini yayınlamak için gerekli
builder.Services.AddScoped<ISystemRequirementService, SystemRequirementService>();

// Add services to the container.
builder.Services.AddControllersWithViews();

var app = builder.Build();

using (var scope = app.Services.CreateScope())
{
    var services = scope.ServiceProvider;
    var context = services.GetRequiredService<GameBoosterDbContext>(); //GetService methodu kullanılırsa Null dönebilir ancak 
    //GetRequiredService kullandığımızda veritabanı bulunamazsa hata fırlatılır ve uygulama kapanır.

    context.Database.EnsureCreated();

    DbSeeder.Seed(context);

    await DbSeeder.SeedRolesAndAdminAsync(services);
}


// Configure the HTTP request pipeline.
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error/500");
    app.UseHsts();
}
else 
{

}
// 404 (Bulunamadı) hatalarını yakalar
app.UseStatusCodePagesWithReExecute("/Error/PageNotFound");

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();

app.UseAuthentication(); // Kimlik Doğrulama
app.UseAuthorization(); // Yetkilendirme

((IApplicationBuilder)app).UseSoapEndpoint<ISystemRequirementService>(
    "/Service.asmx",
    new SoapEncoderOptions(),
    SoapSerializer.DataContractSerializer,
    caseInsensitivePath: true
);

app.UseAuthorization();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

app.Run();
