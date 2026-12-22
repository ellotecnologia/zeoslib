@echo off
rem Builds ZTestAll with Delphi 7 and runs it. See TESTING.md.
rem
rem   test.cmd              runs the suites that need no database
rem   test.cmd [options]    passes the options to ZTestAll
setlocal

set "ROOT=%~dp0"
if not defined DUNIT_DIR set "DUNIT_DIR=C:\dev\lib\dunit\src"
if not defined DCC32 set "DCC32=dcc32"

if not exist "%DUNIT_DIR%\TestFramework.pas" goto no_dunit

set "SRC=%ROOT%src"
set "UNITS=%DUNIT_DIR%;%SRC%;%SRC%\core;%SRC%\plain;%SRC%\parsesql;%SRC%\dbc;%SRC%\component"

pushd "%ROOT%packages\delphi7"
if not exist build\testdcu mkdir build\testdcu

echo Compiling ZTestAll...
rem DCUs go to build\testdcu so the package DCUs in build are not overwritten.
"%DCC32%" -B -Q -H- -W- ZTestAll.dpr -N"build\testdcu" -U"%UNITS%" -I"%SRC%;%DUNIT_DIR%"
if errorlevel 1 goto build_failed
popd

if not exist "%ROOT%database\test.properties" (
  echo Creating database\test.properties from the template...
  copy "%ROOT%database\test_template.properties" "%ROOT%database\test.properties" >nul
)

if "%~1"=="" goto run_default
"%ROOT%packages\delphi7\build\ZTestAll.exe" %*
exit /b %errorlevel%

:run_default
"%ROOT%packages\delphi7\build\ZTestAll.exe" -b -n -s "core,parsesql"
exit /b %errorlevel%

:no_dunit
echo DUnit not found in "%DUNIT_DIR%". Set the DUNIT_DIR environment variable.
exit /b 1

:build_failed
popd
echo Build failed.
exit /b 1
