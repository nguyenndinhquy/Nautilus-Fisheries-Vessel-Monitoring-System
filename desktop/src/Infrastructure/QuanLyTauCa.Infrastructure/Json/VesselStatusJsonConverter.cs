using System.Text.Json;
using System.Text.Json.Serialization;
using QuanLyTauCa.Domain.Enums;

namespace QuanLyTauCa.Infrastructure.Json;

/// <summary>
/// Custom JsonConverter để xử lý VesselStatus từ backend (lowercase) sang C# enum (PascalCase)
/// Backend Prisma trả về: "active", "inactive", "maintenance", "decommissioned"
/// C# Enum yêu cầu: Active, Inactive, Maintenance, Decommissioned
/// </summary>
public class VesselStatusJsonConverter : JsonConverter<VesselStatus>
{
    public override VesselStatus Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
    {
        if (reader.TokenType == JsonTokenType.Null)
        {
            // Nếu null, trả về giá trị mặc định
            return VesselStatus.Inactive;
        }

        if (reader.TokenType == JsonTokenType.Number)
        {
            // Nếu backend trả về số (0, 1, 2, 3)
            var value = reader.GetInt32();
            return value switch
            {
                0 => VesselStatus.Active,
                1 => VesselStatus.Inactive,
                2 => VesselStatus.Maintenance,
                3 => VesselStatus.Decommissioned,
                _ => throw new JsonException($"Unknown VesselStatus numeric value: {value}")
            };
        }

        if (reader.TokenType == JsonTokenType.String)
        {
            var value = reader.GetString();
            
            if (string.IsNullOrWhiteSpace(value))
            {
                return VesselStatus.Inactive;
            }

            // Chuyển lowercase sang PascalCase và parse enum
            return value.ToLowerInvariant() switch
            {
                "active" => VesselStatus.Active,
                "inactive" => VesselStatus.Inactive,
                "maintenance" => VesselStatus.Maintenance,
                "decommissioned" => VesselStatus.Decommissioned,
                _ => throw new JsonException($"Unknown VesselStatus string value: '{value}'")
            };
        }

        throw new JsonException($"Unexpected token type for VesselStatus: {reader.TokenType}");
    }

    public override void Write(Utf8JsonWriter writer, VesselStatus value, JsonSerializerOptions options)
    {
        // Khi gửi lên backend, chuyển về lowercase
        var stringValue = value switch
        {
            VesselStatus.Active => "active",
            VesselStatus.Inactive => "inactive",
            VesselStatus.Maintenance => "maintenance",
            VesselStatus.Decommissioned => "decommissioned",
            _ => throw new JsonException($"Unknown VesselStatus enum value: {value}")
        };

        writer.WriteStringValue(stringValue);
    }
}
