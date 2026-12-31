"""Dictation: writes down what the microphone hears. Runs fully on this PC (sherpa-onnx, CPU).
Reads start, stop, auto (stops by itself after a pause) and cancel, one per line. Prints one JSON object per line."""
import json, os, shlex, subprocess, sys, threading, time
from pathlib import Path
import numpy as np

MODELS = Path(os.environ.get("TAY_CLAUDE_MODELS", Path.home() / ".local/share/tay-claude/models"))
RATE, BLOCK = 16000, 1600
MIC = shlex.split(os.environ.get("TAY_MIC", "")) or ["pw-record", "--rate", str(RATE), "--channels", "1", "--format", "f32", "--raw", "--latency", "30ms", "-"]
LONGEST = 300      # seconds in one go
PAUSE = 1.6        # auto: this much quiet ends it
REST = 300         # seconds without use until the program, and its memory, goes away
out = threading.Lock()


def put(**m):
    with out: print(json.dumps(m), flush=True)


class Ear:
    """The model. Loads while the first words are already being recorded."""
    def __init__(self): self.stt, self.ready = None, threading.Event(); threading.Thread(target=self.load, daemon=True).start()

    def load(self):
        try:
            import sherpa_onnx as so
            a = MODELS / "sherpa-onnx-nemo-parakeet-tdt-0.6b-v3-int8"
            self.stt = so.OfflineRecognizer.from_transducer(encoder=str(a / "encoder.int8.onnx"), decoder=str(a / "decoder.int8.onnx"), joiner=str(a / "joiner.int8.onnx"),
                                                            tokens=str(a / "tokens.txt"), num_threads=4, model_type="nemo_transducer")
        except Exception as e: put(t="error", text=f"The speech model does not load: {e}"[:200])
        self.ready.set()

    def text(self, x):
        self.ready.wait()
        if not self.stt or len(x) < RATE // 4: return ""
        s = self.stt.create_stream(); s.accept_waveform(RATE, x); self.stt.decode_stream(s)
        return s.result.text.strip()


def pieces(x, size=25 * RATE):
    """Cuts long recordings at their quietest spot, because the model likes short ones."""
    while len(x) > size + 5 * RATE:
        part = np.abs(x[size - 5 * RATE:size + 5 * RATE])
        cut = size - 5 * RATE + int(np.convolve(part, np.ones(RATE // 5), "valid")[::RATE // 50].argmin()) * (RATE // 50) + RATE // 10
        yield x[:cut]; x = x[cut:]
    yield x


class Take:
    """One recording."""
    def __init__(self, ear):
        self.ear, self.auto, self.keep, self.got = ear, False, True, []
        self.mic = subprocess.Popen(MIC, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        self.thread = threading.Thread(target=self.run, daemon=True); self.thread.start()

    def end(self, keep=True): self.keep = keep; self.mic.terminate()

    def run(self):
        put(t="state", v="listening"); floor, quiet, talked, shown = 0.02, 0.0, False, time.monotonic()
        while len(raw := self.mic.stdout.read(BLOCK * 4)) == BLOCK * 4:
            x = np.frombuffer(raw, np.float32); self.got.append(x); loud = float(np.sqrt((x ** 2).mean()))
            floor = min(0.05, floor * 0.95 + loud * 0.05) if loud < floor * 2 else floor
            talking = loud > max(0.008, floor * 2.2); talked |= talking; quiet = 0 if talking else quiet + BLOCK / RATE
            put(t="level", v=round(min(1, loud * 9), 3))
            if talked and self.ear.ready.is_set() and time.monotonic() - shown > 1 and len(self.got) * BLOCK < 20 * RATE:
                put(t="text", v=self.ear.text(np.concatenate(self.got))); shown = time.monotonic()
            if self.auto and quiet > (PAUSE if talked else 6) or len(self.got) * BLOCK > LONGEST * RATE: break
        self.mic.terminate(); self.mic.wait()
        if not self.keep: return put(t="state", v="idle")
        put(t="state", v="writing")
        x = np.concatenate(self.got) if self.got else np.zeros(0, np.float32)
        put(t="done", v=" ".join(filter(None, (self.ear.text(p) for p in pieces(x))))); put(t="state", v="idle")


def main():
    ear, take = Ear(), None
    last = [time.monotonic()]
    def rest():
        while True:
            time.sleep(10)
            if time.monotonic() - last[0] > REST and not (take and take.thread.is_alive()): os._exit(0)
    threading.Thread(target=rest, daemon=True).start()
    for line in sys.stdin:
        last[0] = time.monotonic(); word = line.strip(); running = take and take.thread.is_alive()
        if word == "start" and not running: take = Take(ear)
        elif word == "stop" and running: take.end()
        elif word == "cancel" and running: take.end(False)
        elif word == "auto" and running: take.auto = True
    if take: take.thread.join(60)


if __name__ == "__main__": main()
