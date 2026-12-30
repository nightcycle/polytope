@echo off
rem opens the stories
cd /d "%~dp0project"
rem it would rather use an r-object that's installed, which might be another version
set "R_INTERFACE_VIEWPORT_WORKER=%~dp0r-interface\r-interface.exe"
"%~dp0r-interface\r-interface.exe" --rojo dev.project.json %*
if errorlevel 1 pause
