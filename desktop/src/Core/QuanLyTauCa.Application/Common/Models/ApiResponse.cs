using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.Common.Models
{
    public class ApiResponse<T>
    {
        [JsonPropertyName("success")]
        public bool Success { get; set; }

        [JsonPropertyName("data")]
        public T? Data { get; set; }

        [JsonPropertyName("message")]
        public string? Message { get; set; }

        [JsonPropertyName("pagination")]
        public PaginationMetadata? Pagination { get; set; }
    }
}
