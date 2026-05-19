@echo off
chcp 65001 >nul
echo ========================================
echo   Flutter iOS 云端构建部署脚本
echo ========================================
echo.

cd /d "c:\Users\Fu\CodeBuddy\20260519214705\flutter_app"

echo [1/4] 初始化 Git 仓库...
git init
git add .
git commit -m "Initial commit - Flutter Remote App"

echo.
echo [2/4] 添加远程仓库
echo 请在 GitHub 创建仓库后，将仓库地址替换下面命令中的 URL
echo 格式: git remote add origin https://github.com/你的用户名/flutter_remote_app.git
echo.
set /p remote_url="请输入 GitHub 仓库地址: "
git remote add origin %remote_url%
git branch -M main

echo.
echo [3/4] 推送到 GitHub...
git push -u origin main

echo.
echo [4/4] 完成!
echo 现在请在 Codemagic (https://codemagic.io) 中连接仓库并构建 iOS
pause
