; NSIS hooks for the Termany installer (Windows).
;
; The bundled PTY server (resources\server\node.exe) deliberately outlives the
; app window so terminal sessions survive a quit/reopen. A force-kill, a crash
; or a logoff skips the app's own cleanup, leaving that server alive and holding
; an exclusive lock on node.exe. The installer then fails with
;   "Error opening file for writing ... resources\server\node.exe"
; and both offered actions make things worse: Retry can never succeed, and
; Ignore leaves a mismatched app.exe next to the old node.exe.
;
; Kill that server before any file is copied. The process match mirrors
; `is_termany_server_command` in src/lib.rs: the command line must carry both
; `server.cjs` and a `Termany` path segment, so an unrelated node.exe (or a
; different app's server) is never touched.
;
; The PowerShell is passed with -EncodedCommand (base64 of UTF-16LE) so no
; quoting has to survive NSIS string parsing.

!macro NSIS_HOOK_PREINSTALL
  DetailPrint "Stopping any running Termany background server..."
  nsExec::ExecToLog 'powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -EncodedCommand RwBlAHQALQBDAGkAbQBJAG4AcwB0AGEAbgBjAGUAIAAtAFEAdQBlAHIAeQAgACIAUwBFAEwARQBDAFQAIABQAHIAbwBjAGUAcwBzAEkAZAAgAEYAUgBPAE0AIABXAGkAbgAzADIAXwBQAHIAbwBjAGUAcwBzACAAVwBIAEUAUgBFACAATgBhAG0AZQA9ACcAbgBvAGQAZQAuAGUAeABlACcAIABBAE4ARAAgAEMAbwBtAG0AYQBuAGQATABpAG4AZQAgAEwASQBLAEUAIAAnACUAcwBlAHIAdgBlAHIALgBjAGoAcwAlACcAIABBAE4ARAAgAEMAbwBtAG0AYQBuAGQATABpAG4AZQAgAEwASQBLAEUAIAAnACUAVABlAHIAbQBhAG4AeQAlACcAIgAgAHwAIABJAG4AdgBvAGsAZQAtAEMAaQBtAE0AZQB0AGgAbwBkACAALQBNAGUAdABoAG8AZABOAGEAbQBlACAAVABlAHIAbQBpAG4AYQB0AGUAIAB8ACAATwB1AHQALQBOAHUAbABsAA=='
  Pop $0
  ; Give the OS a moment to release the file handle before the copy starts.
  Sleep 500
!macroend
