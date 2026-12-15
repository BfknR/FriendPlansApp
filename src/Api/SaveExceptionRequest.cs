using Domain;

namespace Api;

public record SaveExceptionRequest(int Mask)
{
    public bool IsValid() => DayAvailability.IsValidMask(Mask);

};