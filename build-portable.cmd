@echo off
setlocal EnableExtensions

REM ------------------------------------------------------------
REM Portable build script for WechatSync monorepo
REM - Works no matter which directory you run it from
REM - Intended for double-click usage on Windows
REM ------------------------------------------------------------

set "SCRIPT_DIR=%~dp0"
pushd "%SCRIPT_DIR%" >nul 2>&1
if errorlevel 1 (
  echo [ERROR] Cannot enter script directory: "%SCRIPT_DIR%"
  pause
  exit /b 1
)

if not exist "package.json" (
  echo [ERROR] package.json not found in: "%CD%"
  echo [HINT] Put this script in the repository root.
  popd
  pause
  exit /b 1
)

where node >nul 2>&1
if errorlevel 1 (
  echo [ERROR] Node.js is not installed or not in PATH.
  echo [HINT] Install Node.js 20+ first.
  popd
  pause
  exit /b 1
)

where npx >nul 2>&1
if errorlevel 1 (
  echo [ERROR] npx is not available.
  echo [HINT] Reinstall Node.js with npm/npx included.
  popd
  pause
  exit /b 1
)

for /f "tokens=1 delims=." %%v in ('node -p "process.versions.node"') do set "NODE_MAJOR=%%v"
if not defined NODE_MAJOR set "NODE_MAJOR=0"
if %NODE_MAJOR% GEQ 23 (
  echo [WARN] Current Node.js major version is %NODE_MAJOR%.
  echo [WARN] If build crashes ^(e.g. exit code 3221226356^), use Node.js 20 or 22 LTS.
)

echo [1/2] Installing dependencies with PNPM ^(via npx^)...
call npx --yes pnpm install --config.node-linker=hoisted
if errorlevel 1 (
  echo [ERROR] Dependency installation failed.
  popd
  pause
  exit /b 1
)

if exist "logo\logo.png" (
  echo [logo] Syncing logo\logo.png to extension icons...
  copy /Y "logo\logo.png" "packages\extension\assets\icon-16.png" >nul
  if errorlevel 1 (
    echo [ERROR] Failed to update packages\extension\assets\icon-16.png
    popd
    pause
    exit /b 1
  )
  copy /Y "logo\logo.png" "packages\extension\assets\icon-48.png" >nul
  if errorlevel 1 (
    echo [ERROR] Failed to update packages\extension\assets\icon-48.png
    popd
    pause
    exit /b 1
  )
  copy /Y "logo\logo.png" "packages\extension\assets\icon-128.png" >nul
  if errorlevel 1 (
    echo [ERROR] Failed to update packages\extension\assets\icon-128.png
    popd
    pause
    exit /b 1
  )
) else (
  echo [logo] logo\logo.png not found, keep existing extension icons.
)

echo [2/2] Building packages sequentially...
call npx --yes pnpm --filter @wechatsync/core run build
if errorlevel 1 (
  echo [ERROR] Build failed: @wechatsync/core
  popd
  pause
  exit /b 1
)

call npx --yes pnpm --filter @wechatsync/mcp-server run build
if errorlevel 1 (
  echo [ERROR] Build failed: @wechatsync/mcp-server
  popd
  pause
  exit /b 1
)

call npx --yes pnpm --filter @wechatsync/cli run build
if errorlevel 1 (
  echo [ERROR] Build failed: @wechatsync/cli
  popd
  pause
  exit /b 1
)

call npx --yes pnpm --filter @wechatsync/extension run build
if errorlevel 1 (
  echo [ERROR] Build failed: @wechatsync/extension
  popd
  pause
  exit /b 1
)

if not exist "packages\core\dist\index.js" (
  echo [ERROR] Missing build artifact: packages\core\dist\index.js
  popd
  pause
  exit /b 1
)

if not exist "packages\mcp-server\dist\index.js" (
  echo [ERROR] Missing build artifact: packages\mcp-server\dist\index.js
  popd
  pause
  exit /b 1
)

if not exist "packages\cli\dist\index.js" (
  echo [ERROR] Missing build artifact: packages\cli\dist\index.js
  popd
  pause
  exit /b 1
)

if not exist "packages\extension\dist\manifest.json" (
  echo [ERROR] Missing build artifact: packages\extension\dist\manifest.json
  popd
  pause
  exit /b 1
)

echo [DONE] Build completed successfully.
popd
pause
exit /b 0
