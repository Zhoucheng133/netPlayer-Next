@echo off
setlocal
if not exist "%~dp0float_lyric\windows\go.mod" (
    echo Missing float_lyric. Run git submodule update --init float_lyric first. 1>&2
    exit /b 1
)
pushd "%~dp0float_lyric\windows" || exit /b 1
set "CGO_ENABLED=1"
if not exist "build" mkdir "build"
go build -buildmode=c-shared -ldflags="-s -w" -o "build\libFloatLyric.dll" .
if errorlevel 1 goto failed
move /y "build\libFloatLyric.dll" "..\..\windows\libFloatLyric.dll" >nul
if errorlevel 1 goto failed
popd
echo Built windows\libFloatLyric.dll
exit /b 0

:failed
popd
exit /b 1
