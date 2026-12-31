@echo off
setlocal
set "BPATH=%ProgramFiles%\Blender Foundation\Blender 4.1\4.1\python\bin\python.exe"
if exist "%BPATH%" (
    "%BPATH%" -I "%~dp0prepare_audio.py"
) else (
    echo Use Blender's bundled Python to run prepare_audio.py in this folder.
)
pause
endlocal
