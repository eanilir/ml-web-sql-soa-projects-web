@echo off
cd /d "c:\Users\Enes\Desktop\ProjeOdevi\Veritabani"
setlocal enabledelayedexpansion

for %%f in (sample_data.sql functions.sql stored_procedures.sql views.sql security.sql) do (
    if exist %%f (
        echo Loading %%f...
        type %%f | "C:\Program Files\MySQL\MySQL Server 9.5\bin\mysql.exe" -u root -p"Enes+%%0920" RealEstateDB
        if !errorlevel! equ 0 (
            echo %%f loaded successfully.
        ) else (
            echo Error loading %%f.
        )
    )
)
echo Done.
