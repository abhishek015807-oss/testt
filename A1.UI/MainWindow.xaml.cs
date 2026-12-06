using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Web.Script.Serialization;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Threading;
using Microsoft.Web.WebView2.Core;
using Microsoft.Win32;
using A1.UI.Services;

namespace A1.UI
{
    public sealed class EditorTab
    {
        public string Title { get; set; }
        public string Content { get; set; }
        public string FilePath { get; set; }
    }

    public sealed class PersistedTabState
    {
        public int ActiveIndex { get; set; }
        public List<EditorTab> Tabs { get; set; }
    }

    public sealed class ConsoleLogEntry
    {
        public long Index { get; set; }
        public string Timestamp { get; set; }
        public string Level { get; set; }
        public string Message { get; set; }
    }

    public partial class MainWindow : Window
    {
        private readonly PipeBridge _pipeBridge;
        private readonly McpControlBridge _mcpBridge;
        private readonly WorkspaceService _workspace;
        private readonly List<EditorTab> _tabs;
        private readonly List<ConsoleLogEntry> _consoleEntries;
        private readonly object _consoleLock = new object();
        private readonly JavaScriptSerializer _json;
        private readonly DispatcherTimer _autoAttachTimer;

        private List<ScriptEntry> _allScripts;
        private int _activeTabIndex;
        private bool _editorReady;
        private int _tabCounter;
        private long _totalLogCounter;
        private string _consoleFilter;
        private bool _autoAttachEnabled;
        private int _lastAutoAttachPid;
        private DateTime _lastAttachAttemptUtc;

        public MainWindow()
        {
            InitializeComponent();

            _pipeBridge = new PipeBridge();
            _mcpBridge = new McpControlBridge(HandleMcpRequestAsync);
            _workspace = new WorkspaceService();
            _tabs = new List<EditorTab>();
            _consoleEntries = new List<ConsoleLogEntry>();
            _allScripts = new List<ScriptEntry>();
            _json = new JavaScriptSerializer();
            _json.MaxJsonLength = 32 * 1024 * 1024;
            _activeTabIndex = -1;
            _editorReady = false;
            _tabCounter = 0;
            _totalLogCounter = 0;
            _consoleFilter = "ALL";
            _autoAttachEnabled = false;
            _lastAutoAttachPid = 0;
            _lastAttachAttemptUtc = DateTime.MinValue;

            _autoAttachTimer = new DispatcherTimer();
            _autoAttachTimer.Interval = TimeSpan.FromSeconds(2);
            _autoAttachTimer.Tick += AutoAttachTimer_Tick;

            _pipeBridge.LogReceived += OnPipeLogReceived;
            _pipeBridge.ConnectionStateChanged += OnConnectionStateChanged;

            Loaded += MainWindow_Loaded;
            Closed += MainWindow_Closed;
        }

        private async void MainWindow_Loaded(object sender, RoutedEventArgs e)
        {
            RefreshScriptsList();
            UpdateFilterButtonHighlights();

            if (!LoadTabState())
            {
                AddTab("Script 1.lua", "-- Project A1\r\nprint(\"Hello from Project A1!\")\r\n", null);
            }

            AppendConsole("INFO", "Workspace ready at: " + _workspace.BaseDir);

            _pipeBridge.StartLogListener();
            _mcpBridge.Start();
            AppendConsole("INFO", "MCP control bridge ready (\\\\.\\pipe\\" + McpControlBridge.ControlPipeName + ").");
            await InitializeEditorAsync();
        }

        private void MainWindow_Closed(object sender, EventArgs e)
        {
            _autoAttachTimer.Stop();
            SaveTabState();
            _mcpBridge.Dispose();
            _pipeBridge.Dispose();
        }

        private bool LoadTabState()
        {
            try
            {
                if (!File.Exists(_workspace.TabStateFile))
                {
                    return false;
                }

                string raw = File.ReadAllText(_workspace.TabStateFile, Encoding.UTF8);
                PersistedTabState state = _json.Deserialize<PersistedTabState>(raw);
                if (state == null || state.Tabs == null || state.Tabs.Count == 0)
                {
                    return false;
                }

                _tabs.Clear();
                foreach (EditorTab t in state.Tabs)
                {
                    if (t != null)
                    {
                        _tabCounter++;
                        _tabs.Add(new EditorTab
                        {
                            Title = string.IsNullOrEmpty(t.Title) ? "Script " + _tabCounter + ".lua" : t.Title,
                            Content = t.Content ?? string.Empty,
                            FilePath = t.FilePath
                        });
                    }
                }

                if (_tabs.Count == 0)
                {
                    return false;
                }

                int targetIdx = state.ActiveIndex;
                if (targetIdx < 0 || targetIdx >= _tabs.Count)
                {
                    targetIdx = 0;
                }
                SelectTab(targetIdx);
                return true;
            }
            catch
            {
                return false;
            }
        }

        private void SaveTabState()
        {
            try
            {
                PersistedTabState state = new PersistedTabState
                {
                    ActiveIndex = _activeTabIndex,
                    Tabs = _tabs
                };
                string raw = _json.Serialize(state);
                File.WriteAllText(_workspace.TabStateFile, raw, Encoding.UTF8);
            }
            catch
            {
            }
        }

