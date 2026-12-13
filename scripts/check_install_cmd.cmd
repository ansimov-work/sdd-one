@echo off
rem CI + local check for install.cmd (Windows, cmd.exe only - no PowerShell, no bash).
rem Usage: scripts\check_install_cmd.cmd <path-to-sdd-one-copilot.zip>
rem The zip is built on Linux/macOS by scripts/build_copilot_bundle.sh.
setlocal EnableExtensions DisableDelayedExpansion

if "%~1"=="" echo usage: check_install_cmd.cmd ^<sdd-one-copilot.zip^> 1>&2
if "%~1"=="" exit /b 2
set "ZIP=%~f1"
set "INSTALL=%~dp0..\install.cmd"
set "WORK=%TEMP%\sdd-one-cmd-check-%RANDOM%%RANDOM%"
mkdir "%WORK%\bundle" || exit /b 1
mkdir "%WORK%\proj" || exit /b 1
set "P=%WORK%\proj\.github"

"%SystemRoot%\System32\tar.exe" -xf "%ZIP%" -C "%WORK%\bundle" || goto fail
set /a WANT_SKILLS=0
for /d %%D in ("%WORK%\bundle\skills\sdd-one-*") do if exist "%%D\SKILL.md" set /a WANT_SKILLS+=1
set /a WANT_AGENTS=0
for %%F in ("%WORK%\bundle\agents\sdd-one-*.agent.md") do set /a WANT_AGENTS+=1
echo bundle: %WANT_SKILLS% skills, %WANT_AGENTS% agents
if %WANT_SKILLS% LSS 16 echo FAIL: too few skills in the bundle 1>&2
if %WANT_SKILLS% LSS 16 goto fail

echo == 1. install from a local bundle directory
call "%INSTALL%" --src "%WORK%\bundle" --prefix "%WORK%\proj" || goto fail
call :assert_installed "%P%" || goto fail

echo == 2. re-run is idempotent
call "%INSTALL%" --src "%WORK%\bundle" --prefix "%WORK%\proj" || goto fail
call :assert_installed "%P%" || goto fail

echo == 3. uninstall leaves nothing behind
call "%INSTALL%" --uninstall --prefix "%WORK%\proj" || goto fail
call :assert_clean "%P%" || goto fail

echo == 4. download path (curl.exe + tar.exe), bundle served from a file:// URL
set "SDD_ONE_BUNDLE_URL=file:///%ZIP:\=/%"
call "%INSTALL%" --prefix "%WORK%\proj" || goto fail
call :assert_installed "%P%" || goto fail
set "SDD_ONE_BUNDLE_URL="
call "%INSTALL%" --uninstall --prefix "%WORK%\proj" || goto fail
call :assert_clean "%P%" || goto fail

echo == 5. a broken bundle fails and leaves nothing behind
mkdir "%WORK%\empty"
call "%INSTALL%" --src "%WORK%\empty" --prefix "%WORK%\proj"
if not errorlevel 1 echo FAIL: install.cmd succeeded on a broken bundle 1>&2
if not errorlevel 1 goto fail
call :assert_clean "%P%" || goto fail

echo == 6. --global installs under %%USERPROFILE%%\.copilot
set "USERPROFILE=%WORK%\home"
mkdir "%USERPROFILE%"
call "%INSTALL%" --global --src "%WORK%\bundle" || goto fail
call :assert_installed "%USERPROFILE%\.copilot" || goto fail
call "%INSTALL%" --global --uninstall || goto fail
call :assert_clean "%USERPROFILE%\.copilot" || goto fail

echo == 7. a bad argument is reported
call "%INSTALL%" --bogus 2>nul
if not errorlevel 1 echo FAIL: install.cmd accepted --bogus 1>&2
if not errorlevel 1 goto fail

rmdir /s /q "%WORK%"
echo OK: install.cmd installs, re-runs, downloads, rolls back and uninstalls under cmd.exe
exit /b 0

:fail
echo FAIL: see the output above 1>&2
exit /b 1

:assert_installed
set "R=%~1"
if not exist "%R%\skills\sdd-one-shared\handoff.md" echo FAIL: sdd-one-shared missing in %R% 1>&2
if not exist "%R%\skills\sdd-one-shared\handoff.md" exit /b 1
findstr /b /c:"name: sdd-one-specify" "%R%\skills\sdd-one-specify\SKILL.md" >nul
if errorlevel 1 echo FAIL: name does not equal the folder name 1>&2
if errorlevel 1 exit /b 1
set /a GOT_SKILLS=0
for /d %%D in ("%R%\skills\sdd-one-*") do if exist "%%D\SKILL.md" set /a GOT_SKILLS+=1
if not "%GOT_SKILLS%"=="%WANT_SKILLS%" echo FAIL: %GOT_SKILLS% skills installed, wanted %WANT_SKILLS% 1>&2
if not "%GOT_SKILLS%"=="%WANT_SKILLS%" exit /b 1
set /a GOT_AGENTS=0
for %%F in ("%R%\agents\sdd-one-*.agent.md") do set /a GOT_AGENTS+=1
if not "%GOT_AGENTS%"=="%WANT_AGENTS%" echo FAIL: %GOT_AGENTS% agents installed, wanted %WANT_AGENTS% 1>&2
if not "%GOT_AGENTS%"=="%WANT_AGENTS%" exit /b 1
findstr /b /c:"model:" "%R%\agents\sdd-one-reviewer.agent.md" >nul
if not errorlevel 1 echo FAIL: a pinned model: survived in the agent 1>&2
if not errorlevel 1 exit /b 1
echo ok: %GOT_SKILLS% skills, %GOT_AGENTS% agents in %R%
exit /b 0

:assert_clean
set "R=%~1"
if exist "%R%\skills\sdd-one-specify" echo FAIL: %R%\skills\sdd-one-specify still exists 1>&2
if exist "%R%\skills\sdd-one-specify" exit /b 1
if exist "%R%\skills\sdd-one-shared" echo FAIL: %R%\skills\sdd-one-shared still exists 1>&2
if exist "%R%\skills\sdd-one-shared" exit /b 1
if exist "%R%\agents\sdd-one-*.agent.md" echo FAIL: agents were not removed from %R% 1>&2
if exist "%R%\agents\sdd-one-*.agent.md" exit /b 1
exit /b 0
