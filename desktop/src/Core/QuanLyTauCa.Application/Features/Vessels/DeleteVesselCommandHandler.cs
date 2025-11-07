using MediatR;
using QuanLyTauCa.Application.Common.Interfaces;

namespace QuanLyTauCa.Application.Features.Vessels;

/// <summary>
/// Handler xử lý DeleteVesselCommand
/// Gọi API backend để xóa tàu cá
/// </summary>
public class DeleteVesselCommandHandler : IRequestHandler<DeleteVesselCommand, bool>
{
    private readonly IApiClient _apiClient;
    private readonly ILoggingService _logger;

    public DeleteVesselCommandHandler(IApiClient apiClient, ILoggingService logger)
    {
        _apiClient = apiClient;
        _logger = logger;
    }

    public async Task<bool> Handle(DeleteVesselCommand request, CancellationToken cancellationToken)
    {
        try
        {
            _logger.LogInformation("Deleting vessel {VesselId}", request.VesselId);

            // Gọi API backend để xóa tàu
            await _apiClient.DeleteAsync(
                $"api/vessels/{request.VesselId}",
                cancellationToken
            );

            _logger.LogInformation("Successfully deleted vessel {VesselId}", request.VesselId);
            return true;
        }
        catch (HttpRequestException ex)
        {
            _logger.LogError(ex, "HTTP request failed while deleting vessel {VesselId}", request.VesselId);
            return false;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Unexpected error while deleting vessel {VesselId}", request.VesselId);
            return false;
        }
    }
}