        private async Task InitializeEditorAsync()
        {
            try
            {
                string userData = Path.Combine(
                    Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                    "ProjectA1",
                    "WebView2");
                Directory.CreateDirectory(userData);

                CoreWebView2Environment env = await CoreWebView2Environment.CreateAsync(null, userData);
                await EditorWebView.EnsureCoreWebView2Async(env);

                EditorWebView.CoreWebView2.Settings.AreDefaultContextMenusEnabled = true;
                EditorWebView.CoreWebView2.Settings.AreDevToolsEnabled = false;
                EditorWebView.CoreWebView2.WebMessageReceived += CoreWebView2_WebMessageReceived;

                string htmlPath = Path.Combine(_workspace.BaseDir, "Assets", "Editor", "index.html");
                if (!File.Exists(htmlPath))
                {
                    AppendConsole("ERROR", "Editor HTML missing: " + htmlPath);
                    return;
                }

                EditorWebView.Source = new Uri(htmlPath);
            }
            catch (Exception ex)
            {
                AppendConsole("ERROR", "WebView2 init failed: " + ex.Message);
            }
        }

        private void CoreWebView2_WebMessageReceived(object sender, CoreWebView2WebMessageReceivedEventArgs e)
        {
            try
            {
                string raw = e.TryGetWebMessageAsString();
                Dictionary<string, object> msg = _json.Deserialize<Dictionary<string, object>>(raw);
                if (msg == null || !msg.ContainsKey("type"))
                {
                    return;
                }

                string type = Convert.ToString(msg["type"]);
                if (type == "ready")
                {
                    _editorReady = true;
                    string mode = msg.ContainsKey("mode") ? Convert.ToString(msg["mode"]) : "unknown";
                    AppendConsole("INFO", "Editor ready (" + mode + ")");
                    SyncTabToEditor();
                }
                else if (type == "contentChanged")
                {
                    if (_activeTabIndex >= 0 && _activeTabIndex < _tabs.Count && msg.ContainsKey("content"))
                    {
                        _tabs[_activeTabIndex].Content = Convert.ToString(msg["content"]);
                    }
                }
                else if (type == "execute")
                {
                    if (msg.ContainsKey("content"))
                    {
                        string code = Convert.ToString(msg["content"]);
                        if (_activeTabIndex >= 0 && _activeTabIndex < _tabs.Count)
                        {
                            _tabs[_activeTabIndex].Content = code;
                        }
                        ExecuteCodeAsync(code);
                    }
                }
                else if (type == "save")
                {
                    if (msg.ContainsKey("content") && _activeTabIndex >= 0 && _activeTabIndex < _tabs.Count)
                    {
                        _tabs[_activeTabIndex].Content = Convert.ToString(msg["content"]);
                    }
                    SaveActiveTabAsync();
                }
            }
            catch (Exception ex)
            {
                AppendConsole("ERROR", "Editor message error: " + ex.Message);
            }
        }

        private async Task<string> GetActiveEditorTextAsync()
        {
            if (_editorReady && EditorWebView.CoreWebView2 != null)
            {
                try
                {
                    string jsonResult = await EditorWebView.CoreWebView2.ExecuteScriptAsync("window.getEditorContent()");
                    string decoded = _json.Deserialize<string>(jsonResult);
                    if (_activeTabIndex >= 0 && _activeTabIndex < _tabs.Count && decoded != null)
                    {
                        _tabs[_activeTabIndex].Content = decoded;
                    }
                    return decoded ?? string.Empty;
                }
                catch
                {
                }
            }

            if (_activeTabIndex >= 0 && _activeTabIndex < _tabs.Count)
            {
                return _tabs[_activeTabIndex].Content ?? string.Empty;
            }
            return string.Empty;
        }

        private async void SyncTabToEditor()
        {
            if (!_editorReady || EditorWebView.CoreWebView2 == null)
            {
                return;
            }
            if (_activeTabIndex < 0 || _activeTabIndex >= _tabs.Count)
            {
                return;
            }

            string text = _tabs[_activeTabIndex].Content ?? string.Empty;
            string serialized = _json.Serialize(text);
            try
            {
                await EditorWebView.CoreWebView2.ExecuteScriptAsync("window.setEditorContent(" + serialized + ")");
            }
            catch (Exception ex)
            {
                AppendConsole("ERROR", "Sync editor failed: " + ex.Message);
            }
        }

        private void AddTab(string title, string content, string filePath)
        {
            _tabCounter++;
            EditorTab tab = new EditorTab
            {
                Title = string.IsNullOrEmpty(title) ? "Script " + _tabCounter + ".lua" : title,
                Content = content ?? string.Empty,
                FilePath = filePath
            };
            _tabs.Add(tab);
            SelectTab(_tabs.Count - 1);
            SaveTabState();
        }

        private void SelectTab(int index)
        {
            if (index < 0 || index >= _tabs.Count)
            {
                return;
            }
            _activeTabIndex = index;
            RenderTabs();
            SyncTabToEditor();
            SaveTabState();
        }

        private void CloseTab(int index)
        {
            if (_tabs.Count <= 1)
            {
                _tabs[0].Content = string.Empty;
                _tabs[0].FilePath = null;
                _tabs[0].Title = "Script 1.lua";
                RenderTabs();
                SyncTabToEditor();
                SaveTabState();
                return;
            }

            _tabs.RemoveAt(index);
            if (_activeTabIndex >= _tabs.Count)
            {
                _activeTabIndex = _tabs.Count - 1;
            }
            RenderTabs();
            SyncTabToEditor();
            SaveTabState();
        }

