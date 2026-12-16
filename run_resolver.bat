@echo off
rem Sample resolver -- as is, no support.
rem Double-click this file. The first run sets everything up by itself (a few minutes, needs internet):
rem it installs Python if this PC has none, then everything else into the ".venv" folder next to this file.
rem Nothing else is installed on the PC, and nothing has to be done by hand.
rem
rem OPTIONS: what to turn on for every start. --auto-update is on by default; to turn it off, empty the line:
rem     set OPTIONS=
rem     set OPTIONS=--auto-update --update-hours 12
rem Anything typed after the file name is added too:  run_resolver.bat 9000
rem List every option:  run_resolver.bat --help
rem   --auto-update   keep yt-dlp current while this runs (this file also upgrades it at each start)
set OPTIONS=--auto-update
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" goto nov
".venv\Scripts\python.exe" -c "import sys" >nul 2>&1 && goto have
echo Repairing the setup (Python was changed or removed)...
rmdir /s /q ".venv"
:nov
call :findpy
if defined PYX goto mkvenv
echo.
echo Python 3.10 or newer was not found. Installing Python 3.12 (one time, about a minute)...
winget install -e --id Python.Python.3.12 --silent --accept-package-agreements --accept-source-agreements
call :findpy
if defined PYX goto mkvenv
echo.
echo Could not install Python automatically.
echo Please install Python 3.12 from https://www.python.org/downloads/ (tick "Add python.exe to PATH"),
echo then double-click this file again.
goto fail
:mkvenv
echo Setting up (first run only)...
%PYX% -m venv .venv
if errorlevel 1 goto fail
:have
echo Checking for updates (this can take up to a minute)...
".venv\Scripts\python.exe" -m pip install -q --disable-pip-version-check -U -r requirements.txt
if errorlevel 1 (
  echo.
  echo Setup failed. Check that this PC is online, then double-click this file again.
  echo If it keeps failing, delete the ".venv" folder here and try once more.
  goto fail
)
echo Starting...
".venv\Scripts\python.exe" reference_resolver.py %OPTIONS% %*
goto end
:findpy
set PYX=
for %%V in (3.13 3.12 3.11 3.10) do (
  if not defined PYX (
    py -%%V -c "import sys" >nul 2>&1 && set PYX=py -%%V
  )
)
if not defined PYX (
  for %%P in ("%LOCALAPPDATA%\Programs\Python\Python312\python.exe" "%LOCALAPPDATA%\Programs\Python\Python313\python.exe") do (
    if not defined PYX if exist %%P set PYX="%%~P"
  )
)
if not defined PYX (
  python -c "import sys;sys.exit(sys.version_info<(3,10))" >nul 2>&1 && set PYX=python
)
exit /b
:fail
echo.
:end
pause
