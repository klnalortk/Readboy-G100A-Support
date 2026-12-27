@echo off
chcp 65001 >nul
setlocal
set "PT=C:\Users\klnalortk\Desktop\G100A刷机\1_工具\platform-tools"
set "FB=%PT%\fastboot.exe"
echo ================================================
echo   读书郎 G100A  LineageOS 18.1  一键刷回
echo ================================================
echo.
echo   请先让平板进入 Fastboot（关机，按住音量下再插USB）
echo   确认后按任意键开始，直接关窗口可取消...
pause >nul
if not exist "%FB%" (echo [错误] 找不到 fastboot.exe：%FB% & pause & exit /b 1)
if not exist "%~dp0boot.img"  (echo [错误] 缺少 boot.img & pause & exit /b 1)
if not exist "%~dp0super.img" (echo [错误] 缺少 super.img & pause & exit /b 1)
echo.
echo --- 当前连接的设备 ---
"%FB%" devices
echo.
echo [1/2] 正在刷 boot.img （lk2nd + 内核，约 64MB）...
"%FB%" flash boot "%~dp0boot.img"
if errorlevel 1 (echo [失败] boot 刷写出错，已停止 & pause & exit /b 1)
echo.
echo [2/2] 正在刷 super.img （系统 4.5GB，需要几分钟，不要拔线）...
"%FB%" flash system "%~dp0super.img"
if errorlevel 1 (echo [失败] system 刷写出错，已停止 & pause & exit /b 1)
echo.
echo 刷写完成，正在重启平板，第一次开机会比较慢，请耐心等待。
"%FB%" continue
echo.
pause
endlocal