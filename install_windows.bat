@echo off
setlocal
rem Installs the BeamNG Sim Realism mods into the default BeamNG.drive user folder.
set "HERE=%~dp0"
set "UF=%LOCALAPPDATA%\BeamNG\BeamNG.drive\current"
if not exist "%UF%" (
  echo Could not find the BeamNG user folder:
  echo   %UF%
  echo Start BeamNG.drive once, quit it, then run this again.
  echo If you moved your user folder, copy the zips from the "mods" folder here into its "mods" folder by hand.
  pause
  exit /b 1
)
if not exist "%UF%\mods" mkdir "%UF%\mods"
for %%M in (manual_realism hotlap_ghost realcar_configs event_car_picker radio_reset_shuffle local_wheel_glance) do (
  if exist "%UF%\mods\%%M_local.zip" (
    copy /Y "%HERE%mods\%%M.zip" "%UF%\mods\%%M_local.zip" >nul && echo Updated %%M_local.zip
  ) else (
    copy /Y "%HERE%mods\%%M.zip" "%UF%\mods\%%M.zip" >nul && echo Installed %%M.zip
  )
)
echo.
set "WHEEL=%UF%\settings\inputmaps\0004346e.diff"
set "WHEEL_MODE=Preset"
if not exist "%WHEEL%" goto freshBindings
choice /C YFN /M "MOZA R5 + ES rim: Y updates just FL/PL, F applies the full wheel preset, N skips wheel setup"
if errorlevel 3 goto done
if not errorlevel 2 set "WHEEL_MODE=Glances"
goto installBindings
:freshBindings
choice /C YN /M "Install the MOZA R5 + ES rim bindings and force-feedback preset"
if errorlevel 2 goto done
:installBindings
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%HERE%settings\Update-WheelBindings.ps1" -ProfilePath "%WHEEL%" -Mode %WHEEL_MODE%
if errorlevel 1 (
  echo Wheel setup failed. See the error above.
  pause
  exit /b 1
)
echo Installed MOZA R5 bindings.
:done
echo.
echo Done. Start BeamNG.drive, then follow "First-time setup" in README.md.
pause