        private void RenderTabs()
        {
            TabsPanel.Children.Clear();
            for (int i = 0; i < _tabs.Count; i++)
            {
                int idx = i;
                EditorTab tab = _tabs[i];
                bool isActive = (i == _activeTabIndex);

                Border chip = new Border
                {
                    Background = new SolidColorBrush(isActive ? Color.FromRgb(24, 34, 53) : Color.FromRgb(15, 21, 33)),
                    BorderBrush = new SolidColorBrush(isActive ? Color.FromRgb(56, 189, 248) : Color.FromRgb(36, 48, 71)),
                    BorderThickness = new Thickness(1),
                    CornerRadius = new CornerRadius(5),
                    Padding = new Thickness(10, 4, 6, 4),
                    Margin = new Thickness(0, 4, 6, 4),
                    Cursor = Cursors.Hand
                };

                StackPanel row = new StackPanel { Orientation = Orientation.Horizontal };
                TextBlock label = new TextBlock
                {
                    Text = tab.Title,
                    Foreground = new SolidColorBrush(isActive ? Color.FromRgb(241, 245, 249) : Color.FromRgb(148, 163, 184)),
                    FontSize = 12,
                    VerticalAlignment = VerticalAlignment.Center,
                    Margin = new Thickness(0, 0, 8, 0)
                };

                Button closeBtn = new Button
                {
                    Content = "x",
                    Background = Brushes.Transparent,
                    Foreground = new SolidColorBrush(Color.FromRgb(148, 163, 184)),
                    BorderThickness = new Thickness(0),
                    FontSize = 11,
                    Padding = new Thickness(3, 0, 3, 0),
                    Cursor = Cursors.Hand
                };
                closeBtn.Click += delegate(object s, RoutedEventArgs args)
                {
                    args.Handled = true;
                    CloseTab(idx);
                };

                row.Children.Add(label);
                row.Children.Add(closeBtn);
                chip.Child = row;
                chip.MouseLeftButtonDown += delegate
                {
                    SelectTab(idx);
                };

                TabsPanel.Children.Add(chip);
            }
        }

        private void RefreshScriptsList()
        {
            _allScripts = _workspace.GetScripts();
            ApplyScriptFilter();
        }

        private void ApplyScriptFilter()
        {
            string query = (ScriptSearchBox != null && ScriptSearchBox.Text != null)
                ? ScriptSearchBox.Text.Trim()
                : string.Empty;

            if (SearchPlaceholder != null)
            {
                SearchPlaceholder.Visibility = string.IsNullOrEmpty(query)
                    ? Visibility.Visible
                    : Visibility.Collapsed;
            }

            if (string.IsNullOrEmpty(query))
            {
                ScriptsList.ItemsSource = _allScripts;
                return;
            }

            string lower = query.ToLowerInvariant();
            ScriptsList.ItemsSource = _allScripts
                .Where(s => s.Name.ToLowerInvariant().Contains(lower))
                .ToList();
        }

        private void ScriptSearchBox_TextChanged(object sender, TextChangedEventArgs e)
        {
            ApplyScriptFilter();
        }

        private async void ExecuteCodeAsync(string code)
        {
            if (string.IsNullOrWhiteSpace(code))
            {
                AppendConsole("WARN", "Editor is empty.");
                return;
            }

            if (!_pipeBridge.IsPipeAvailable())
            {
                AppendConsole("WARN", "Not attached. Click Attach first (pipe \\\\.\\pipe\\" + PipeBridge.CommandPipeName + " not found).");
                return;
            }

            bool ok = await _pipeBridge.SendScriptAsync(code);
            if (ok)
            {
                AppendConsole("INFO", "Sent " + code.Length + " bytes to Roblox.");
            }
        }

        private void OnPipeLogReceived(string level, string message)
        {
            Dispatcher.BeginInvoke(new Action(delegate
            {
                AppendConsole(level, message);
            }));
        }

        private void OnConnectionStateChanged(bool connected)
        {
            Dispatcher.BeginInvoke(new Action(delegate
            {
                if (connected)
                {
                    StatusDot.Fill = (Brush)FindResource("StatusOk");
                    StatusText.Text = "Attached";
                    StatusText.Foreground = (Brush)FindResource("StatusOk");
                    AppendConsole("INFO", "Connected to A1.Module pipe.");
                }
                else
                {
                    StatusDot.Fill = (Brush)FindResource("StatusErr");
                    StatusText.Text = "Detached";
                    StatusText.Foreground = (Brush)FindResource("TextMuted");
                }
            }));
        }

        private string FormatConsoleLine(ConsoleLogEntry entry)
        {
            return string.Format("[{0}] [{1}] {2}{3}",
                entry.Timestamp,
                entry.Level,
                entry.Message,
                Environment.NewLine);
        }

        private bool MatchesConsoleFilter(string level)
        {
            if (_consoleFilter == "ALL")
            {
                return true;
            }
            return string.Equals(level, _consoleFilter, StringComparison.OrdinalIgnoreCase);
        }

        private void RebuildConsoleText()
        {
            StringBuilder sb = new StringBuilder();
            lock (_consoleLock)
            {
                foreach (ConsoleLogEntry entry in _consoleEntries)
                {
                    if (MatchesConsoleFilter(entry.Level))
                    {
                        sb.Append(FormatConsoleLine(entry));
                    }
                }
            }
            ConsoleBox.Text = sb.ToString();
            ConsoleBox.ScrollToEnd();
        }

        private void AppendConsole(string level, string message)
        {
            string normalizedLevel = string.IsNullOrEmpty(level) ? "INFO" : level.ToUpperInvariant();
            ConsoleLogEntry entry;
            lock (_consoleLock)
            {
                _totalLogCounter++;
                entry = new ConsoleLogEntry
                {
                    Index = _totalLogCounter,
                    Timestamp = DateTime.Now.ToString("HH:mm:ss"),
                    Level = normalizedLevel,
                    Message = message ?? string.Empty
                };

                if (_consoleEntries.Count >= 2000)
                {
                    _consoleEntries.RemoveAt(0);
                }
                _consoleEntries.Add(entry);
            }

            if (MatchesConsoleFilter(normalizedLevel))
            {
                ConsoleBox.AppendText(FormatConsoleLine(entry));
                ConsoleBox.ScrollToEnd();
            }
        }

