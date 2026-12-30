@echo off
rem Windows Batch version of the Linux build script
setlocal

set "CFLAGS=-v -mtune=generic -mno-avx -mno-avx2 -mno-fma -O2"

set "COMPILER=%~1"
if defined COMPILER goto :start
set "COMPILER=cc"
rem Many Windows GCC installs have no "cc", so fall back to gcc
where cc >nul 2>nul || set "COMPILER=gcc"

:start
rem pushd/popd so your terminal ends up back where it started
pushd .. || exit /b 1

echo Utilizing compiler: %COMPILER%
echo Compiler command: %COMPILER% ^<C File^> %CFLAGS% -o ^<Binary^>

rem Same as: rm -rf -v build
if not exist build goto :make_build
del /s /f /q "build\*" 2>nul
rmdir /s /q build
if exist build goto :fail
echo removed directory 'build'

:make_build
mkdir build || goto :fail

call %COMPILER% -c main.c %CFLAGS% -o build\main.o || goto :fail
call %COMPILER% -c src\tokenizer.c %CFLAGS% -o build\tokenizer.o || goto :fail

cd build || goto :fail
call %COMPILER% main.o tokenizer.o %CFLAGS% -o oneliner.exe || goto :fail

echo Compilation complete
popd
exit /b 0

:fail
rem Like "set -e": stop and report the error code
set "CODE=%ERRORLEVEL%"
if "%CODE%"=="0" set "CODE=1"
popd
exit /b %CODE%
