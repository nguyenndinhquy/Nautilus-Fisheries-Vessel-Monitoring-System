using System;
using System.Threading.Tasks;
using Microsoft.Extensions.DependencyInjection;
using QuanLyTauCa.Application.Features.Vessels;
using MediatR;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Desktop.UI.Tests;

class Program
{
    static async Task Main(string[] args)
    {
        Console.WriteLine("=== FVMMS Desktop - API Connection Test ===\n");
        
        try
        {
            // Setup DI
            Console.WriteLine("1. Configuring services...");
            var serviceProvider = QuanLyTauCa.Desktop.UI.DependencyInjection.ConfigureServices();
            Console.WriteLine("   ✓ Services configured\n");
            
            // Get services
            Console.WriteLine("2. Resolving dependencies...");
            var logger = serviceProvider.GetRequiredService<ILoggingService>();
            var mediator = serviceProvider.GetRequiredService<IMediator>();
            var apiClient = serviceProvider.GetRequiredService<IApiClient>();
            Console.WriteLine("   ✓ Dependencies resolved\n");
            
            // Test API connection
            Console.WriteLine("3. Testing API connection to http://localhost:4000...");
            Console.WriteLine("   Sending GetVesselListQuery via MediatR...\n");
            
            var query = new GetVesselListQuery();
            var vessels = await mediator.Send(query);
            
            Console.WriteLine($"   ✓ SUCCESS! Received {vessels.Count} vessels from API\n");
            
            if (vessels.Count > 0)
            {
                Console.WriteLine("Vessel List:");
                Console.WriteLine("─────────────────────────────────────────────────────");
                foreach (var vessel in vessels)
                {
                    Console.WriteLine($"  [{vessel.VesselCode}] {vessel.VesselName}");
                    Console.WriteLine($"    Type: {vessel.VesselType ?? "N/A"}");
                    Console.WriteLine($"    Port: {vessel.RegistrationPort ?? "N/A"}");
                    Console.WriteLine($"    Status: {vessel.StatusText}");
                    Console.WriteLine();
                }
            }
            else
            {
                Console.WriteLine("No vessels found in database.");
                Console.WriteLine("Hint: Run the insert_sample_vessels.sql script in the backend.");
            }
            
            Console.WriteLine("\n=== Test Completed Successfully! ===");
        }
        catch (HttpRequestException ex)
        {
            Console.WriteLine($"\n❌ HTTP ERROR: {ex.Message}");
            Console.WriteLine("\nPossible causes:");
            Console.WriteLine("  1. Backend server is not running");
            Console.WriteLine("  2. Backend is running on a different port");
            Console.WriteLine("  3. CORS is blocking the request");
            Console.WriteLine("\nSolution: Make sure backend is running on http://localhost:4000");
        }
        catch (UnauthorizedAccessException ex)
        {
            Console.WriteLine($"\n❌ AUTH ERROR: {ex.Message}");
            Console.WriteLine("\nYou need to login first to get an access token.");
        }
        catch (Exception ex)
        {
            Console.WriteLine($"\n❌ UNEXPECTED ERROR: {ex.Message}");
            Console.WriteLine($"\nStack Trace:\n{ex.StackTrace}");
        }
        
        Console.WriteLine("\nPress any key to exit...");
        Console.ReadKey();
    }
}
