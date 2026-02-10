# GameBooster OLAP Cube Deployment Rehberi

## 1. SQL Server Analysis Services (SSAS) Kurulumu

### Gereksinimler:
- SQL Server Analysis Services (Multidimensional Mode)
- SQL Server Management Studio (SSMS)
- Visual Studio (SSDT - SQL Server Data Tools)

---

## 2. OLAP Cube Oluşturma Adımları

### Adım 1: Visual Studio'da SSAS Projesi Oluşturma

1. Visual Studio'yu açın
2. **File > New > Project**
3. **Business Intelligence > Analysis Services**
4. **Analysis Services Multidimensional and Data Mining Project** seçin
5. Proje adı: `GameBoosterOLAP`
6. **OK** tıklayın

### Adım 2: Data Source Oluşturma

1. **Solution Explorer**'da **Data Sources** klasörüne sağ tıklayın
2. **New Data Source** seçin
3. **Next** > **New...**
4. Connection ayarları:
   - **Server name**: `localhost` (veya SQL Server adresiniz)
   - **Database name**: `GameBoosterDB`
   - **Authentication**: Windows Authentication
5. **Test Connection** > **OK**
6. **Next** > **Finish**

### Adım 3: Data Source View Oluşturma

1. **Data Source Views** klasörüne sağ tıklayın
2. **New Data Source View** seçin
3. **Next** > Data Source'u seçin > **Next**
4. Şu tabloları seçin:
   - `UserSystems` (Fact Table)
   - `AspNetUsers`
   - `GPUs`
   - `CPUs`
   - `Games`
   - `PredictionLogs`
5. **Next** > **Finish**

### Adım 4: Dimensions (Boyutlar) Oluşturma

#### Dimension 1: User Dimension
1. **Dimensions** klasörüne sağ tıklayın > **New Dimension**
2. **Use an existing table** > **Next**
3. **Data Source View**: GameBoosterDSV
4. **Main table**: AspNetUsers
5. **Key column**: Id
6. **Name column**: UserName
7. **Next** > Attributes ekleyin:
   - User Key (Id)
   - User Name (UserName)
   - Email (Email)
8. **Next** > **Finish**

#### Dimension 2: GPU Dimension
1. **New Dimension** > **Use an existing table**
2. **Main table**: GPUs
3. **Key column**: Id
4. **Name column**: ModelName
5. Attributes:
   - GPU Key (Id)
   - GPU Model (ModelName)
   - VRAM (Vram)
6. **Finish**

#### Dimension 3: CPU Dimension
1. **New Dimension** > **Use an existing table**
2. **Main table**: CPUs
3. **Key column**: Id
4. **Name column**: ModelName
5. Attributes:
   - CPU Key (Id)
   - CPU Model (ModelName)
   - Core Count (CoreCount)
6. **Finish**

#### Dimension 4: Game Dimension
1. **New Dimension** > **Use an existing table**
2. **Main table**: Games
3. **Key column**: Id
4. **Name column**: Name
5. Attributes:
   - Game Key (Id)
   - Game Name (Name)
6. **Finish**

#### Dimension 5: Time Dimension
1. **New Dimension** > **Generate a time table on the server**
2. **Time periods**: Year, Quarter, Month, Date
3. **First calendar day**: 2020-01-01
4. **Last calendar day**: 2030-12-31
5. **Finish**

---

## 3. Cube Oluşturma

### Adım 1: Cube Wizard
1. **Cubes** klasörüne sağ tıklayın > **New Cube**
2. **Use existing tables** > **Next**
3. **Data Source View**: GameBoosterDSV
4. **Measure group tables**: UserSystems seçin
5. **Next**

### Adım 2: Measures (Ölçüler) Tanımlama
**En az 5 Measure ekleyin:**

1. **Total Systems** (Count)
   - Measure: Id
   - Aggregate Function: Count

2. **Average RAM Amount** (Average)
   - Measure: RamAmount
   - Aggregate Function: Average

3. **Total RAM Amount** (Sum)
   - Measure: RamAmount
   - Aggregate Function: Sum

4. **Maximum RAM Amount** (Max)
   - Measure: RamAmount
   - Aggregate Function: Max

5. **Minimum RAM Amount** (Min)
   - Measure: RamAmount
   - Aggregate Function: Min

6. **Average Predicted FPS** (Average) - Bonus
   - Measure: PredictedFps (PredictionLogs tablosundan)
   - Aggregate Function: Average

### Adım 3: Dimensions Seçimi
Tüm oluşturduğunuz dimensions'ları seçin:
- DimUser
- DimGPU
- DimCPU
- DimGame
- DimTime

### Adım 4: Relationships (İlişkiler)
Fact table ile dimension'lar arasındaki ilişkileri tanımlayın:
- UserSystems.AppUserId → DimUser.UserKey
- UserSystems.GPUId → DimGPU.GpuKey
- UserSystems.CPUId → DimCPU.CpuKey
- UserSystems.CreatedDate → DimTime.DateKey

---

## 4. Cube Deployment (Dağıtım)

### Visual Studio'dan Deploy:
1. Projeye sağ tıklayın > **Properties**
2. **Deployment** sekmesi:
   - **Server**: `localhost` (veya SSAS server adresiniz)
   - **Database**: `GameBoosterCube`
