@echo off
REM MemPalace WorkBuddy Skill — Windows 一键安装脚本
echo ================================================
echo  🏛️ MemPalace WorkBuddy Skill Installer
echo ================================================
echo.

REM Step 1: Install MemPalace
echo [1/4] Installing MemPalace...
pip install mempalace
if %ERRORLEVEL% NEQ 0 (
    echo ❌ Failed to install mempalace. Make sure pip is available.
    pause
    exit /b 1
)
echo ✅ MemPalace installed.
echo.

REM Step 2: Get project path
set /p PROJ_PATH= [2/4] Enter your WorkBuddy project path (e.g. C:\Users\User\WorkBuddy\Claw): 
echo ✅ Project path: %PROJ_PATH%
echo.

REM Step 3: Init palace
echo [3/4] Initializing palace in %PROJ_PATH%...
python -m mempalace init "%PROJ_PATH%" --yes
python -m mempalace mine "%PROJ_PATH%"
echo ✅ Palace initialized.
echo.

REM Step 4: Install skill
echo [4/4] Installing skill to WorkBuddy...
set SKILL_DIR=%USERPROFILE%\.workbuddy\skills\mempalace
if not exist "%SKILL_DIR%" mkdir "%SKILL_DIR%"
copy /Y "%~dp0SKILL.md" "%SKILL_DIR%"
copy /Y "%~dp0_meta.json" "%SKILL_DIR%"

REM Configure MCP
set MCP_FILE=%USERPROFILE%\.workbuddy\mcp.json
if exist "%MCP_FILE%" (
    echo ⚠️  MCP config already exists at %MCP_FILE%
    echo    Add this entry manually:
    echo.
    echo    "mempalace": {
    echo      "command": "python",
    echo      "args": ["-m", "mempalace.mcp_server"]
    echo    }
) else (
    echo {"mcpServers": {"mempalace": {"command": "python", "args": ["-m", "mempalace.mcp_server"]}}} > "%MCP_FILE%"
)
echo ✅ Skill installed.
echo.

echo ================================================
echo  🎉 Installation complete!
echo.
echo  Next steps:
echo   1. Restart WorkBuddy
echo   2. Try: mempalace search "关键词"
echo   3. Tell WorkBuddy: "帮我回忆之前做过什么"
echo ================================================
pause