        private void UpdateFilterButtonHighlights()
        {
            Button[] buttons = new Button[]
            {
                FilterAllBtn, FilterPrintBtn, FilterWarnBtn, FilterErrorBtn, FilterInfoBtn
            };
            Brush accent = (Brush)FindResource("AccentPrimary");
            Brush normalBorder = (Brush)FindResource("BorderSubtle");

            foreach (Button btn in buttons)
            {
                if (btn == null)
                {
                    continue;
                }
                string tag = Convert.ToString(btn.Tag);
                bool active = string.Equals(tag, _consoleFilter, StringComparison.OrdinalIgnoreCase);
                btn.BorderBrush = active ? accent : normalBorder;
                btn.Foreground = active ? accent : (Brush)FindResource("TextPrimary");
            }
        }

        private void FilterConsole_Click(object sender, RoutedEventArgs e)
        {
            Button btn = sender as Button;
            if (btn == null || btn.Tag == null)
            {
                return;
            }
            _consoleFilter = Convert.ToString(btn.Tag);
            UpdateFilterButtonHighlights();
            RebuildConsoleText();
        }

        private void TopMostBtn_Click(object sender, RoutedEventArgs e)
        {
            Topmost = !Topmost;
            TopMostBtn.Foreground = Topmost
                ? (Brush)FindResource("AccentPrimary")
                : (Brush)FindResource("TextMuted");
        }

        private void MinimizeBtn_Click(object sender, RoutedEventArgs e)
        {
            WindowState = WindowState.Minimized;
        }

        private void MaximizeBtn_Click(object sender, RoutedEventArgs e)
        {
            WindowState = (WindowState == WindowState.Maximized)
                ? WindowState.Normal
                : WindowState.Maximized;
        }

        private void CloseBtn_Click(object sender, RoutedEventArgs e)
        {
            Close();
        }

        private void RefreshScriptsBtn_Click(object sender, RoutedEventArgs e)
        {
            RefreshScriptsList();
        }

        private void ScriptsList_MouseDoubleClick(object sender, MouseButtonEventArgs e)
        {
            OpenSelectedScriptInTab();
        }

        private void OpenSelectedScriptInTab()
        {
            ScriptEntry selected = ScriptsList.SelectedItem as ScriptEntry;
            if (selected == null || !File.Exists(selected.FullPath))
            {
                return;
            }

            string content = File.ReadAllText(selected.FullPath);
            AddTab(selected.Name, content, selected.FullPath);
        }

        private void ScriptCtxOpen_Click(object sender, RoutedEventArgs e)
        {
            OpenSelectedScriptInTab();
        }

        private void ScriptCtxExecute_Click(object sender, RoutedEventArgs e)
        {
            ScriptEntry selected = ScriptsList.SelectedItem as ScriptEntry;
            if (selected == null || !File.Exists(selected.FullPath))
            {
                AppendConsole("WARN", "Select a script first.");
                return;
            }

            string content = File.ReadAllText(selected.FullPath);
            ExecuteCodeAsync(content);
        }

        private void ScriptCtxAutoExec_Click(object sender, RoutedEventArgs e)
        {
            ScriptEntry selected = ScriptsList.SelectedItem as ScriptEntry;
            if (selected == null)
            {
                AppendConsole("WARN", "Select a script first.");
                return;
            }

            try
            {
                bool wasAuto = selected.IsAutoExec;
                string newPath = _workspace.ToggleAutoExec(selected);
                if (!string.IsNullOrEmpty(newPath))
                {
                    RefreshScriptsList();
                    AppendConsole("INFO", wasAuto
                        ? "Moved from autoexec: " + selected.Name
                        : "Moved to autoexec: " + selected.Name);
                }
            }
            catch (Exception ex)
            {
                AppendConsole("ERROR", "Move failed: " + ex.Message);
            }
        }

        private void ScriptCtxDelete_Click(object sender, RoutedEventArgs e)
        {
            ScriptEntry selected = ScriptsList.SelectedItem as ScriptEntry;
            if (selected == null)
            {
                AppendConsole("WARN", "Select a script first.");
                return;
            }

            try
            {
                if (_workspace.DeleteScript(selected))
                {
                    RefreshScriptsList();
                    AppendConsole("INFO", "Deleted: " + selected.Name);
                }
            }
            catch (Exception ex)
            {
                AppendConsole("ERROR", "Delete failed: " + ex.Message);
            }
        }

        private void OpenFolderBtn_Click(object sender, RoutedEventArgs e)
        {
            Process.Start("explorer.exe", _workspace.ScriptsDir);
        }

        private void NewTabBtn_Click(object sender, RoutedEventArgs e)
        {
            AddTab(null, "-- New Script\r\n", null);
        }

        private async void FormatBtn_Click(object sender, RoutedEventArgs e)
        {
            if (_editorReady && EditorWebView.CoreWebView2 != null)
            {
                try
                {
                    await EditorWebView.CoreWebView2.ExecuteScriptAsync("window.formatEditor()");
                }
                catch
                {
                }
            }
        }

        private void ClearConsoleBtn_Click(object sender, RoutedEventArgs e)
        {
            lock (_consoleLock)
            {
                _consoleEntries.Clear();
            }
            ConsoleBox.Clear();
        }

        private async void ExecuteBtn_Click(object sender, RoutedEventArgs e)
        {
            string code = await GetActiveEditorTextAsync();
            ExecuteCodeAsync(code);
        }

