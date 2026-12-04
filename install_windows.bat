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
for %%M in (manual_realism hotlap_ghost realcar_configs event_car_picker radio_reset_shuffle) do (
  if exist "%UF%\mods\%%M_local.zip" (
    copy /Y "%HERE%mods\%%M.zip" "%UF%\mods\%%M_local.zip" >nul && echo Updated %%M_local.zip
  ) else (
    copy /Y "%HERE%mods\%%M.zip" "%UF%\mods\%%M.zip" >nul && echo Installed %%M.zip
  )
)
echo.
choice /C YN /M "Also install the MOZA R5 + ES rim bindings and force-feedback settings (your current ones are backed up)"
if errorlevel 2 goto done
set "IM=%UF%\settings\inputmaps"
if not exist "%IM%" mkdir "%IM%"
if exist "%IM%\0004346e.diff" copy /Y "%IM%\0004346e.diff" "%IM%\0004346e.diff.backup" >nul
copy /Y "%HERE%settings\inputmaps\0004346e.diff" "%IM%\0004346e.diff" >nul && echo Installed MOZA R5 bindings
:done
echo.
echo Done. Start BeamNG.drive, then follow "First-time setup" in README.md.
pause
