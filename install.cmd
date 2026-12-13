@echo off
rem ---------------------------------------------------------------------------------------------
rem  sdd-one installer for GitHub Copilot on Windows - cmd.exe only (no PowerShell, no bash).
rem
rem  Installs the skills + agents for the Copilot IDE plugins (IntelliJ, ...) as plain files:
rem    project            <current dir>\.github\skills\sdd-one-*  + .github\agents\sdd-one-*.agent.md
rem    --global (usual)   %USERPROFILE%\.copilot\skills\sdd-one-* + .copilot\agents\sdd-one-*.agent.md
rem  One folder per skill, folder name = skill name (VS Code, Visual Studio and IntelliJ require it).
rem
rem  Usage:  install.cmd [--global] [--prefix DIR] [--ref vX.Y.Z] [--src DIR] [--uninstall]
rem    --global     install for the user, for every project (default: the current directory)
rem    --prefix DIR install under DIR\.github (overrides --global and the current directory)
rem    --ref TAG    release tag to download (default: the latest release)
rem    --src DIR    install from a local bundle directory (skills\ + agents\) instead of downloading
rem    --uninstall  remove a previous install and exit
rem
rem  Needs only what Windows 10 (1803+) and 11 ship: curl.exe and tar.exe in System32, xcopy.
rem  The bundle (sdd-one-copilot.zip) is built by scripts/build_copilot_bundle.sh and attached
rem  to each GitHub release; it is exactly what `install.sh copilot` lays out on macOS / Linux.
rem ---------------------------------------------------------------------------------------------
setlocal EnableExtensions DisableDelayedExpansion

set "REPO=ansimov-work/sdd-one"
set "REF="
set "SRC="
set "PREFIX="
set "GLOBAL=0"
set "UNINSTALL=0"
set "TMPD="

:parse
if "%~1"=="" goto parsed
if /i "%~1"=="copilot" goto a_skip
if /i "%~1"=="--tool" goto a_tool
if /i "%~1"=="--global" goto a_global
if /i "%~1"=="--prefix" goto a_prefix
if /i "%~1"=="--ref" goto a_ref
if /i "%~1"=="--src" goto a_src
if /i "%~1"=="--uninstall" goto a_uninstall
if /i "%~1"=="-h" goto usage
if /i "%~1"=="--help" goto usage
if /i "%~1"=="/?" goto usage
echo error: unknown argument: %~1 1>&2
goto usage_err

:a_skip
shift
goto parse
:a_tool
if /i not "%~2"=="copilot" echo error: --tool must be copilot 1>&2
if /i not "%~2"=="copilot" goto usage_err
shift
shift
goto parse
:a_global
set "GLOBAL=1"
shift
goto parse
:a_uninstall
set "UNINSTALL=1"
shift
goto parse
:a_prefix
if "%~2"=="" echo error: --prefix needs a directory 1>&2
if "%~2"=="" goto usage_err
set "PREFIX=%~2"
shift
shift
goto parse
:a_ref
if "%~2"=="" echo error: --ref needs a release tag 1>&2
if "%~2"=="" goto usage_err
set "REF=%~2"
shift
shift
goto parse
:a_src
if "%~2"=="" echo error: --src needs a directory 1>&2
if "%~2"=="" goto usage_err
set "SRC=%~2"
shift
shift
goto parse

:usage
echo Usage: install.cmd [--global] [--prefix DIR] [--ref vX.Y.Z] [--src DIR] [--uninstall]
echo   Installs the sdd-one skills and agents for GitHub Copilot ^(IDE plugins^) as plain files.
echo   default: .github\ in the current directory;  --global: %%USERPROFILE%%\.copilot
exit /b 0
:usage_err
echo Usage: install.cmd [--global] [--prefix DIR] [--ref vX.Y.Z] [--src DIR] [--uninstall] 1>&2
exit /b 2

:parsed
rem --- where it goes: <root>\skills + <root>\agents (same layout in both scopes) ---------------
if defined PREFIX goto root_prefix
if "%GLOBAL%"=="1" goto root_global
set "ROOT=%CD%\.github"
goto root_done
:root_global
set "ROOT=%USERPROFILE%\.copilot"
goto root_done
:root_prefix
set "ROOT=%PREFIX%\.github"
:root_done

rem --- clean first: also the uninstall path. Only paths this script owns (sdd-one prefix) ------
call :remove_install
if "%UNINSTALL%"=="1" goto uninstalled