        private void ClearEditorBtn_Click(object sender, RoutedEventArgs e)
        {
            if (_activeTabIndex >= 0 && _activeTabIndex < _tabs.Count)
            {
                _tabs[_activeTabIndex].Content = string.Empty;
                SyncTabToEditor();
                SaveTabState();
            }
        }

        private void OpenFileBtn_Click(object sender, RoutedEventArgs e)
        {
            OpenFileDialog dlg = new OpenFileDialog
            {
                InitialDirectory = _workspace.ScriptsDir,
                Filter = "Lua Scripts (*.lua;*.luau;*.txt)|*.lua;*.luau;*.txt|All Files (*.*)|*.*"
            };

            if (dlg.ShowDialog() == true)
            {
                string content = File.ReadAllText(dlg.FileName);
                AddTab(Path.GetFileName(dlg.FileName), content, dlg.FileName);
            }
        }

        private async void SaveFileBtn_Click(object sender, RoutedEventArgs e)
        {
            await SaveActiveTabAsync();
        }

        private async Task SaveActiveTabAsync()
        {
            if (_activeTabIndex < 0 || _activeTabIndex >= _tabs.Count)
            {
                return;
            }

            string code = await GetActiveEditorTextAsync();
            EditorTab tab = _tabs[_activeTabIndex];
            string targetPath = tab.FilePath;

            if (string.IsNullOrEmpty(targetPath))
            {
                SaveFileDialog dlg = new SaveFileDialog
                {
                    InitialDirectory = _workspace.ScriptsDir,
                    FileName = tab.Title,
                    Filter = "Lua Script (*.lua)|*.lua|Luau Script (*.luau)|*.luau|Text File (*.txt)|*.txt"
                };

                if (dlg.ShowDialog() != true)
                {
                    return;
                }
                targetPath = dlg.FileName;
            }

            File.WriteAllText(targetPath, code);
            tab.FilePath = targetPath;
            tab.Title = Path.GetFileName(targetPath);
            RenderTabs();
            RefreshScriptsList();
            SaveTabState();
            AppendConsole("INFO", "Saved: " + targetPath);
        }

        private void InsertPreset_UncTest_Click(object sender, RoutedEventArgs e)
        {
            string script =
                "-- Project A1 sUNC Self-Test\r\n" +
                "local pass, fail = 0, 0\r\n" +
                "local function check(name, fn)\r\n" +
                "    local ok, res = pcall(fn)\r\n" +
                "    if ok and res then\r\n" +
                "        pass += 1\r\n" +
                "        print(\"[PASS]\", name)\r\n" +
                "    else\r\n" +
                "        fail += 1\r\n" +
                "        warn(\"[FAIL]\", name, tostring(res))\r\n" +
                "    end\r\n" +
                "end\r\n\r\n" +
                "check(\"identifyexecutor\", function() return type(identifyexecutor()) == \"string\" end)\r\n" +
                "check(\"getgenv isolation\", function()\r\n" +
                "    getgenv().__a1_flag = 1337\r\n" +
                "    return getgenv().__a1_flag == 1337 and getrenv().__a1_flag == nil\r\n" +
                "end)\r\n" +
                "check(\"newcclosure\", function()\r\n" +
                "    local c = newcclosure(function(x) return x + 1 end)\r\n" +
                "    return iscclosure(c) and not islclosure(c) and c(41) == 42\r\n" +
                "end)\r\n" +
                "check(\"threadidentity\", function()\r\n" +
                "    local prev = getthreadidentity()\r\n" +
                "    setthreadidentity(8)\r\n" +
                "    local cur = getthreadidentity()\r\n" +
                "    setthreadidentity(prev)\r\n" +
                "    return cur == 8\r\n" +
                "end)\r\n" +
                "check(\"crypt base64/hash\", function()\r\n" +
                "    local enc = crypt.base64encode(\"ProjectA1\")\r\n" +
                "    return crypt.base64decode(enc) == \"ProjectA1\" and #crypt.hash(\"ProjectA1\", \"sha256\") == 64\r\n" +
                "end)\r\n" +
                "check(\"zstd roundtrip\", function()\r\n" +
                "    local s = string.rep(\"A1\", 32)\r\n" +
                "    return zstddecompress(zstdcompress(s)) == s\r\n" +
                "end)\r\n" +
                "check(\"filesystem\", function()\r\n" +
                "    writefile(\"a1_selftest.txt\", \"ok\")\r\n" +
                "    local v = isfile(\"a1_selftest.txt\") and readfile(\"a1_selftest.txt\") == \"ok\"\r\n" +
                "    delfile(\"a1_selftest.txt\")\r\n" +
                "    return v\r\n" +
                "end)\r\n" +
                "print(string.format(\"Result: %d passed, %d failed\", pass, fail))\r\n";

            AddTab("unc_selftest.lua", script, null);
        }

        private void InsertPreset_EnvInspector_Click(object sender, RoutedEventArgs e)
        {
            string script =
                "-- Project A1 Environment Inspector\r\n" +
                "print(\"Executor:\", identifyexecutor())\r\n" +
                "print(\"Identity:\", getthreadidentity())\r\n" +
                "local genvKeys = 0\r\n" +
                "for _ in pairs(getgenv()) do genvKeys += 1 end\r\n" +
                "print(\"getgenv keys:\", genvKeys)\r\n" +
                "if getrunningscripts then print(\"Running scripts:\", #getrunningscripts()) end\r\n" +
                "if getloadedmodules then print(\"Loaded modules:\", #getloadedmodules()) end\r\n" +
                "for _, f in ipairs(listfiles(\"\")) do\r\n" +
                "    print(\"workspace entry:\", f)\r\n" +
                "end\r\n";

            AddTab("env_inspector.lua", script, null);
        }

