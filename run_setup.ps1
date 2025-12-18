# clean.ps1
# clean.ps1
# Nettoyage complet des fichiers générés par le mini-projet Sobel

Write-Host "Nettoyage des fichiers générés..." -ForegroundColor Cyan

$filesToRemove = @(
    "sim.vvp"
    "sobel.vcd"
    "pixels.txt"
    "01_resized.png"
    "02_sobel_opencv.png"
    "03_sobel_verilog.png"
    "03_sobel_verilog_.png"
    "rapport_pour_rendu.png"
)

foreach ($file in $filesToRemove) {
    if (Test-Path $file) {
        Remove-Item $file -Force
        Write-Host "Supprimé : $file" -ForegroundColor Green
    }
}

Write-Host "`nNettoyage terminé ! Ton dossier est propre." -ForegroundColor Cyan
Write-Host "Tu peux relancer le projet sans conflit."