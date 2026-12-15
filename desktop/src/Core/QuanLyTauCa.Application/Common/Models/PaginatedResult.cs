namespace QuanLyTauCa.Application.Common.Models;

/// <summary>
/// Pagination metadata
/// </summary>
public class PaginationInfo
{
    public int Page { get; set; }
    public int Limit { get; set; }
    public int TotalCount { get; set; }
    public int TotalPages { get; set; }
    public bool HasNext { get; set; }
    public bool HasPrevious { get; set; }
}

/// <summary>
/// Paginated result wrapper
/// </summary>
public class PaginatedResult<T>
{
    public List<T> Data { get; set; } = new();
    public PaginationInfo? Pagination { get; set; }
}