        private void InsertPreset_CryptoZstd_Click(object sender, RoutedEventArgs e)
        {
            string script =
                "-- Project A1 Crypto & Zstd Check\r\n" +
                "local payload = \"RobloxLuauExecutorBenchmark_\" .. crypt.generatebytes(8)\r\n" +
                "print(\"SHA256:\", crypt.hash(payload, \"sha256\"))\r\n" +
                "print(\"Key32:\", crypt.generatekey())\r\n" +
                "local comp = zstdcompress(string.rep(payload, 10))\r\n" +
                "print(\"Compressed bytes:\", #comp)\r\n" +
                "print(\"Decompressed match:\", zstddecompress(comp) == string.rep(payload, 10))\r\n";

            AddTab("crypto_zstd.lua", script, null);
        }

        private string GetSelectedInjectMode()
        {
            ComboBoxItem item = InjectModeCombo != null ? InjectModeCombo.SelectedItem as ComboBoxItem : null;
            if (item != null && item.Content != null)
            {
                return Convert.ToString(item.Content);
            }
            return "auto";
        }

        private void AutoAttachBtn_Click(object sender, RoutedEventArgs e)
        {
            _autoAttachEnabled = !_autoAttachEnabled;
            if (_autoAttachEnabled)
            {
                AutoAttachBtn.Content = "Auto-Attach: ON";
                AutoAttachBtn.Foreground = (Brush)FindResource("StatusOk");
                AutoAttachBtn.BorderBrush = (Brush)FindResource("StatusOk");
                _autoAttachTimer.Start();
                AppendConsole("INFO", "Auto-Attach enabled (polling every 2s).");
            }
            else
            {
                AutoAttachBtn.Content = "Auto-Attach: OFF";
                AutoAttachBtn.Foreground = (Brush)FindResource("TextPrimary");
                AutoAttachBtn.BorderBrush = (Brush)FindResource("BorderSubtle");
                _autoAttachTimer.Stop();
                AppendConsole("INFO", "Auto-Attach disabled.");
            }
        }

        private void AutoAttachTimer_Tick(object sender, EventArgs e)
        {
            if (!_autoAttachEnabled || _pipeBridge.IsPipeAvailable())
            {
                return;
            }

            Process[] procs = Process.GetProcessesByName("RobloxPlayerBeta");
            if (procs.Length == 0)
            {
                _lastAutoAttachPid = 0;
                return;
            }

            int pid = procs[0].Id;
            if (pid == _lastAutoAttachPid && (DateTime.UtcNow - _lastAttachAttemptUtc).TotalSeconds < 12)
            {
                return;
            }

            _lastAutoAttachPid = pid;
            _lastAttachAttemptUtc = DateTime.UtcNow;
            LaunchInjector(GetSelectedInjectMode());
        }

        private void AttachBtn_Click(object sender, RoutedEventArgs e)
        {
            if (_pipeBridge.IsPipeAvailable())
            {
                AppendConsole("INFO", "Already attached.");
                return;
            }

            LaunchInjector(GetSelectedInjectMode());
        }

        private async void LaunchInjector(string mode)
        {
            string injectorPath = _workspace.FindInjectorPath();
            if (string.IsNullOrEmpty(injectorPath))
            {
                AppendConsole("WARN", "A1.Injector.exe not built yet (Phase 2). Place it in bin\\ or next to ProjectA1.exe.");
                return;
            }

            if (!_workspace.IsRobloxRunning())
            {
                AppendConsole("WARN", "RobloxPlayerBeta.exe is not running.");
                return;
            }

            try
            {
                StatusDot.Fill = (Brush)FindResource("StatusWarn");
                StatusText.Text = "Attaching (" + mode + ")...";
                StatusText.Foreground = (Brush)FindResource("StatusWarn");

                ProcessStartInfo psi = new ProcessStartInfo
                {
                    FileName = injectorPath,
                    Arguments = "--mode " + mode,
                    WorkingDirectory = Path.GetDirectoryName(injectorPath),
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    CreateNoWindow = true
                };

                AppendConsole("INFO", "Launched injector (--mode " + mode + "): " + injectorPath);

                var outcome = await Task.Run(delegate
                {
                    using (Process proc = Process.Start(psi))
                    {
                        if (proc == null)
                        {
                            return Tuple.Create(-1, string.Empty, "Failed to start injector process.");
                        }
                        string stdout = proc.StandardOutput.ReadToEnd();
                        string stderr = proc.StandardError.ReadToEnd();
                        if (!proc.WaitForExit(15000))
                        {
                            try { proc.Kill(); } catch { }
                            return Tuple.Create(-2, stdout, "Injector timed out after 15s.");
                        }
                        return Tuple.Create(proc.ExitCode, stdout, stderr);
                    }
                });

                if (!string.IsNullOrWhiteSpace(outcome.Item2))
                {
                    AppendConsole("INFO", outcome.Item2.Trim());
                }
                if (!string.IsNullOrWhiteSpace(outcome.Item3))
                {
                    AppendConsole("ERROR", outcome.Item3.Trim());
                }

                if (outcome.Item1 != 0 && !_pipeBridge.IsPipeAvailable())
                {
                    StatusDot.Fill = (Brush)FindResource("StatusErr");
                    StatusText.Text = "Detached";
                    StatusText.Foreground = (Brush)FindResource("TextMuted");
                    AppendConsole("WARN", "Injector exited with code " + outcome.Item1 + ".");
                }
            }
            catch (Exception ex)
            {
                StatusDot.Fill = (Brush)FindResource("StatusErr");
                StatusText.Text = "Detached";
                StatusText.Foreground = (Brush)FindResource("TextMuted");
                AppendConsole("ERROR", "Failed to launch injector: " + ex.Message);
            }
        }

