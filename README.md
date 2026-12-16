# Dvorak Shortcuts for 64-bit Windows

Type in US Dvorak while keeping Ctrl shortcuts like Ctrl+C and Ctrl+V
in their familiar QWERTY positions. The app automatically pauses remapping
when you switch to another keyboard layout.

Double-click DvorakShortcuts.exe as a regular user. The EXE runs on its
own using Windows' .NET Framework. No installation or startup entry is
needed. This local build is unsigned.

Select the standard United States-Dvorak keyboard with Win+Space.
The D icon in the notification area (possibly under the up arrow) is
teal when active and gray when paused or waiting for Dvorak. Hover over
it for status. The icon checks periodically. Each shortcut checks the
foreground window directly.

## Try it in an empty Notepad document

1. Press the physical C and V keys. You should see jk.
2. Select those letters with the mouse. Press physical Ctrl+C, then End
   and Ctrl+V. You should see jkjk. Physical Ctrl+Z should undo the paste.
3. Switch to a regular QWERTY layout. Check that the icon turns gray and
   ordinary typing and shortcuts still work.
4. Switch back. Double-click D to pause or resume. Right-click D for the
   optional left Alt mode or Exit. Settings reset on exit.

## Scope

Ctrl (including Ctrl+Shift) uses US QWERTY positions for letters and
punctuation. Left Alt and Ctrl+left Alt are opt-in. Right Alt, Windows
key combinations, keypad keys and injected input pass through. The
program checks for standard Windows Dvorak, excluding one-handed variants.
It does not change installed layouts, record typed text or use the network.

Input tools such as Keyman can run on top of the same Windows layout.
If Windows still reports Dvorak, pause manually when needed. Apps using
raw input, custom shortcuts or elevated privileges can behave differently.
Use Exit to stop, or end DvorakShortcuts.exe in Task Manager if necessary.

## Development

Run build.cmd in this folder to run the simulated event tests and compile
with the 64-bit .NET Framework C# compiler. DvorakShortcuts.exe --smoke-test
opens the tray interface without a keyboard hook and exits automatically.
Neither test simulates typing into other applications.
