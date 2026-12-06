using System;
using System.IO;
using System.IO.Pipes;
using System.Text;
using System.Threading;
using System.Threading.Tasks;

namespace A1.UI.Services
{
    /// <summary>
    /// Handles Named Pipe IPC between the .NET Framework UI and the injected C++ x64 module.
    /// </summary>
    public sealed class PipeBridge : IDisposable
    {
        public const string CommandPipeName = "A1Executor";
        public const string LogPipeName = "A1ExecutorLog";

        private CancellationTokenSource _logCts;
        private bool _disposed;

        public event Action<string, string> LogReceived;
        public event Action<bool> ConnectionStateChanged;

        public bool IsPipeAvailable()
        {
            return File.Exists("\\\\.\\pipe\\" + CommandPipeName);
        }

        public async Task<bool> SendScriptAsync(string script)
        {
            if (string.IsNullOrEmpty(script))
            {
                return false;
            }

            return await Task.Run(delegate
            {
                try
                {
                    using (NamedPipeClientStream client = new NamedPipeClientStream(".", CommandPipeName, PipeDirection.Out))
                    {
                        client.Connect(1500);
                        byte[] payload = Encoding.UTF8.GetBytes(script);
                        byte[] header = BitConverter.GetBytes(payload.Length);
                        client.Write(header, 0, header.Length);
                        client.Write(payload, 0, payload.Length);
                        client.Flush();
                    }
                    return true;
                }
                catch (Exception ex)
                {
                    RaiseLog("ERROR", "Pipe send failed: " + ex.Message);
                    return false;
                }
            });
        }

        public void StartLogListener()
        {
            if (_logCts != null)
            {
                return;
            }

            _logCts = new CancellationTokenSource();
            CancellationToken token = _logCts.Token;

            Task.Run(async delegate
            {
                bool lastState = false;
                while (!token.IsCancellationRequested)
                {
                    bool currentState = IsPipeAvailable();
                    if (currentState != lastState)
                    {
                        lastState = currentState;
                        if (ConnectionStateChanged != null)
                        {
                            ConnectionStateChanged(currentState);
                        }
                    }

                    bool shouldDelay = false;
                    try
                    {
                        using (NamedPipeServerStream server = new NamedPipeServerStream(
                            LogPipeName,
                            PipeDirection.In,
                            1,
                            PipeTransmissionMode.Byte,
                            PipeOptions.Asynchronous))
                        {
                            await server.WaitForConnectionAsync(token);
                            using (StreamReader reader = new StreamReader(server, Encoding.UTF8))
                            {
                                while (!token.IsCancellationRequested && server.IsConnected)
                                {
                                    string line = await reader.ReadLineAsync();
                                    if (line == null)
                                    {
                                        break;
                                    }

                                    int sep = line.IndexOf('|');
                                    if (sep > 0)
                                    {
                                        string level = line.Substring(0, sep);
                                        string msg = line.Substring(sep + 1);
                                        RaiseLog(level, msg);
                                    }
                                    else
                                    {
                                        RaiseLog("PRINT", line);
                                    }
                                }
                            }
                        }
                    }
                    catch (OperationCanceledException)
                    {
                        break;
                    }
                    catch
                    {
                        shouldDelay = true;
                    }

                    if (shouldDelay)
                    {
                        try
                        {
                            await Task.Delay(500, token);
                        }
                        catch (OperationCanceledException)
                        {
                            break;
                        }
                    }
                }
            }, token);
        }

        private void RaiseLog(string level, string message)
        {
            if (LogReceived != null)
            {
                LogReceived(level, message);
            }
        }

        public void Dispose()
        {
            if (_disposed)
            {
                return;
            }
            _disposed = true;
            if (_logCts != null)
            {
                _logCts.Cancel();
                _logCts.Dispose();
                _logCts = null;
            }
        }
    }
}