        private void McpBtn_Click(object sender, RoutedEventArgs e)
        {
            string mcpPath = Path.Combine(_workspace.BaseDir, "A1.MCP.exe");
            Dictionary<string, object> serverEntry = new Dictionary<string, object>
            {
                { "command", mcpPath },
                { "args", new string[0] }
            };
            Dictionary<string, object> rootCfg = new Dictionary<string, object>
            {
                {
                    "mcpServers", new Dictionary<string, object>
                    {
                        { "project-a1", serverEntry }
                    }
                }
            };
            string jsonCfg = _json.Serialize(rootCfg);

            try
            {
                Clipboard.SetText(jsonCfg);
                AppendConsole("INFO", "Copied MCP JSON config (mcpServers.project-a1) to clipboard.");
            }
            catch
            {
            }

            AppendConsole("INFO", "MCP Executable: " + mcpPath);
            AppendConsole("INFO", "Claude Code CLI: claude mcp add project-a1 -- \"" + mcpPath + "\"");
            AppendConsole("INFO", "OpenCode / Cursor / Antigravity JSON: " + jsonCfg);
        }

        private Task<T> RunOnUiAsync<T>(Func<T> func)
        {
            TaskCompletionSource<T> tcs = new TaskCompletionSource<T>();
            Dispatcher.BeginInvoke(new Action(delegate
            {
                try
                {
                    tcs.SetResult(func());
                }
                catch (Exception ex)
                {
                    tcs.SetException(ex);
                }
            }));
            return tcs.Task;
        }

        private List<Dictionary<string, object>> SnapshotLogs(string level, long sinceIndex, int limit, out long lastIndex)
        {
            List<Dictionary<string, object>> result = new List<Dictionary<string, object>>();
            lock (_consoleLock)
            {
                lastIndex = _totalLogCounter;
                IEnumerable<ConsoleLogEntry> q = _consoleEntries.Where(l => l.Index > sinceIndex);
                if (!string.IsNullOrEmpty(level) && !string.Equals(level, "ALL", StringComparison.OrdinalIgnoreCase))
                {
                    q = q.Where(l => string.Equals(l.Level, level, StringComparison.OrdinalIgnoreCase));
                }
                List<ConsoleLogEntry> list = q.ToList();
                if (limit > 0 && list.Count > limit)
                {
                    list = list.Skip(list.Count - limit).ToList();
                }
                foreach (ConsoleLogEntry item in list)
                {
                    result.Add(new Dictionary<string, object>
                    {
                        { "index", item.Index },
                        { "timestamp", item.Timestamp },
                        { "level", item.Level },
                        { "message", item.Message }
                    });
                }
            }
            return result;
        }

