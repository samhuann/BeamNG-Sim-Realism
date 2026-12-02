@echo off
set "UF=%LOCALAPPDATA%\BeamNG\BeamNG.drive\current"
for %%M in (manual_realism hotlap_ghost realcar_configs) do del /Q "%UF%\mods\%%M.zip" 2>nul
if exist "%UF%\settings\inputmaps\0004346e.diff.backup" move /Y "%UF%\settings\inputmaps\0004346e.diff.backup" "%UF%\settings\inputmaps\0004346e.diff" >nul
echo Removed the mods (and restored your old R5 bindings if a backup existed).
pause
