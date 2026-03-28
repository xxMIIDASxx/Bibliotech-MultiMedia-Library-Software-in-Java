@echo off
rem Pour generer Bibliotech.exe : PowerShell package-app.ps1 (JDK 17+, sortie dans pack\release\Bibliotech\)
setlocal
cd /d "%~dp0"

if not exist "com\bibliotech\Main.java" (
  echo [ERREUR] Sources introuvables ^(com\bibliotech\^).
  pause
  exit /b 1
)

dir /b lib\*.jar >nul 2>&1
if errorlevel 1 (
  echo [ERREUR] Dossier lib\ manquant ou sans JAR JLine ^(requis pour masquer le mot de passe avec *^).
  pause
  exit /b 1
)

if not exist out mkdir out

javac -encoding UTF-8 -cp lib/* -d out com/bibliotech/*.java
if errorlevel 1 (
  echo.
  echo [ERREUR] Echec de la compilation. Verifiez que le JDK est installe ^(javac^).
  pause
  exit /b 1
)

if not exist "out\com\bibliotech\resources" mkdir "out\com\bibliotech\resources"
if exist "com\bibliotech\resources\*" xcopy /Y /Q "com\bibliotech\resources\*" "out\com\bibliotech\resources\" >nul

java -cp "out;lib/*" com.bibliotech.Main
set EXITCODE=%ERRORLEVEL%

endlocal
exit /b %EXITCODE%
