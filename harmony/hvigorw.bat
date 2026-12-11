@echo off
setlocal
set APP_HOME=%~dp0
set HVIGOR_JS=%APP_HOME%node_modules\@ohos\hvigor\bin\hvigor.js
if not exist "%HVIGOR_JS%" (
  echo Hvigor dependencies are missing. Run npm install in this directory or sync with DevEco Studio.
  exit /b 1
)
if defined NODE_HOME (
  "%NODE_HOME%\node.exe" "%HVIGOR_JS%" %*
) else (
  node "%HVIGOR_JS%" %*
)
exit /b %ERRORLEVEL%
