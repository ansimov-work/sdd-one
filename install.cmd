@echo off
rem ---------------------------------------------------------------------------------------------
rem  sdd-one installer for GitHub Copilot on Windows - cmd.exe only (no PowerShell, no bash).
rem
rem  Installs the skills + agents for the Copilot IDE plugins (IntelliJ, ...) as plain files:
rem    project            <current dir>\.github\skills\sdd-one-*  + .github\agents\sdd-one-*.agent.md
rem    --global (usual)   %USERPROFILE%\.copilot\skills\sdd-one-* + .copilot\agents\sdd-one-*.agent.md
rem  One folder per skill, folder name = skill name (VS Code, Visual Studio and IntelliJ require it).
rem  The installed files are named in <root>\sdd-one-install.txt (the same format as install.sh writes).
rem  Update and --uninstall delete only those files, and a foreign file is never overwritten.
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
set "COPYING=0"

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

for %%I in ("%ROOT%") do set "ROOT=%%~fI"
set "LIST=%ROOT%\sdd-one-install.txt"

set "TMPD=%TEMP%\sdd-one-copilot-%RANDOM%%RANDOM%"
mkdir "%TMPD%\x"
if errorlevel 1 exit /b 1

rem --- what is installed now --------------------------------------------------------------------
rem old.txt: the files we own, one relative path per line (skills/... or agents/...).
rem LEGACY=1: an install from before the list existed - removed once by its old name prefix. That
rem prefix stays the literal sdd-one- even if ours changes: a shorter one would match foreign files.
type nul >"%TMPD%\old.txt"
type nul >"%TMPD%\new.txt"
set "LEGACY=0"
if exist "%LIST%" goto read_list
if exist "%ROOT%\skills\sdd-one\skills\" set "LEGACY=1"
if exist "%ROOT%\skills\sdd-one-specify\SKILL.md" set "LEGACY=1"
if exist "%ROOT%\agents\sdd-one-reviewer.agent.md" set "LEGACY=1"
goto list_done
:read_list
for /f "usebackq eol=# delims=" %%L in ("%LIST%") do (
  set "L=%%L"
  call :old_entry
)
:list_done
if "%UNINSTALL%"=="1" goto uninstall

rem --- resolve the bundle -----------------------------------------------------------------------
if defined SRC goto have_src
set "CURL=%SystemRoot%\System32\curl.exe"
set "TAR=%SystemRoot%\System32\tar.exe"
if not exist "%CURL%" echo error: curl.exe not found in System32 ^(needs Windows 10 1803 or newer^) 1>&2
if not exist "%CURL%" goto fail
if not exist "%TAR%" echo error: tar.exe not found in System32 ^(needs Windows 10 1803 or newer^) 1>&2
if not exist "%TAR%" goto fail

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

rem --- what will be installed --------------------------------------------------------------------
rem xcopy /L only lists: relative paths (skills\...\file) and a localised count line, which is skipped
pushd "%BUNDLE%"
if errorlevel 1 goto fail
xcopy skills "%TMPD%\none" /L /S /I /Y >"%TMPD%\raw.txt"
popd
for /f "usebackq delims=" %%F in ("%TMPD%\raw.txt") do call :new_entry "%%F"
for %%F in ("%BUNDLE%\agents\sdd-one-*.agent.md") do call :new_entry "agents\%%~nxF"
findstr /x /l /c:"skills/sdd-one-specify/SKILL.md" "%TMPD%\new.txt" >nul
if errorlevel 1 echo error: could not list the files of the bundle 1>&2
if errorlevel 1 goto fail

rem every file we are about to write must be free or ours - checked before the first change
if "%LEGACY%"=="1" goto no_clash
set "CLASH=0"
for /f "usebackq delims=" %%F in ("%TMPD%\new.txt") do call :check_free "%%F"
if "%CLASH%"=="1" echo Nothing was changed. Move or delete these files, then run the installer again. 1>&2
if "%CLASH%"=="1" goto fail
:no_clash

