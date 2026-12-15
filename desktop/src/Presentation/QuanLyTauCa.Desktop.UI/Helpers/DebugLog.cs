using System;
using System.IO;

namespace QuanLyTauCa.Desktop.UI.Helpers
{
    public static class DebugLog
    {
        private static readonly string LogPath = Path.Combine(
            AppDomain.CurrentDomain.BaseDirectory, 
            "debug_log.txt"
        );

        public static void Write(string message)
        {
            try
            {
                var timestamp = DateTime.Now.ToString("HH:mm:ss.fff");
                var logLine = $"[{timestamp}] {message}\n";
                File.AppendAllText(LogPath, logLine);
            }
            catch
            {
                // Silent fail - don't break app if logging fails
            }
        }

        public static void Clear()
        {
            try
            {
                if (File.Exists(LogPath))
                    File.Delete(LogPath);
            }
            catch
            {
                // Silent fail
            }
        }
    }
}
