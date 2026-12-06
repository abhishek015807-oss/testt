using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;

namespace A1.UI.Services
{
    public sealed class ScriptEntry
    {
        public string Name { get; set; }
        public string FullPath { get; set; }
        public bool IsAutoExec { get; set; }

        public override string ToString()
        {
            return IsAutoExec ? "[autoexec] " + Name : Name;
        }
    }

    public sealed class WorkspaceService
    {
        public string BaseDir { get; private set; }
        public string ScriptsDir { get; private set; }
        public string AutoExecDir { get; private set; }
        public string WorkspaceDir { get; private set; }
        public string BinDir { get; private set; }
        public string TabStateFile { get; private set; }

        public WorkspaceService()
        {
            BaseDir = AppDomain.CurrentDomain.BaseDirectory;
            ScriptsDir = Path.Combine(BaseDir, "scripts");
            AutoExecDir = Path.Combine(BaseDir, "autoexec");
            WorkspaceDir = Path.Combine(BaseDir, "workspace");
            BinDir = Path.Combine(BaseDir, "bin");
            TabStateFile = Path.Combine(WorkspaceDir, ".a1_tabs.json");
            EnsureDirectories();
        }

        public void EnsureDirectories()
        {
            Directory.CreateDirectory(ScriptsDir);
            Directory.CreateDirectory(AutoExecDir);
            Directory.CreateDirectory(WorkspaceDir);
            Directory.CreateDirectory(BinDir);

            string samplePath = Path.Combine(ScriptsDir, "hello_a1.lua");
            if (!File.Exists(samplePath))
            {
                File.WriteAllText(samplePath,
                    "-- Project A1 Test Script\r\n" +
                    "print(\"Hello from Project A1!\")\r\n" +
                    "if identifyexecutor then\r\n" +
                    "    print(\"Executor:\", identifyexecutor())\r\n" +
                    "end\r\n");
            }
        }

        public List<ScriptEntry> GetScripts()
        {
            EnsureDirectories();
            List<ScriptEntry> items = new List<ScriptEntry>();
            string[] exts = new string[] { ".lua", ".luau", ".txt" };

            if (Directory.Exists(ScriptsDir))
            {
                foreach (string file in Directory.GetFiles(ScriptsDir).OrderBy(f => f))
                {
                    if (exts.Contains(Path.GetExtension(file).ToLowerInvariant()))
                    {
                        items.Add(new ScriptEntry
                        {
                            Name = Path.GetFileName(file),
                            FullPath = file,
                            IsAutoExec = false
                        });
                    }
                }
            }

            if (Directory.Exists(AutoExecDir))
            {
                foreach (string file in Directory.GetFiles(AutoExecDir).OrderBy(f => f))
                {
                    if (exts.Contains(Path.GetExtension(file).ToLowerInvariant()))
                    {
                        items.Add(new ScriptEntry
                        {
                            Name = Path.GetFileName(file),
                            FullPath = file,
                            IsAutoExec = true
                        });
                    }
                }
            }

            return items;
        }

        public string ToggleAutoExec(ScriptEntry entry)
        {
            if (entry == null || string.IsNullOrEmpty(entry.FullPath) || !File.Exists(entry.FullPath))
            {
                return null;
            }

            string targetDir = entry.IsAutoExec ? ScriptsDir : AutoExecDir;
            string destPath = Path.Combine(targetDir, entry.Name);
            if (File.Exists(destPath))
            {
                File.Delete(destPath);
            }
            File.Move(entry.FullPath, destPath);
            return destPath;
        }

        public bool DeleteScript(ScriptEntry entry)
        {
            if (entry == null || string.IsNullOrEmpty(entry.FullPath) || !File.Exists(entry.FullPath))
            {
                return false;
            }
            File.Delete(entry.FullPath);
            return true;
        }

        public string FindInjectorPath()
        {
            string[] candidates = new string[]
            {
                Path.Combine(BaseDir, "A1.Injector.exe"),
                Path.Combine(BinDir, "A1.Injector.exe")
            };

            foreach (string path in candidates)
            {
                if (File.Exists(path))
                {
                    return path;
                }
            }
            return null;
        }

        public bool IsRobloxRunning()
        {
            return Process.GetProcessesByName("RobloxPlayerBeta").Length > 0;
        }
    }
}
