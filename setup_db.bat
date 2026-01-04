@echo off
cd /d "c:\Users\Enes\Desktop\ProjeOdevi\Veritabani"
type schema.sql | "C:\Program Files\MySQL\MySQL Server 9.5\bin\mysql.exe" -u root -p"Enes+%%0920"
if %errorlevel% equ 0 (
    echo Veritabani olusturuldu.
) else (
    echo Hata: Veritabani olusturulamadi.
)
