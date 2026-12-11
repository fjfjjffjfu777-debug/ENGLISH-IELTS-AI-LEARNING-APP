@echo off
setlocal
set VERSION=8.14.3
set DIST_ROOT=%USERPROFILE%\.gradle\wrapper\dists\gradle-%VERSION%-bin\ielts-master-ai
set GRADLE_BIN=%DIST_ROOT%\gradle-%VERSION%\bin\gradle.bat
if not exist "%GRADLE_BIN%" (
  if not exist "%DIST_ROOT%" mkdir "%DIST_ROOT%"
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $zip=Join-Path '%DIST_ROOT%' 'gradle.zip'; Invoke-WebRequest -Uri 'https://services.gradle.org/distributions/gradle-%VERSION%-bin.zip' -OutFile $zip; Expand-Archive -Path $zip -DestinationPath '%DIST_ROOT%' -Force; Remove-Item $zip"
)
call "%GRADLE_BIN%" %*
endlocal