rem --- resolve the bundle -----------------------------------------------------------------------
if defined SRC goto have_src
set "CURL=%SystemRoot%\System32\curl.exe"
set "TAR=%SystemRoot%\System32\tar.exe"
if not exist "%CURL%" echo error: curl.exe not found in System32 ^(needs Windows 10 1803 or newer^) 1>&2
if not exist "%CURL%" goto fail
if not exist "%TAR%" echo error: tar.exe not found in System32 ^(needs Windows 10 1803 or newer^) 1>&2
if not exist "%TAR%" goto fail
set "TMPD=%TEMP%\sdd-one-copilot-%RANDOM%%RANDOM%"
mkdir "%TMPD%\x"
if errorlevel 1 goto fail

rem SDD_ONE_BUNDLE_URL overrides the location (used by CI to test the download path with file://)
if defined SDD_ONE_BUNDLE_URL goto url_env
if defined REF goto url_ref
set "URL=https://github.com/%REPO%/releases/latest/download/sdd-one-copilot.zip"
goto url_done
:url_env
set "URL=%SDD_ONE_BUNDLE_URL%"
goto url_done
:url_ref
set "URL=https://github.com/%REPO%/releases/download/%REF%/sdd-one-copilot.zip"
:url_done
echo downloading %URL% ...
"%CURL%" -fsSL -o "%TMPD%\bundle.zip" "%URL%"
if errorlevel 1 echo error: download failed - check the release exists ^(--ref vX.Y.Z^) and your network or proxy 1>&2
if errorlevel 1 goto fail
"%TAR%" -xf "%TMPD%\bundle.zip" -C "%TMPD%\x"
if errorlevel 1 echo error: could not unpack the bundle 1>&2
if errorlevel 1 goto fail
set "BUNDLE=%TMPD%\x"
goto have_bundle

:have_src
set "BUNDLE=%SRC%"
:have_bundle
if not exist "%BUNDLE%\skills\sdd-one-specify\SKILL.md" echo error: %BUNDLE% does not look like the sdd-one Copilot bundle ^(skills\sdd-one-specify\SKILL.md missing^) 1>&2
if not exist "%BUNDLE%\skills\sdd-one-specify\SKILL.md" goto fail

rem --- copy -------------------------------------------------------------------------------------
if not exist "%ROOT%\skills" mkdir "%ROOT%\skills"
if not exist "%ROOT%\agents" mkdir "%ROOT%\agents"
xcopy "%BUNDLE%\skills" "%ROOT%\skills" /E /I /Y /Q >nul
if errorlevel 1 echo error: copying the skills failed 1>&2
if errorlevel 1 goto fail
xcopy "%BUNDLE%\agents\sdd-one-*.agent.md" "%ROOT%\agents\" /Y /Q >nul
if errorlevel 1 echo error: copying the agents failed 1>&2
if errorlevel 1 goto fail

set /a N_SKILLS=0
for /d %%D in ("%ROOT%\skills\sdd-one-*") do if exist "%%D\SKILL.md" set /a N_SKILLS+=1
set /a N_AGENTS=0
for %%F in ("%ROOT%\agents\sdd-one-*.agent.md") do set /a N_AGENTS+=1

call :cleanup_tmp
echo.
echo installed sdd-one ^(copilot^):
echo   skills  -^> %ROOT%\skills\sdd-one-*  ^(%N_SKILLS% skills, one folder each^)
echo   agents  -^> %ROOT%\agents  ^(%N_AGENTS% agents, sdd-one-* prefixed^)
echo   invoke  -^> type /sdd-one-... in Copilot chat, e.g. /sdd-one-specify ^<slug^>  ^(fresh context: a new chat^)
echo   restart -^> restart the IDE ^(or open a new Copilot chat^) so it re-reads the skills
echo   remove  -^> install.cmd --uninstall ^(re-running install is also safe: it cleans first^)
exit /b 0

:uninstalled
echo uninstalled sdd-one from %ROOT% ^(copilot^)
exit /b 0

:fail
rem a partial install must not stay behind
call :remove_install
call :cleanup_tmp
exit /b 1

:remove_install
rem the older nested layout (skills\sdd-one) and every folder this script owns (all named sdd-one-*)
if exist "%ROOT%\skills\sdd-one" rmdir /s /q "%ROOT%\skills\sdd-one"
for /d %%D in ("%ROOT%\skills\sdd-one-*") do rmdir /s /q "%%D"
if exist "%ROOT%\agents\sdd-one-*.agent.md" del /q "%ROOT%\agents\sdd-one-*.agent.md"
exit /b 0

:cleanup_tmp
if defined TMPD if exist "%TMPD%" rmdir /s /q "%TMPD%"
exit /b 0
