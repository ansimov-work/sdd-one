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
rem install.cmd works in %TEMP%: an own one shows whether it cleans up after itself
set "TEMP=%WORK%\temp"
mkdir "%TEMP%" || exit /b 1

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
call "%INSTALL%" --uninstall --prefix "%WORK%\proj" >"%WORK%\out.txt" || goto fail
type "%WORK%\out.txt"
findstr /b /c:"installed" "%WORK%\out.txt" >nul
if not errorlevel 1 echo FAIL: uninstall reports an install 1>&2
if not errorlevel 1 goto fail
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

rem The same rules scripts/check_install_sh.sh checks for install.sh: only our own files are touched.
set "L=%P%\sdd-one-install.txt"

echo == 8. other people's files survive install, update and uninstall
mkdir "%P%\skills\sdd-one-mine" || goto fail
if not exist "%P%\agents" mkdir "%P%\agents"
>"%P%\skills\sdd-one-mine\notes.md" echo mine
>"%P%\agents\sdd-one-mine.agent.md" echo mine
call "%INSTALL%" --src "%WORK%\bundle" --prefix "%WORK%\proj" || goto fail
call :assert_foreign || goto fail
if not exist "%L%" echo FAIL: no file list 1>&2
if not exist "%L%" goto fail
findstr /x /l /c:"skills/sdd-one-specify/SKILL.md" "%L%" >nul || goto fail
findstr /x /l /c:"agents/sdd-one-reviewer.agent.md" "%L%" >nul || goto fail
>"%P%\skills\sdd-one-specify\my-notes.md" echo mine
rem a file of an older version, named in the list but no longer in the bundle
mkdir "%P%\skills\sdd-one-dropped"
>"%P%\skills\sdd-one-dropped\SKILL.md" echo old
>>"%L%" echo skills/sdd-one-dropped/SKILL.md
call "%INSTALL%" --src "%WORK%\bundle" --prefix "%WORK%\proj" || goto fail
call :assert_foreign || goto fail
if not exist "%P%\skills\sdd-one-specify\my-notes.md" echo FAIL: a file added to our folder was deleted 1>&2
if not exist "%P%\skills\sdd-one-specify\my-notes.md" goto fail
if exist "%P%\skills\sdd-one-dropped" echo FAIL: a dropped skill stayed 1>&2
if exist "%P%\skills\sdd-one-dropped" goto fail

echo == 9. a failed update keeps the working install
call "%INSTALL%" --src "%WORK%\empty" --prefix "%WORK%\proj"
if not errorlevel 1 echo FAIL: install.cmd succeeded on a broken bundle 1>&2
if not errorlevel 1 goto fail
if not exist "%P%\skills\sdd-one-specify\SKILL.md" echo FAIL: the working install is gone 1>&2
if not exist "%P%\skills\sdd-one-specify\SKILL.md" goto fail
if not exist "%P%\agents\sdd-one-reviewer.agent.md" goto fail

echo == 10. a tampered list deletes nothing outside skills and agents, and runs nothing
>"%WORK%\victim.txt" echo keep
>"%WORK%\proj\victim.txt" echo keep
>"%P%\victim.txt" echo keep
>>"%L%" echo %WORK%\victim.txt
>>"%L%" echo ../victim.txt
>>"%L%" echo victim.txt
>>"%L%" echo skills/../victim.txt
>>"%L%" echo skills/../../../victim.txt
>>"%L%" echo skills/.
>>"%L%" echo skills/
>>"%L%" echo skills/*
>>"%L%" echo skills/x" & del /q "%WORK%\victim.txt" & rem "
call "%INSTALL%" --uninstall --prefix "%WORK%\proj" || goto fail
for %%V in ("%WORK%\victim.txt" "%WORK%\proj\victim.txt" "%P%\victim.txt") do if not exist %%V echo FAIL: %%V was deleted 1>&2
for %%V in ("%WORK%\victim.txt" "%WORK%\proj\victim.txt" "%P%\victim.txt") do if not exist %%V goto fail
call :assert_foreign || goto fail
if exist "%L%" echo FAIL: the list was not removed 1>&2
if exist "%L%" goto fail
if exist "%P%\skills\sdd-one-specify\SKILL.md" goto fail
if exist "%P%\skills\sdd-one-shared" goto fail
if exist "%P%\agents\sdd-one-reviewer.agent.md" goto fail
rmdir /s /q "%P%"

echo == 11. a foreign file is never overwritten
mkdir "%P%\skills\sdd-one-design" || goto fail
>"%P%\skills\sdd-one-design\SKILL.md" echo mine
call "%INSTALL%" --src "%WORK%\bundle" --prefix "%WORK%\proj"
if not errorlevel 1 echo FAIL: install.cmd did not stop at a foreign file 1>&2
if not errorlevel 1 goto fail
findstr /x /c:"mine" "%P%\skills\sdd-one-design\SKILL.md" >nul || goto fail
if exist "%P%\skills\sdd-one-specify" echo FAIL: a refused install changed something 1>&2
if exist "%P%\skills\sdd-one-specify" goto fail
rmdir /s /q "%P%"

echo == 12. an install from before the list existed is updated and removed
call "%INSTALL%" --src "%WORK%\bundle" --prefix "%WORK%\proj" || goto fail
del /q "%L%"
mkdir "%P%\skills\sdd-one-dropped"
>"%P%\skills\sdd-one-dropped\SKILL.md" echo old
call "%INSTALL%" --src "%WORK%\bundle" --prefix "%WORK%\proj" || goto fail
call :assert_installed "%P%" || goto fail
if not exist "%L%" goto fail
del /q "%L%"
call "%INSTALL%" --uninstall --prefix "%WORK%\proj" || goto fail
call :assert_clean "%P%" || goto fail
call "%INSTALL%" --uninstall --prefix "%WORK%\proj" || goto fail

echo == 13. no temporary folder is left, after success or failure
dir /b "%TEMP%" | findstr "sdd-one" >nul
if not errorlevel 1 echo FAIL: install.cmd left temporary folders behind 1>&2
if not errorlevel 1 goto fail

rmdir /s /q "%WORK%"
echo OK: install.cmd installs, updates, downloads and uninstalls under cmd.exe, and touches only its own files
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

:assert_foreign
if not exist "%P%\skills\sdd-one-mine\notes.md" echo FAIL: a foreign skill was deleted 1>&2
if not exist "%P%\skills\sdd-one-mine\notes.md" exit /b 1
if not exist "%P%\agents\sdd-one-mine.agent.md" echo FAIL: a foreign agent was deleted 1>&2
if not exist "%P%\agents\sdd-one-mine.agent.md" exit /b 1
exit /b 0
