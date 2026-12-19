@echo off
setlocal
cd /d "%~dp0"
set "action=%~1"
if not defined action set "action=play"
for %%A in (play editor test balance build) do if /i "%action%"=="%%A" goto start
echo Usage: windows.cmd [play^|editor^|test^|balance^|build]
exit /b 2

:start
for /f "usebackq tokens=1,2 delims==" %%A in ("tools\godot.cfg") do set "%%A=%%B"
set "release=%GODOT_VERSION%-stable"
set "base=https://github.com/godotengine/godot-builds/releases/download/%release%"
set "editor=.tools\Godot_v%release%_win64.exe"
set "godot=.tools\Godot_v%release%_win64_console.exe"
set "templates=.tools\editor_data\export_templates\%GODOT_VERSION%.stable"
if not exist .tools mkdir .tools
if not exist .tools\_sc_ type nul > .tools\_sc_
if not exist "%editor%" call :install_editor || exit /b 1
if not exist "%godot%" call :install_editor || exit /b 1
for %%D in (build test-results) do (
    if not exist %%D mkdir %%D
    if not exist %%D\.gdignore type nul > %%D\.gdignore
)
if /i "%action%"=="play" (
    start "" "%editor%" --path .
    exit /b
)
if /i "%action%"=="editor" (
    start "" "%editor%" --path . --editor
    exit /b
)

"%godot%" --headless --path . --import || exit /b 1
if /i "%action%"=="balance" (
    "%godot%" --headless --path . --script tests/balance.gd -- --variants --probes --first=2500 --runs=512
    exit /b
)
"%godot%" --headless --path . --script tests/lease_test.gd || exit /b 1
"%godot%" --headless --path . --script tests/scene.gd -- --test || exit /b 1
"%godot%" --headless --path . --script tests/scene.gd -- --test --english || exit /b 1
if /i "%action%"=="test" exit /b 0

if not exist "%templates%\windows_release_x86_64.exe" call :install_template || exit /b 1
"%godot%" --headless --path . --export-release Windows || exit /b 1
"%godot%" --headless --path . --script tools/notices.gd || exit /b 1
copy /Y docs\PLAYTEST.txt build\PLAYTEST.txt >nul || exit /b 1
tar.exe -a -cf build\AC-Fighting-Windows.zip -C build AC-Fighting.exe NOTICE.txt PLAYTEST.txt || exit /b 1
echo Ready: build\AC-Fighting-Windows.zip
exit /b 0

:install_editor
call :download win64.exe.zip %WIN_SHA512% .tools\godot-win64.zip || exit /b 1
tar.exe -xf .tools\godot-win64.zip -C .tools || exit /b 1
exit /b 0

:install_template
if not exist "%templates%" mkdir "%templates%"
call :download export_templates.tpz %TEMPLATES_SHA512% .tools\templates.tpz || exit /b 1
tar.exe -xf .tools\templates.tpz -C "%templates%" --strip-components 1 templates/windows_release_x86_64.exe templates/version.txt || exit /b 1
del .tools\templates.tpz
exit /b 0

:download
curl.exe -fL --retry 2 "%base%/Godot_v%release%_%~1" -o "%~3.part" || exit /b 1
powershell.exe -NoProfile -Command "if ((Get-FileHash -LiteralPath '%~3.part' -Algorithm SHA512 -ErrorAction Stop).Hash -ne '%~2') { throw 'Godot checksum mismatch' }" || exit /b 1
move /y "%~3.part" "%~3" >nul
exit /b
