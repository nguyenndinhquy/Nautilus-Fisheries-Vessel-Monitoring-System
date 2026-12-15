using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.Common.Models
{
    public class ApiResponse<T>
    {
        [JsonPropertyName("status")]
        public string Status { get; set; } = string.Empty;

        [JsonPropertyName("data")]
        public T? Data { get; set; }

        [JsonPropertyName("message")]
        public string? Message { get; set; }

        [JsonPropertyName("pagination")]
        public PaginationMetadata? Pagination { get; set; }

        public bool IsSuccess => Status == "success";
    }
}
