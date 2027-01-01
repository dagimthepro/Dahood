@echo off
:: Bundles every experience (src\Experiences\<Name>\Main.luau) into build\<Name>.luau.
:: Requires darklua 0.19+ on PATH (cargo install darklua, or the release binary).
setlocal enabledelayedexpansion
cd /d "%~dp0"
if not exist build mkdir build

set failed=0
for /d %%G in (src\Experiences\*) do (
    if exist "%%G\Main.luau" (
        darklua process "%%G\Main.luau" "build\%%~nxG.luau" --config darklua.json
        if !errorlevel! neq 0 (
            echo FAILED: %%~nxG
            set failed=1
        ) else (
            echo built build\%%~nxG.luau
        )
    )
)

exit /b %failed%
