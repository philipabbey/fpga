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
set DEST=%SIM%\libraries

echo Compile Source:   %SRC%\*
echo Into Destination: %DEST%
echo.

if not exist %DEST% (
  md %DEST%
)

rem vdel needs to be executed from the local directory, limited command line switches.
cd /d %DEST%
if not exist modelsim.ini (
  vmap -c
) else if exist local (
  echo Deleting old local directory
  vdel -lib local -modelsimini ./modelsim.ini -all || rmdir /s /q local
  rem Delete the entry from modelsim.ini.
  vmap -del local
)

vlib local
vmap local %DEST:\=/%/local
vcom -quiet -2008 -work local ^
  %SRC%\rtl_pkg.vhdl ^
  %SRC%\math_pkg.vhdl ^
  %SRC%\lfsr_pkg.vhdl ^
  %SRC%\testbench_pkg.vhdl ^
  %SRC%\test_testbench.vhdl
set ec=%ERRORLEVEL%

if not exist %SIM%\modelsim.ini (
  rem Must change to the directory rather than specify a -modelsimini command line argument
  pushd %SIM%
  vmap -c
  popd
)
rem Create a single modelsim.ini file for all "others"
vmap -modelsimini %SIM%\modelsim.ini local %DEST:\=/%/local

rem Do not pause inside MS Visual Studio Code, it has its own prompt on completion.
if not "%TERM_PROGRAM%"=="vscode" pause
exit /b %ec%
