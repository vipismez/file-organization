@echo off
setlocal EnableExtensions

echo === Recursive Rename CMD Script ===
echo Current Dir: %cd%
echo.
echo Steps:
echo 1. Input old text to replace in file names
echo 2. Input new text, blank means delete old text
echo 3. Scan current directory and all subdirectories recursively
echo 4. Optionally replace matching text in folder names too
echo 5. Skip if target name already exists, then print summary
echo.

set "oldPart=%~1"
set "newPart=%~2"
set "renameDirs=%~3"

if "%oldPart%"=="" (
    set /p oldPart=Input old text to replace: 
)

if "%oldPart%"=="" (
    echo Old text cannot be empty.
    exit /b 1
)

if "%~1"=="" (
    set /p newPart=Input new text ^(blank means delete^): 
)

if "%renameDirs%"=="" (
    set /p renameDirs=Replace folder names too? ^(Y/N^): 
)

if "%renameDirs%"=="" set "renameDirs=N"

if /I "%oldPart%"=="%newPart%" (
    echo Old text and new text are the same. Nothing to do.
    exit /b 0
)

set /a fileSuccessCount=0
set /a fileSkipCount=0
set /a fileFailCount=0
set /a dirSuccessCount=0
set /a dirSkipCount=0
set /a dirFailCount=0
set "fileFound=0"
set "dirFound=0"

for /r "%cd%" %%F in (*) do call :process_file "%%~fF"

if /I "%renameDirs%"=="Y" (
    for /f "delims=" %%D in ('dir /ad /b /s 2^>nul ^| sort /R') do call :process_dir "%%~fD"
)

if "%fileFound%"=="0" if "%dirFound%"=="0" (
    echo No file or folder names contain "%oldPart%".
    exit /b 0
)

echo.
echo Done.
echo Files: success %fileSuccessCount%, skipped %fileSkipCount%, failed %fileFailCount%
if /I "%renameDirs%"=="Y" (
    echo Folders: success %dirSuccessCount%, skipped %dirSkipCount%, failed %dirFailCount%
) else (
    echo Folders: not processed
)
exit /b 0

:process_file
set "filePath=%~1"
set "fileName=%~nx1"
call set "newFileName=%%fileName:%oldPart%=%newPart%%%"

if "%fileName%"=="%newFileName%" exit /b 0

set "fileFound=1"
set "targetPath=%~dp1%newFileName%"

if exist "%targetPath%" (
    echo [SKIP FILE] Target already exists: %targetPath%
    set /a fileSkipCount+=1
    exit /b 0
)

ren "%filePath%" "%newFileName%" 2>nul
if errorlevel 1 (
    echo [FAIL FILE] %filePath%
    set /a fileFailCount+=1
) else (
    echo [RENAMED FILE] %filePath% -^> %targetPath%
    set /a fileSuccessCount+=1
)

exit /b 0

:process_dir
set "dirPath=%~1"
set "dirName=%~nx1"
call set "newDirName=%%dirName:%oldPart%=%newPart%%%"

if "%dirName%"=="%newDirName%" exit /b 0

set "dirFound=1"
set "targetDir=%~dp1%newDirName%"

if exist "%targetDir%" (
    echo [SKIP FOLDER] Target already exists: %targetDir%
    set /a dirSkipCount+=1
    exit /b 0
)

ren "%dirPath%" "%newDirName%" 2>nul
if errorlevel 1 (
    echo [FAIL FOLDER] %dirPath%
    set /a dirFailCount+=1
) else (
    echo [RENAMED FOLDER] %dirPath% -^> %targetDir%
    set /a dirSuccessCount+=1
)

exit /b 0
