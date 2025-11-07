using System;
using System.Threading.Tasks;
using QuanLyTauCa.Application.Common.Interfaces;
using QuanLyTauCa.Application.Features.Vessels;
using MediatR;

namespace QuanLyTauCa.Desktop.UI;

/// <summary>
/// Simple test program to verify API connection
/// </summary>
public class ApiTest
{
    public static async Task TestApiConnection(IServiceProvider serviceProvider)
    {
        try
        {
            Console.WriteLine("=== Testing API Connection ===");
            
            var logger = (ILoggingService)serviceProvider.GetService(typeof(ILoggingService))!;
            var mediator = (IMediator)serviceProvider.GetService(typeof(IMediator))!;
            
            logger.LogInformation("Starting API test...");
            Console.WriteLine("Logger initialized");
            
            // Test query
            var query = new GetVesselListQuery { Page = 1, PageSize = 10 };
            Console.WriteLine("Sending GetVesselListQuery...");
            
            var result = await mediator.Send(query);
            Console.WriteLine($"Received {result.Data.Count} vessels from API");
            
            if (result.Pagination != null)
            {
                Console.WriteLine($"Page {result.Pagination.Page} of {result.Pagination.TotalPages} (Total: {result.Pagination.TotalCount})");
            }
            
            foreach (var vessel in result.Data)
            {
                Console.WriteLine($"- {vessel.VesselCode}: {vessel.VesselName} ({vessel.StatusText})");
            }
            
            logger.LogInformation("API test completed successfully");
        }
        catch (Exception ex)
        {
            Console.WriteLine($"ERROR: {ex.Message}");
            Console.WriteLine($"Stack trace: {ex.StackTrace}");
        }
    }
}