rem --- copy -------------------------------------------------------------------------------------
if "%LEGACY%"=="1" call :remove_legacy
if not exist "%ROOT%" mkdir "%ROOT%"
set "COPYING=1"
rem the list names old and new files until the copy is complete: an interrupted run stays removable
call :write_list "%TMPD%\old.txt" "%TMPD%\new.txt"
if errorlevel 1 echo error: cannot write %LIST% 1>&2
if errorlevel 1 goto fail
if not exist "%ROOT%\skills" mkdir "%ROOT%\skills"
if not exist "%ROOT%\agents" mkdir "%ROOT%\agents"
xcopy "%BUNDLE%\skills" "%ROOT%\skills" /S /I /Y /R /Q >nul
if errorlevel 1 echo error: copying the skills failed 1>&2
if errorlevel 1 goto fail
xcopy "%BUNDLE%\agents\sdd-one-*.agent.md" "%ROOT%\agents\" /Y /R /Q >nul
if errorlevel 1 echo error: copying the agents failed 1>&2
if errorlevel 1 goto fail

rem files of the previous version that the new one no longer has
for /f "usebackq delims=" %%F in ("%TMPD%\old.txt") do call :drop_old "%%F"
call :write_list "%TMPD%\new.txt"
if errorlevel 1 echo error: cannot write %LIST% 1>&2
if errorlevel 1 goto fail
set "COPYING=0"

rem counted in the bundle: the target can hold foreign files with similar names
set /a N_SKILLS=0
for /d %%D in ("%BUNDLE%\skills\sdd-one-*") do if exist "%%D\SKILL.md" set /a N_SKILLS+=1
set /a N_AGENTS=0
for %%F in ("%BUNDLE%\agents\sdd-one-*.agent.md") do set /a N_AGENTS+=1

call :cleanup_tmp
echo.
echo installed sdd-one ^(copilot^):
echo   skills  -^> %ROOT%\skills\sdd-one-*  ^(%N_SKILLS% skills, one folder each^)
echo   agents  -^> %ROOT%\agents  ^(%N_AGENTS% agents, sdd-one-* prefixed^)
echo   invoke  -^> type /sdd-one-... in Copilot chat, e.g. /sdd-one-specify ^<slug^>  ^(fresh context: a new chat^)
echo   restart -^> restart the IDE ^(or open a new Copilot chat^) so it re-reads the skills
echo   files   -^> %LIST%  ^(keep it: update and uninstall need it^)
echo   remove  -^> install.cmd --uninstall ^(re-running install is also safe: it replaces its own files only^)
exit /b 0

:uninstall
if exist "%LIST%" goto uninstall_list
if "%LEGACY%"=="1" goto uninstall_legacy
call :cleanup_tmp
echo no sdd-one install found in %ROOT% ^(copilot^)
exit /b 0
:uninstall_list
for /f "usebackq delims=" %%F in ("%TMPD%\old.txt") do call :remove_file "%%F"
del /f /q "%LIST%"
goto uninstalled
:uninstall_legacy
call :remove_legacy
:uninstalled
call :cleanup_tmp
echo uninstalled sdd-one from %ROOT% ^(copilot^)
exit /b 0

:fail
rem Before COPYING=1 nothing was changed. After it: a first install is taken back, an update is kept.
if not "%COPYING%"=="1" goto fail_end
for %%S in ("%TMPD%\old.txt") do if %%~zS GTR 0 goto fail_update
for /f "usebackq delims=" %%F in ("%TMPD%\new.txt") do call :remove_file "%%F"
if exist "%LIST%" del /f /q "%LIST%"
goto fail_end
:fail_update
echo warning: the update stopped half-way - re-run it, or remove everything with --uninstall 1>&2
:fail_end
call :cleanup_tmp
exit /b 1

