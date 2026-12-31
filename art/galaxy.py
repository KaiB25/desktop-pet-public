"""Nền thiên hà tối trong cổng dịch chuyển → art/galaxy.png (hình tự sinh, không lấy ảnh có sẵn). Chạy: python art/galaxy.py"""
import os
import cv2, numpy as np
N = 640; rng = np.random.default_rng(11); y, x = np.mgrid[0:N, 0:N].astype(np.float32) / N - .5
def fbm(seed, base=3, octs=7, gain=.55):
    r = np.random.default_rng(seed); out = np.zeros((N, N), np.float32); amp = 1.
    for o in range(octs):
        n = min(base * 2 ** o, N); out += amp * cv2.resize(r.random((n + 1, n + 1), dtype=np.float32), (N, N), interpolation=cv2.INTER_CUBIC); amp *= gain
    return (out - out.min()) / (out.max() - out.min())
def warp(img, a, b, k): return cv2.remap(img, ((x + .5 + (a - .5) * k) * N).astype(np.float32), ((y + .5 + (b - .5) * k) * N).astype(np.float32), cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
a, b = fbm(1), fbm(2); cloud = warp(fbm(3), a, b, .35); fine = warp(fbm(4, 6), b, a, .25); dust = warp(fbm(5, 4), a, b, .3)
band = np.exp(-((y * .9 + x * .35) / .23) ** 2)   # dải tinh vân chéo
dens = np.clip((cloud * .75 + fine * .45 - .42) * 2.1, 0, 1) ** 1.25 * (band * .95 + .1)
t = np.clip((x + .5) + (a - .5) * .5, 0, 1)[..., None]   # trái đỏ cam → hồng tím → phải xanh lam (BGR)
stops = np.array([(40, 60, 235), (150, 70, 235), (215, 80, 165), (245, 105, 95), (255, 165, 70)], np.float32); p = t * 4; i = np.clip(p.astype(int), 0, 3); col = stops[i[..., 0]] * (1 - (p - i)) + stops[i[..., 0] + 1] * (p - i)
img = np.array([26, 9, 12], np.float32) + col * dens[..., None] * 1.05
for cx, cy, r, c, k in ((-.05, -.03, .11, (225, 205, 255), .95), (-.3, .12, .055, (150, 170, 255), .8), (.31, -.08, .07, (255, 225, 180), .85)):   # vùng sáng
    g = np.exp(-(((x - cx) ** 2 + (y - cy) ** 2) / r ** 2)) * (.35 + .9 * fine); img += np.array(c, np.float32) * g[..., None] * k
img *= (1 - .85 * np.clip((dust - .56) * 5, 0, 1) * band)[..., None]   # bụi tối
star = np.zeros((N, N, 3), np.float32)
for _ in range(1500): star[rng.integers(N), rng.integers(N)] = rng.choice([(255, 255, 255), (255, 215, 190), (200, 205, 255)]) * np.float32(rng.random() ** 3 + .12)
big = np.zeros_like(star)
for _ in range(46): cv2.circle(big, (int(rng.integers(N)), int(rng.integers(N))), 1, (255, 245, 240), -1, cv2.LINE_AA)
img += star + big + cv2.GaussianBlur(big, (0, 0), 4) * 2.2
cv2.imwrite(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'galaxy.png'), np.clip(img, 0, 255).astype(np.uint8))
