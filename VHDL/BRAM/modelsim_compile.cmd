@echo off
rem ---------------------------------------------------------------------------------
rem 
rem  Distributed under MIT Licence
rem    See https://github.com/philipabbey/fpga/blob/main/LICENCE.
rem 
rem ---------------------------------------------------------------------------------

set SIM=%USERPROFILE%\ModelSim
rem Batch file's directory where the source code is
set SRC=%~dp0
rem drop last character '\'
set SRC=%SRC:~0,-1%
set DEST=%SIM%\projects\BRAM

echo Compile Source:   %SRC%\*
echo Into Destination: %DEST%
echo.

if not exist %DEST% (
  md %DEST%
)
rem vlib needs to be execute from the local directory, limited command line switches.
cd /d %DEST%
if exist work (
  echo Deleting old work directory
  vdel -modelsimini .\modelsim.ini -all || rmdir /s /q work
)
if exist modelsim.ini del /q modelsim.ini
if not exist modelsim.ini vmap -c

rem Convert back slashes to forward slashes
vmap others %SIM:\=/%/modelsim.ini
rem -suppress 1236 stops vcom messages:
rem ** Warning: <path>\VHDL\BRAM\my_ram.vhdl(80): (vcom-1236) Shared variables must be of a protected type.
vcom -quiet -2008 -suppress 1236 ^
  %SRC%\my_ram.vhdl ^
  %SRC%\sp_ram.vhdl ^
  %SRC%\test_sp_ram.vhdl ^
  %SRC%\sdp_ram.vhdl ^
  %SRC%\test_sdp_ram.vhdl ^
  %SRC%\tdp_ram.vhdl ^
  %SRC%\test_tdp_ram.vhdl
set ec=%ERRORLEVEL%

echo.
echo ========================================================
echo To run the simulation in ModelSim:
echo.
echo   cd {%DEST%}
echo   vsim work.test_sp_ram -voptargs="+acc" -t ps
echo   vsim work.test_sdp_ram -voptargs="+acc" -t ps
echo   vsim work.test_tdp_ram -voptargs="+acc" -t ps
echo.
echo ========================================================
echo.

rem Do not pause inside MS Visual Studio Code, it has its own prompt on completion.
if not "%TERM_PROGRAM%"=="vscode" pause
exit /b %ec%