rem --- subroutines ------------------------------------------------------------------------------

:old_entry
rem Checks one line of the list, in %%L%%. The list is a text file that can come with a cloned repo, so
rem it is not trusted: only plain paths inside skills\ and agents\ count. The line is read with
rem delayed expansion only, so special characters in it can never run as a command.
setlocal EnableDelayedExpansion
set "BAD="
for /f "delims=abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._/-" %%C in ("!L!") do set "BAD=1"
if not "!L:/.=!"=="!L!" set "BAD=1"
if not "!L:..=!"=="!L!" set "BAD=1"
if not "!L:~0,7!"=="skills/" if not "!L:~0,7!"=="agents/" set "BAD=1"
if defined BAD endlocal & exit /b 0
endlocal
>>"%TMPD%\old.txt" echo %L%
exit /b 0

:new_entry
set "E=%~1"
if /i not "%E:~0,7%"=="skills\" if /i not "%E:~0,7%"=="agents\" exit /b 0
>>"%TMPD%\new.txt" echo %E:\=/%
exit /b 0

:check_free
set "E=%~1"
if not exist "%ROOT%\%E:/=\%" exit /b 0
findstr /x /i /l /c:"%E%" "%TMPD%\old.txt" >nul
if not errorlevel 1 exit /b 0
echo error: this exists already and the installer did not create it: %ROOT%\%E:/=\% 1>&2
set "CLASH=1"
exit /b 0

:drop_old
findstr /x /i /l /c:"%~1" "%TMPD%\new.txt" >nul
if errorlevel 1 call :remove_file "%~1"
exit /b 0

:remove_file
rem deletes one file of ours, then the folders that became empty (never skills\ or agents\ itself)
set "E=%~1"
set "F=%ROOT%\%E:/=\%"
if exist "%F%\" exit /b 0
if exist "%F%" del /f /q "%F%"
:remove_parent
for %%I in ("%F%") do set "F=%%~dpI"
set "F=%F:~0,-1%"
if /i "%F%"=="%ROOT%\skills" exit /b 0
if /i "%F%"=="%ROOT%\agents" exit /b 0
if /i "%F%"=="%ROOT%" exit /b 0
if not exist "%F%\" goto remove_parent
rmdir "%F%" 2>nul
if exist "%F%\" exit /b 0
goto remove_parent

:remove_legacy
if exist "%ROOT%\skills\sdd-one" rmdir /s /q "%ROOT%\skills\sdd-one"
for /d %%D in ("%ROOT%\skills\sdd-one-*") do rmdir /s /q "%%D"
if exist "%ROOT%\agents\sdd-one-*.agent.md" del /q "%ROOT%\agents\sdd-one-*.agent.md"
exit /b 0

:write_list
rem %%1 and the optional %%2 are files with one path per line
if exist "%LIST%" del /f /q "%LIST%"
>"%LIST%" echo # Files installed by sdd-one (copilot). Update and uninstall delete only these. Do not edit.
if not exist "%LIST%" exit /b 1
type "%~1" >>"%LIST%"
if not "%~2"=="" type "%~2" >>"%LIST%"
exit /b 0

:cleanup_tmp
echo.
echo installed sdd-one ^(copilot^):
echo   skills  -^> %ROOT%\skills\sdd-one-*  ^(%N_SKILLS% skills, one folder each^)
echo   agents  -^> %ROOT%\agents  ^(%N_AGENTS% agents, sdd-one-* prefixed^)
echo   invoke  -^> type /sdd-one-... in Copilot chat, e.g. /sdd-one-specify ^<slug^>  ^(fresh context: a new chat^)
echo   restart -^> restart the IDE ^(or open a new Copilot chat^) so it re-reads the skills
echo   files   -^> %LIST%  ^(keep it: update and uninstall need it^)
echo   remove  -^> install.cmd --uninstall ^(re-running install is also safe: it replaces its own files only^)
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