        private async Task<Dictionary<string, object>> HandleMcpRequestAsync(Dictionary<string, object> req)
        {
            string op = req.ContainsKey("op") ? Convert.ToString(req["op"]) : string.Empty;

            if (op == "status")
            {
                return await RunOnUiAsync(delegate
                {
                    int[] pids = Process.GetProcessesByName("RobloxPlayerBeta").Select(p => p.Id).ToArray();
                    string activeTitle = (_activeTabIndex >= 0 && _activeTabIndex < _tabs.Count)
                        ? _tabs[_activeTabIndex].Title
                        : string.Empty;
                    long logCount;
                    lock (_consoleLock) { logCount = _totalLogCounter; }

                    return new Dictionary<string, object>
                    {
                        { "ok", true },
                        { "uiRunning", true },
                        { "attached", _pipeBridge.IsPipeAvailable() },
                        { "robloxRunning", pids.Length > 0 },
                        { "robloxPids", pids },
                        { "autoAttach", _autoAttachEnabled },
                        { "injectMode", GetSelectedInjectMode() },
                        { "activeTab", activeTitle },
                        { "logCount", logCount },
                        { "baseDir", _workspace.BaseDir },
                        { "scriptsDir", _workspace.ScriptsDir },
                        { "autoExecDir", _workspace.AutoExecDir },
                        { "workspaceDir", _workspace.WorkspaceDir }
                    };
                });
            }

            if (op == "attach")
            {
                string mode = req.ContainsKey("mode") && req["mode"] != null
                    ? Convert.ToString(req["mode"])
                    : await RunOnUiAsync(delegate { return GetSelectedInjectMode(); });

                if (_pipeBridge.IsPipeAvailable())
                {
                    return new Dictionary<string, object>
                    {
                        { "ok", true },
                        { "attached", true },
                        { "message", "Already attached." }
                    };
                }

                await RunOnUiAsync(delegate
                {
                    LaunchInjector(mode);
                    return true;
                });

                for (int i = 0; i < 40; i++)
                {
                    if (_pipeBridge.IsPipeAvailable()) break;
                    await Task.Delay(125);
                }

                bool attached = _pipeBridge.IsPipeAvailable();
                return new Dictionary<string, object>
                {
                    { "ok", attached },
                    { "attached", attached },
                    { "mode", mode },
                    { "message", attached ? "Attached via ProjectA1 UI." : "Injector finished; pipe \\\\.\\pipe\\A1Executor not ready (check Output Console)." }
                };
            }

            if (op == "execute")
            {
                string code = req.ContainsKey("code") ? Convert.ToString(req["code"]) : string.Empty;
                int waitMs = req.ContainsKey("waitMs") && req["waitMs"] != null ? Convert.ToInt32(req["waitMs"]) : 800;
                waitMs = Math.Max(0, Math.Min(10000, waitMs));
                bool openInEditor = req.ContainsKey("openInEditor") && req["openInEditor"] != null && Convert.ToBoolean(req["openInEditor"]);
                string tabTitle = req.ContainsKey("tabTitle") && req["tabTitle"] != null ? Convert.ToString(req["tabTitle"]) : string.Empty;

                if (openInEditor)
                {
                    await RunOnUiAsync(delegate
                    {
                        AddTab(string.IsNullOrEmpty(tabTitle) ? "mcp_script.lua" : tabTitle, code, null);
                        return true;
                    });
                }

                if (!_pipeBridge.IsPipeAvailable())
                {
                    return new Dictionary<string, object>
                    {
                        { "ok", false },
                        { "attached", false },
                        { "error", "Not attached. Named pipe \\\\.\\pipe\\A1Executor is not active." }
                    };
                }

                long startSeq;
                lock (_consoleLock) { startSeq = _totalLogCounter; }

                bool ok = await _pipeBridge.SendScriptAsync(code);
                if (ok)
                {
                    await RunOnUiAsync(delegate
                    {
                        AppendConsole("INFO", "[MCP] Sent " + code.Length + " bytes to Roblox.");
                        return true;
                    });

                    int elapsed = 0;
                    int stableRounds = 0;
                    long prevSeq = startSeq;
                    while (elapsed < waitMs)
                    {
                        await Task.Delay(80);
                        elapsed += 80;
                        long curSeq;
                        lock (_consoleLock) { curSeq = _totalLogCounter; }
                        if (curSeq > prevSeq)
                        {
                            prevSeq = curSeq;
                            stableRounds = 0;
                        }
                        else if (curSeq > startSeq + 1)
                        {
                            stableRounds++;
                            if (stableRounds >= 2) break;
                        }
                    }
                }

                long endSeq;
                List<Dictionary<string, object>> logs = SnapshotLogs("ALL", startSeq, 200, out endSeq);
                return new Dictionary<string, object>
                {
                    { "ok", ok },
                    { "attached", true },
                    { "bytesSent", Encoding.UTF8.GetByteCount(code) },
                    { "lastLogIndex", endSeq },
                    { "logs", logs }
                };
            }

            if (op == "get_logs")
            {
                string level = req.ContainsKey("level") && req["level"] != null ? Convert.ToString(req["level"]) : "ALL";
                int limit = req.ContainsKey("limit") && req["limit"] != null ? Convert.ToInt32(req["limit"]) : 50;
                long sinceIndex = req.ContainsKey("sinceIndex") && req["sinceIndex"] != null ? Convert.ToInt64(req["sinceIndex"]) : -1;
                long endSeq;
                List<Dictionary<string, object>> logs = SnapshotLogs(level, sinceIndex, limit, out endSeq);
                return new Dictionary<string, object>
                {
                    { "ok", true },
                    { "lastLogIndex", endSeq },
                    { "logs", logs }
                };
            }

            if (op == "clear_logs")
            {
                await RunOnUiAsync(delegate
                {
                    lock (_consoleLock) { _consoleEntries.Clear(); }
                    ConsoleBox.Clear();
                    return true;
                });
                return new Dictionary<string, object> { { "ok", true } };
            }

            if (op == "get_editor")
            {
                TaskCompletionSource<Dictionary<string, object>> tcs = new TaskCompletionSource<Dictionary<string, object>>();
                Dispatcher.BeginInvoke(new Action(async delegate
                {
                    try
                    {
                        string content = await GetActiveEditorTextAsync();
                        string title = (_activeTabIndex >= 0 && _activeTabIndex < _tabs.Count) ? _tabs[_activeTabIndex].Title : string.Empty;
                        string fp = (_activeTabIndex >= 0 && _activeTabIndex < _tabs.Count) ? (_tabs[_activeTabIndex].FilePath ?? string.Empty) : string.Empty;
                        tcs.SetResult(new Dictionary<string, object>
                        {
                            { "ok", true },
                            { "title", title },
                            { "filePath", fp },
                            { "content", content }
                        });
                    }
                    catch (Exception ex)
                    {
                        tcs.SetResult(new Dictionary<string, object> { { "ok", false }, { "error", ex.Message } });
                    }
                }));
                return await tcs.Task;
            }

            if (op == "set_editor")
            {
                string code = req.ContainsKey("code") && req["code"] != null ? Convert.ToString(req["code"]) : string.Empty;
                string title = req.ContainsKey("title") && req["title"] != null ? Convert.ToString(req["title"]) : string.Empty;
                bool newTab = req.ContainsKey("newTab") && req["newTab"] != null && Convert.ToBoolean(req["newTab"]);

                return await RunOnUiAsync(delegate
                {
                    if (newTab || _activeTabIndex < 0 || _activeTabIndex >= _tabs.Count)
                    {
                        AddTab(string.IsNullOrEmpty(title) ? null : title, code, null);
                    }
                    else
                    {
                        if (!string.IsNullOrEmpty(title))
                        {
                            _tabs[_activeTabIndex].Title = title;
                            RenderTabs();
                        }
                        _tabs[_activeTabIndex].Content = code;
                        SyncTabToEditor();
                        SaveTabState();
                    }
                    return new Dictionary<string, object>
                    {
                        { "ok", true },
                        { "title", _tabs[_activeTabIndex].Title },
                        { "bytes", Encoding.UTF8.GetByteCount(code) }
                    };
                });
            }

            if (op == "refresh_scripts")
            {
                await RunOnUiAsync(delegate
                {
                    RefreshScriptsList();
                    return true;
                });
                return new Dictionary<string, object> { { "ok", true } };
            }

            return new Dictionary<string, object> { { "ok", false }, { "error", "Unknown op: " + op } };
        }
    }
}
