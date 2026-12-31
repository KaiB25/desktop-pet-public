# Chuyển file ghi âm thành chữ (tự nhận ngôn ngữ: Anh / Việt…): python stt.py <file.wav>  -> in ra chữ (UTF-8)
import glob, os, site, sys, wave
import numpy as np
from faster_whisper import WhisperModel

# DLL CUDA cài bằng pip (nvidia-cublas-cu12, nvidia-cudnn-cu12) không tự nằm trong PATH
os.environ["PATH"] = os.pathsep.join([d for p in site.getsitepackages() for d in glob.glob(p + "/nvidia/*/bin")] + [os.environ["PATH"]])

# pet ghi sẵn WAV 16 kHz mono 16-bit: đọc thẳng, tránh lỗi PyAV không hợp phiên bản
with wave.open(sys.argv[1]) as w:
    audio = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(np.float32) / 32768

def run(device, compute_type):
    model = WhisperModel("medium", device=device, compute_type=compute_type)
    segs, _ = model.transcribe(audio, vad_filter=True, beam_size=5)
    return " ".join(s.text.strip() for s in segs).strip()

# shortcut: nạp lại model mỗi lần nói (vài giây), nếu thấy chậm thì đổi thành tiến trình chạy thường trực
try:
    text = run("cuda", "float16")
except Exception:   # thiếu DLL CUDA chỉ lộ ra lúc transcribe, không phải lúc nạp model
    text = run("cpu", "int8")
sys.stdout.reconfigure(encoding="utf-8")
print(text)