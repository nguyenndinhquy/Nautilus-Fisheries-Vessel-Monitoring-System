using System.Text.Json.Serialization;

namespace QuanLyTauCa.Application.Common.Models
{
    /// <summary>
    /// Pagination metadata returned by the backend API
    /// Backend format: { "total": 3, "limit": 10, "offset": 0 }
    /// </summary>
    public class PaginationMetadata
    {
        /// <summary>
        /// Total number of items across all pages
        /// </summary>
        [JsonPropertyName("total")]
        public int Total { get; set; }

        /// <summary>
        /// Number of items per page
        /// </summary>
        [JsonPropertyName("limit")]
        public int Limit { get; set; }

        /// <summary>
        /// Current offset (0-based)
        /// </summary>
        [JsonPropertyName("offset")]
        public int Offset { get; set; }

        // Calculated properties for compatibility with existing code
        public int TotalItems => Total;
        public int PageSize => Limit;
        public int CurrentPage => Limit > 0 ? (Offset / Limit) + 1 : 1;
        public int TotalPages => Limit > 0 ? (int)Math.Ceiling((double)Total / Limit) : 0;
    }
}
