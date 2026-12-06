using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Pipes;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Script.Serialization;

namespace A1.UI.Services
{
    /// <summary>
    /// Hosts the local control pipe (\\.\pipe\A1UiControl) so A1.MCP.exe can drive Project A1 UI
    /// cleanly (live attach, script execution, editor sync, and console log retrieval).
    /// </summary>
    public sealed class McpControlBridge : IDisposable
    {
        public const string ControlPipeName = "A1UiControl";

        private readonly Func<Dictionary<string, object>, Task<Dictionary<string, object>>> _handler;
        private readonly JavaScriptSerializer _json;
        private CancellationTokenSource _cts;
        private bool _disposed;

        public McpControlBridge(Func<Dictionary<string, object>, Task<Dictionary<string, object>>> handler)
        {
            _handler = handler;
            _json = new JavaScriptSerializer();
            _json.MaxJsonLength = 32 * 1024 * 1024;
        }

        public void Start()
        {
            if (_cts != null)
            {
                return;
            }
            _cts = new CancellationTokenSource();
            CancellationToken token = _cts.Token;

            for (int i = 0; i < 2; i++)
            {
                SpawnAcceptWorker(token);
            }
        }

        private void SpawnAcceptWorker(CancellationToken token)
        {
            Task.Run(async delegate
            {
                while (!token.IsCancellationRequested)
                {
                    bool shouldDelay = false;
                    try
                    {
                        using (NamedPipeServerStream server = new NamedPipeServerStream(
                            ControlPipeName,
                            PipeDirection.InOut,
                            4,
                            PipeTransmissionMode.Byte,
                            PipeOptions.Asynchronous))
                        {
                            await server.WaitForConnectionAsync(token);

                            using (StreamReader reader = new StreamReader(server, new UTF8Encoding(false), false, 4096, true))
                            using (StreamWriter writer = new StreamWriter(server, new UTF8Encoding(false), 4096, true))
                            {
                                writer.AutoFlush = true;
                                string line = await reader.ReadLineAsync();
                                if (!string.IsNullOrEmpty(line))
                                {
                                    Dictionary<string, object> response = await ProcessLineAsync(line);
                                    string outJson = _json.Serialize(response);
                                    await writer.WriteLineAsync(outJson);
                                    await writer.FlushAsync();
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
                            await Task.Delay(150, token);
                        }
                        catch (OperationCanceledException)
                        {
                            break;
                        }
                    }
                }
            }, token);
        }

        private async Task<Dictionary<string, object>> ProcessLineAsync(string line)
        {
            try
            {
                Dictionary<string, object> req = _json.Deserialize<Dictionary<string, object>>(line);
                if (req == null)
                {
                    return MakeError("Invalid JSON request.");
                }
                if (_handler == null)
                {
                    return MakeError("Control handler not initialized.");
                }
                return await _handler(req);
            }
            catch (Exception ex)
            {
                return MakeError(ex.Message);
            }
        }

        private static Dictionary<string, object> MakeError(string message)
        {
            Dictionary<string, object> err = new Dictionary<string, object>();
            err["ok"] = false;
            err["error"] = message;
            return err;
        }

        public void Dispose()
        {
            if (_disposed)
            {
                return;
            }
            _disposed = true;
            if (_cts != null)
            {
                _cts.Cancel();
                _cts.Dispose();
                _cts = null;
            }
        }
    }
}
