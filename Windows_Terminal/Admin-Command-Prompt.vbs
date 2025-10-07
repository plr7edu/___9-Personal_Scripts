Set Shell = CreateObject("Shell.Application")
Shell.ShellExecute "wt.exe", "-p ""Command Prompt""", "", "runas", 1
