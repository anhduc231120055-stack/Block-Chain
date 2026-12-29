@echo off
title Khoi dong He sinh thai Dynamic NFT
echo ========================================================
echo   DANG KHOI DONG HE THONG DYNAMIC NFT ^& GAMEFI ECOSYSTEM
echo ========================================================
echo.

cd /d "%~dp0"

echo [0/4] Dang don dep cac tien trinh cu tren cong 8545 va 3000 (neu co)...
taskkill /FI "WINDOWTITLE eq 1. Hardhat Blockchain Node*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq 2. Chainlink VRF Daemon*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq 3. Web DApp Frontend*" /T /F >nul 2>&1
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8545 " ^| findstr "LISTENING"') do taskkill /F /PID %%a >nul 2>&1
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":3000 " ^| findstr "LISTENING"') do taskkill /F /PID %%a >nul 2>&1
ping -n 2 127.0.0.1 >nul

echo [1/4] Dang khoi dong Blockchain Node cuc bo (Hardhat)...
start "1. Hardhat Blockchain Node (Port 8545)" cmd /k "npx hardhat node"

echo Dang cho Hardhat Node mo cong 8545...
set /a tries=0
:WAIT_HARDHAT
set /a tries+=1
netstat -ano | findstr ":8545 " | findstr "LISTENING" >nul
if %errorlevel%==0 goto HARDHAT_READY
if %tries% GEQ 30 (
    echo [LOI] Hardhat Node khoi dong qua lau hoac bi loi. Vui long kiem tra cua so "1. Hardhat Blockchain Node".
    pause
    exit /b 1
)
ping -n 2 127.0.0.1 >nul
goto WAIT_HARDHAT

:HARDHAT_READY
echo   - Hardhat Node da san sang!
echo.

echo [2/4] Dang trien khai Smart Contracts, nap 1000 ETH va khoi tao Cho dNFT...
call npm run deploy:local
if errorlevel 1 (
    echo [LOI] Trien khai Smart Contracts that bai!
    pause
    exit /b 1
)

call npx hardhat run scripts/fund-user.ts --network localhost
if errorlevel 1 (
    echo [LOI] Nap ETH vao vi that bai!
    pause
    exit /b 1
)

call npx hardhat run scripts/seed-marketplace.ts --network localhost
if errorlevel 1 (
    echo [LOI] Khoi tao du lieu cho that bai!
    pause
    exit /b 1
)

echo.
echo [3/4] Dang khoi dong Chainlink VRF Auto-Listener Daemon...
start "2. Chainlink VRF Daemon" cmd /k "npx hardhat run scripts/vrf-listener.ts --network localhost"

echo [4/4] Dang khoi dong Giao dien Web DApp (Next.js)...
start "3. Web DApp Frontend (Port 3000)" cmd /k "cd /d frontend && npm run dev"

echo Dang cho Web DApp san sang tren cong 3000...
set /a webtries=0
:WAIT_WEB
set /a webtries+=1
netstat -ano | findstr ":3000 " | findstr "LISTENING" >nul
if %errorlevel%==0 goto WEB_READY
if %webtries% GEQ 30 (
    echo [CANH BAO] Web khoi dong lau hon du kien. Hay kiem tra cua so "3. Web DApp Frontend".
    goto OPEN_BROWSER
)
ping -n 2 127.0.0.1 >nul
goto WAIT_WEB

:WEB_READY
echo   - Web DApp da san sang!
ping -n 2 127.0.0.1 >nul

:OPEN_BROWSER
echo Dang mo trinh duyet...
start "" "http://localhost:3000"

echo.
echo ========================================================
echo   HE THONG DA KHOI DONG THANH CONG!
echo   Dia chi web: http://localhost:3000
echo   Vi cua ban da duoc nap 1,000 ETH!
echo ========================================================
pause
