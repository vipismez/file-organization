@echo off
setlocal EnableExtensions

echo === 递归批量替换文件名脚本 ===
echo 当前目录: %cd%
echo.
echo 使用说明:
echo 1. 输入文件名中要替换的旧字符串
echo 2. 输入新字符串，留空表示删除旧字符串
echo 3. 递归扫描当前目录及所有子目录
echo 4. 可选择是否同时替换文件夹名中的字符串
echo 5. 目标名称已存在会跳过，并输出统计结果
echo.

set "oldPart=%~1"
set "newPart=%~2"
set "renameDirs=%~3"

if "%oldPart%"=="" (
    set /p oldPart=请输入要替换的旧字符串: 
)

if "%oldPart%"=="" (
    echo 旧字符串不能为空。
    exit /b 1
)

if "%~1"=="" (
    set /p newPart=请输入新字符串（留空表示删除）: 
)

if "%renameDirs%"=="" (
    set /p renameDirs=是否同时替换文件夹名中的字符串？(Y/N): 
)

if "%renameDirs%"=="" set "renameDirs=N"

if /I "%oldPart%"=="%newPart%" (
    echo 旧字符串与新字符串相同，无需处理。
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
    echo 未找到包含 "%oldPart%" 的文件名或文件夹名。
    exit /b 0
)

echo.
echo 处理完成。
echo 文件: 成功 %fileSuccessCount%，跳过 %fileSkipCount%，失败 %fileFailCount%
if /I "%renameDirs%"=="Y" (
    echo 文件夹: 成功 %dirSuccessCount%，跳过 %dirSkipCount%，失败 %dirFailCount%
) else (
    echo 文件夹: 未处理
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
    echo [跳过文件] 目标已存在: %targetPath%
    set /a fileSkipCount+=1
    exit /b 0
)

ren "%filePath%" "%newFileName%" 2>nul
if errorlevel 1 (
    echo [失败文件] %filePath%
    set /a fileFailCount+=1
) else (
    echo [成功文件] %filePath% -^> %targetPath%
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
    echo [跳过文件夹] 目标已存在: %targetDir%
    set /a dirSkipCount+=1
    exit /b 0
)

ren "%dirPath%" "%newDirName%" 2>nul
if errorlevel 1 (
    echo [失败文件夹] %dirPath%
    set /a dirFailCount+=1
) else (
    echo [成功文件夹] %dirPath% -^> %targetDir%
    set /a dirSuccessCount+=1
)

exit /b 0
