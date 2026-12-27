param([Parameter(Mandatory)][string]$Exe)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System; using System.Text; using System.Runtime.InteropServices;
public static class Con {
  [DllImport("kernel32")] static extern bool FreeConsole();
  [DllImport("kernel32")] static extern bool AttachConsole(uint pid);
  [DllImport("kernel32", CharSet=CharSet.Unicode, SetLastError=true)] static extern IntPtr CreateFile(string n, uint a, uint s, IntPtr p, uint c, uint f, IntPtr t);
  [DllImport("kernel32", CharSet=CharSet.Unicode)] static extern bool ReadConsoleOutputCharacter(IntPtr h, StringBuilder b, uint n, uint at, out uint got);
  [StructLayout(LayoutKind.Explicit)] struct Rec { [FieldOffset(0)] public ushort type; [FieldOffset(4)] public int down; [FieldOffset(8)] public ushort rep; [FieldOffset(10)] public ushort vk; [FieldOffset(12)] public ushort sc; [FieldOffset(14)] public ushort ch; [FieldOffset(16)] public uint state; }
  [DllImport("kernel32")] static extern bool WriteConsoleInputW(IntPtr h, Rec[] r, uint n, out uint done);
  public static string Look(uint pid, bool enter) {
    FreeConsole(); if (!AttachConsole(pid)) return "NO CONSOLE";
    try { uint n; var o = CreateFile("CONOUT$", 0xC0000000, 3, IntPtr.Zero, 3, 0, IntPtr.Zero); var b = new StringBuilder(6000); ReadConsoleOutputCharacter(o, b, 5900, 0, out n);
      if (enter) { var i = CreateFile("CONIN$", 0xC0000000, 3, IntPtr.Zero, 3, 0, IntPtr.Zero); var r = new Rec[2]; r[0].type = 1; r[0].down = 1; r[0].rep = 1; r[0].vk = 13; r[0].ch = 13; r[1] = r[0]; r[1].down = 0; WriteConsoleInputW(i, r, 2, out n); }
      return b.ToString(); } finally { FreeConsole(); } }
}
'@
$fail = @()
function Note($ok, $what) { "$(if ($ok) {'ok  '} else {'FAIL'}) $what"; if (-not $ok) { $script:fail += $what; "::error::$what" } }
# From a shell: help as before, and it ends.
$t = [Diagnostics.Stopwatch]::StartNew(); $out = & $Exe; $code = $LASTEXITCODE
Note ($code -eq 0 -and $t.Elapsed.TotalSeconds -lt 10 -and ($out -join "`n") -match 'COMMAND \[OPTIONS\]') "from a shell: exit $code after $($t.Elapsed.TotalSeconds) s, prints the help"
cmd /c "`"$Exe`" < nul > out.txt 2>&1"; Note ($LASTEXITCODE -eq 0 -and (Get-Content out.txt -Raw) -notmatch 'Press Enter') 'redirected: ends, no note'
# Hidden window: must not wait.
$i = New-Object Diagnostics.ProcessStartInfo $Exe; $i.UseShellExecute = $false; $i.CreateNoWindow = $true
$p = [Diagnostics.Process]::Start($i); $done = $p.WaitForExit(10000); Note $done 'CREATE_NO_WINDOW: ends by itself'; if (-not $done) { $p.Kill() }
# A console of its own, as a double-click gives.
$p = Start-Process $Exe -PassThru; Start-Sleep 4; $alive = -not $p.HasExited
$text = if ($alive) { [Con]::Look($p.Id, $true) } else { 'gone' }
$closed = $p.WaitForExit(8000); if (-not $closed) { $p.Kill() }
Note $alive 'own console: still open after 4 s'
Note ($text -match 'Press Enter to close') "own console: shows the note"
Note ($alive -and $closed) 'own console: closes after Enter'
if ($fail.Count) { ($text -replace '\s{2,}', ' ').Trim(); exit 1 }