3. **OK**
4. Projeye sağ tıklayın > **Deploy**
5. Deployment tamamlanana kadar bekleyin

### SSMS ile Deploy:
1. SQL Server Management Studio'yu açın
2. **Analysis Services** bağlantısı oluşturun
3. XMLA script'i çalıştırın (`GameBooster_OLAP_Cube_Script.xmla`)

---

## 5. Cube Analizi

### SSMS ile Analiz:
1. SSMS'de **GameBoosterCube** veritabanına bağlanın
2. **Cubes** > **GameBooster Cube** > **Browse**
3. Dimensions ve Measures'ları sürükleyip bırakarak analiz yapın

### Excel ile Analiz:
1. Excel'i açın
2. **Data** > **Get Data** > **From Database** > **From Analysis Services Database**
3. Server: `localhost`
4. Database: `GameBoosterCube`
5. **OK**
6. Pivot Table oluşturun

### MDX Sorguları Örnekleri:

```mdx
-- Toplam sistem sayısı
SELECT 
    [Measures].[Total Systems] ON COLUMNS
FROM [GameBooster Cube];

-- GPU'ya göre sistem sayısı
SELECT 
    [DimGPU].[GpuModel].Members ON ROWS,
    [Measures].[Total Systems] ON COLUMNS
FROM [GameBooster Cube];

-- Zaman bazlı analiz
SELECT 
    [DimTime].[Year].Members ON ROWS,
    [Measures].[Total Systems] ON COLUMNS
FROM [GameBooster Cube];

-- Çok boyutlu analiz
SELECT 
    [DimGPU].[GpuModel].Members ON ROWS,
    [DimCPU].[CpuModel].Members ON COLUMNS,
    [Measures].[Average RAM Amount] ON PAGES
FROM [GameBooster Cube];
```

---

## 6. Web Projesine Entegrasyon

### ADOMD.NET Kullanarak:

```csharp
using Microsoft.AnalysisServices.AdomdClient;

// Connection string
string connectionString = "Data Source=localhost;Initial Catalog=GameBoosterCube;";

using (AdomdConnection conn = new AdomdConnection(connectionString))
{
    conn.Open();
    
    // MDX sorgusu
    string mdxQuery = @"
        SELECT 
            [Measures].[Total Systems] ON COLUMNS,
            [DimGPU].[GpuModel].Members ON ROWS
        FROM [GameBooster Cube]";
    
    AdomdCommand cmd = new AdomdCommand(mdxQuery, conn);
    AdomdDataReader reader = cmd.ExecuteReader();
    
    while (reader.Read())
    {
        // Verileri oku
        string gpuModel = reader[0].ToString();
        int totalSystems = Convert.ToInt32(reader[1]);
    }
}
```

### NuGet Paketi:
```
Install-Package Microsoft.AnalysisServices.AdomdClient
```

---

## 7. Örnek Kullanım Senaryoları

### Senaryo 1: En Popüler GPU'lar
```mdx
SELECT 
    TOP 10 [DimGPU].[GpuModel].Members ON ROWS,
    [Measures].[Total Systems] ON COLUMNS
FROM [GameBooster Cube]
ORDER BY [Measures].[Total Systems] DESC;
```

### Senaryo 2: Aylık Sistem Kayıt Trendi
```mdx
SELECT 
    [DimTime].[Month].Members ON ROWS,
    [Measures].[Total Systems] ON COLUMNS
FROM [GameBooster Cube]
WHERE [DimTime].[Year].[2024];
```

### Senaryo 3: GPU ve CPU Kombinasyon Analizi
```mdx
SELECT 
    [DimGPU].[GpuModel].Members ON ROWS,
    [DimCPU].[CpuModel].Members ON COLUMNS,
    [Measures].[Average RAM Amount] ON PAGES
FROM [GameBooster Cube];
```

---

## 8. Troubleshooting (Sorun Giderme)

### Hata: "Cannot connect to Analysis Services"
- SSAS servisinin çalıştığından emin olun
- Windows Authentication kullanıyorsanız, kullanıcı izinlerini kontrol edin

### Hata: "Dimension not found"
- Cube'deki dimension relationships'ları kontrol edin
- Data Source View'deki tabloları doğrulayın

### Hata: "Measure calculation error"
- Measure'ların aggregate function'larını kontrol edin
- Fact table'daki veri tiplerini doğrulayın

---

## 9. Performans İyileştirmeleri

1. **Aggregations** ekleyin (Cube > Aggregations)
2. **Partitions** oluşturun (büyük veri için)
3. **Indexes** ekleyin (source database'de)
4. **Processing** zamanlaması yapın (scheduled)

---

## 10. Kaynaklar

- [Microsoft SSAS Documentation](https://docs.microsoft.com/en-us/analysis-services/)
- [MDX Query Guide](https://docs.microsoft.com/en-us/analysis-services/multidimensional-models/mdx/mdx-query-fundamentals-analysis-services)
- [OLAP Cube Best Practices](https://docs.microsoft.com/en-us/analysis-services/multidimensional-models/olap-logical-cube-objects/cubes-in-multidimensional-models-analysis-services)

---

**Not**: Bu rehber, GameBooster projesi için OLAP cube oluşturma sürecini adım adım açıklar. Gerçek deployment sırasında ortamınıza göre ayarlamalar yapmanız gerekebilir.

