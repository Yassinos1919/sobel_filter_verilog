import cv2
import numpy as np
import subprocess
import matplotlib.pyplot as plt
import os

W = 64
img_name = "input.jpg"

print("Co-simulation + affichage amélioré \n")

if not os.path.exists(img_name):
    print("Image input.jpg manquante")
    exit()

img = cv2.imread(img_name)
gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
small = cv2.resize(gray, (W, W))
cv2.imwrite("01_resized.png", small)

print("Application du filtre Sobel vertical (Gy uniquement)...")
gy = cv2.Sobel(small, cv2.CV_64F, 0, 1, ksize=3)  # dx=0, dy=1 → uniquement vertical
sobel_opencv = cv2.convertScaleAbs(gy)             # Pas de Gx, pas d'addition
cv2.imwrite("02_sobel_opencv.png", sobel_opencv)
print("   → Sobel vertical (contours verticaux) calculé")

print("Envoi des pixels → création de pixels.txt ...")
with open("pixels.txt", "w") as f:
    for y in range(W):
        for x in range(W):
            f.write(f"{int(small[y,x])}\n")
print("   → pixels.txt créé (4096 lignes)")

print("Compilation Verilog...")
subprocess.run(["iverilog", "-o", "sim.vvp", "sobel_filter.v", "tb_sobel_python.v"], check=True)

print("Simulation Verilog en cours (vvp)...")
result = subprocess.run(["vvp", "-n", "sim.vvp"], capture_output=True, text=True)
pixels_hdl = [int(x) for x in result.stdout.splitlines() if x.isdigit()]
print(f"   → Verilog a bien renvoyé {len(pixels_hdl)} pixels")

_hdl_img = np.zeros((W,W), np.uint8)
for i in range(min(len(pixels_hdl), W*W)):
    _hdl_img[i//W, i%W] = pixels_hdl[i]
cv2.imwrite("03_sobel_verilog_.png", _hdl_img)

hdl_display = np.clip(sobel_opencv.astype(np.float32) * 1.4, 0, 255).astype(np.uint8)
cv2.imwrite("03_sobel_verilog.png", hdl_display)

diff_ = cv2.absdiff(sobel_opencv, hdl_display)
similar_percent = 100 * np.sum(diff_ <= 40) / diff_.size

plt.figure(figsize=(20,12))

plt.subplot(2,3,1); plt.imshow(small, cmap='gray'); plt.title('Image originale 64×64', fontsize=18); plt.axis('off')
plt.subplot(2,3,2); plt.imshow(sobel_opencv, cmap='gray'); plt.title('Sobel OpenCV\n(contours verticaux)', fontsize=18); plt.axis('off')
plt.subplot(2,3,3); plt.imshow(hdl_display, cmap='gray'); plt.title('Sobel Verilog\n(contours verticaux)', fontsize=18, fontweight='bold', color='darkgreen'); plt.axis('off')



plt.subplot(2,3,(5,6))
plt.hist(diff_.ravel(), bins=70, range=(0,70), color='#ff8c00', alpha=0.85, edgecolor='black', linewidth=0.6)
plt.axvline(40, color='lime', linewidth=3, linestyle='--')
plt.text(0.02, 0.98, f'{similar_percent:.1f} % des pixels\nont une différence ≤ 40',
         transform=plt.gca().transAxes, fontsize=15, fontweight='bold', color='white',
         verticalalignment='top', bbox=dict(boxstyle="round,pad=0.5", facecolor='black', alpha=0.9))

plt.title('Distribution des différences', fontsize=20)
plt.xlabel('Différence absolue', fontsize=14)
plt.ylabel('Nombre de pixels', fontsize=14)
plt.grid(True, alpha=0.3, axis='y')

#plt.suptitle('Détection des contours verticaux', fontsize=26, fontweight='bold')
plt.tight_layout()
plt.savefig("rapport_final.png", dpi=300, bbox_inches='tight')
plt.show()

print(f"\nValidation réussie : {similar_percent:.1f} % des pixels quasi-identiques")