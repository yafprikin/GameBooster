namespace GameBooster.Core.Interfaces
{
    // SOAP servisi için ServiceContract ve OperationContract attribute'ları
    // SoapCore tarafından otomatik olarak işlenecektir
    public interface ISystemRequirementService 
    {
        string CheckRequirement(string gameName, int ramAmount);
    }
}