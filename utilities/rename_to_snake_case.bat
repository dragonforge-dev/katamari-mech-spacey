@echo off
setlocal enabledelayedexpansion

echo ================================================
echo Recursive Snake Case File Renamer
echo ================================================
echo.
echo This will rename all files AND folders in the current directory
echo and all subdirectories to snake_case format.
echo.
echo This will also delete all .DS_Store files (Mac system files).
echo.
echo WARNING: This operation cannot be undone!
echo.
pause

echo.
echo Step 1: Deleting .DS_Store files...
echo.

:: Delete all .DS_Store files
for /r %%F in (.DS_Store) do (
    if exist "%%F" (
        echo Deleting: %%F
        del /f /q "%%F"
    )
)

echo.
echo Step 2: Processing files...
echo.

:: Process files first
for /r %%F in (*) do (
    set "filename=%%~nF"
    set "extension=%%~xF"
    set "filepath=%%~dpF"
    
    if not "!filename!"=="" (
        call :convert_to_snakecase "!filename!" newname
        
        if not "!filename!"=="!newname!" (
            echo Renaming file: !filename!!extension!
            echo            to: !newname!!extension!
            ren "%%F" "!newname!!extension!" 2>nul
            if errorlevel 1 (
                echo ERROR: Could not rename file
            )
            echo.
        )
    )
)

echo.
echo Step 3: Processing directories (from deepest to shallowest)...
echo.

:: Get all directories sorted by depth (deepest first)
for /f "delims=" %%D in ('dir /s /b /ad ^| sort /r') do (
    set "dirname=%%~nxD"
    set "parentpath=%%~dpD"
    
    if not "!dirname!"=="" (
        call :convert_to_snakecase "!dirname!" newdirname
        
        if not "!dirname!"=="!newdirname!" (
            echo Renaming folder: !dirname!
            echo              to: !newdirname!
            ren "%%D" "!newdirname!" 2>nul
            if errorlevel 1 (
                echo ERROR: Could not rename folder
            )
            echo.
        )
    )
)

echo.
echo ================================================
echo Renaming complete!
echo ================================================
pause
goto :eof

:convert_to_snakecase
set "input=%~1"
set "output=!input!"

:: Convert to lowercase
for %%L in (A:a B:b C:c D:d E:e F:f G:g H:h I:i J:j K:k L:l M:m N:n O:o P:p Q:q R:r S:s T:t U:u V:v W:w X:x Y:y Z:z) do (
    for /f "tokens=1,2 delims=:" %%a in ("%%L") do (
        set "output=!output:%%a=%%b!"
    )
)

:: Replace spaces, hyphens, and parentheses with underscores
set "output=!output: =_!"
set "output=!output:-=_!"
set "output=!output:(=_!"
set "output=!output:)=_!"

:: Remove multiple consecutive underscores
:loop_convert
set "temp=!output:__=_!"
if not "!temp!"=="!output!" (
    set "output=!temp!"
    goto loop_convert
)

:: Remove leading/trailing underscores
if "!output:~0,1!"=="_" set "output=!output:~1!"
if "!output:~-1!"=="_" set "output=!output:~0,-1!"

:: Return the result
set "%~2=!output!"
goto :eof