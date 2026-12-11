@echo off
set "UF=%LOCALAPPDATA%\BeamNG\BeamNG.drive\current"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0settings\Update-WheelBindings.ps1" -ProfilePath "%UF%\settings\inputmaps\0004346e.diff" -Mode Remove
if errorlevel 1 (
  echo Could not restore the wheel bindings. See the error above.
  pause
  exit /b 1
)
for %%M in (manual_realism manual_realism_local hotlap_ghost hotlap_ghost_local realcar_configs event_car_picker event_car_picker_local radio_reset_shuffle radio_reset_shuffle_local local_wheel_glance local_wheel_glance_local) do del /Q "%UF%\mods\%%M.zip" 2>nul
echo Removed the mods (and restored your old R5 bindings if a backup existed).
pause
