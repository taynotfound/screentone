"""Hearing and speaking. Runs fully on this PC (sherpa-onnx, CPU)."""
import sys, os, re, subprocess, threading, queue
from pathlib import Path
import numpy as np
import sherpa_onnx as so

MODELS = Path(os.environ.get("TAY_CLAUDE_MODELS", Path.home() / ".local/share/tay-claude/models"))
RATE = 16000
GERMAN = set("ich und der die das nicht ist ein eine mir mich du bitte was wie wo kannst mach öffne zeig auf mit für den dem von zu im es sind habe hast wird auch noch jetzt hier".split())


def language(text):
    """'de' or 'en'. Only picks the speaking accent, so a rough guess is enough."""
    words = re.findall(r"[a-zäöüß]+", text.lower())
    hits = sum(w in GERMAN or any(c in "äöüß" for c in w) for w in words)
    return "de" if words and hits / len(words) > 0.18 else "en"


def speakable(text):
    """Leaves out what sounds bad aloud: code blocks, links, markdown signs."""
    text = re.sub(r"```.*?(```|$)", " ", text, flags=re.S)
    text = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", text)
    text = re.sub(r"https?://\S+", "", text)
    return re.sub(r"\s+", " ", re.sub(r"[*_`#>|]", "", text)).strip()


class Voice:
    def __init__(self):
        a, t = MODELS / "sherpa-onnx-nemo-parakeet-tdt-0.6b-v3-int8", MODELS / "sherpa-onnx-supertonic-3-tts-int8-2026-05-11"
        self.stt = so.OfflineRecognizer.from_transducer(
            encoder=str(a / "encoder.int8.onnx"), decoder=str(a / "decoder.int8.onnx"), joiner=str(a / "joiner.int8.onnx"),
            tokens=str(a / "tokens.txt"), num_threads=4, model_type="nemo_transducer")
        self.tts = so.OfflineTts(so.OfflineTtsConfig(model=so.OfflineTtsModelConfig(num_threads=4, supertonic=so.OfflineTtsSupertonicModelConfig(
            duration_predictor=str(t / "duration_predictor.int8.onnx"), text_encoder=str(t / "text_encoder.int8.onnx"),
            vector_estimator=str(t / "vector_estimator.int8.onnx"), vocoder=str(t / "vocoder.int8.onnx"),
            tts_json=str(t / "tts.json"), unicode_indexer=str(t / "unicode_indexer.bin"), voice_style=str(t / "voice.bin")))))
        self.voice, self.speed = 0, 1.1
        self.mic = None
        self.player = None
        self.said = queue.Queue()
        self.lock, self.waiting = threading.Lock(), 0
        self.turn = 0   # raised by hush(), so queued sentences from before it are dropped
        self.speaking = False
        self.on_speaking = lambda on: None
        threading.Thread(target=self._speak_loop, daemon=True).start()

    # hearing
    def text(self, samples):
        s = self.stt.create_stream()
        s.accept_waveform(RATE, samples)
        self.stt.decode_stream(s)
        return s.result.text.strip()

    def listen(self, on_level, on_text, on_done, silence=0.9, give_up=8):
        """Records until you stop talking. on_done gets the text, or '' if nothing was said."""
        self.stop_listening()
        mic = self.mic = subprocess.Popen(["pw-record", "--rate", str(RATE), "--channels", "1", "--format", "f32", "--raw", "--latency", "30ms", "-"],
                                          stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        threading.Thread(target=self._listen, args=(mic, on_level, on_text, on_done, silence, give_up), daemon=True).start()

    def _listen(self, mic, on_level, on_text, on_done, silence, give_up):
        vad = so.VoiceActivityDetector(so.VadModelConfig(silero_vad=so.SileroVadModelConfig(
            model=str(MODELS / "silero_vad_v5.onnx"), threshold=0.5, min_silence_duration=0.25, min_speech_duration=0.15), sample_rate=RATE), buffer_size_in_seconds=60)
        got, quiet, talked, shown = [], 0.0, False, 0.0
        while True:
            raw = mic.stdout.read(512 * 4)
            if len(raw) < 512 * 4:
                break
            x = np.frombuffer(raw, np.float32)
            got.append(x)
            vad.accept_waveform(x)
            on_level(float(min(1, np.sqrt((x ** 2).mean()) * 9)))
            step = 512 / RATE
            if vad.is_speech_detected():
                talked, quiet = True, 0.0
            else:
                quiet += step
            while not vad.empty():
                vad.pop()
            shown += step
            if talked and shown > 0.8 and quiet < 0.3:
                shown = 0.0
                on_text(self.text(np.concatenate(got)))
            if (talked and quiet > silence) or (not talked and quiet > give_up) or len(got) * step > 120:
                break
            if not talked and len(got) > 40:
                got = got[-40:]
        mine = self.mic is mic
        mic.terminate(); mic.wait()
        if mine:
            self.mic = None
            on_done(self.text(np.concatenate(got)) if talked and got else "")

    def finish(self):
        """Stop recording and use what was said so far."""
        if self.mic:
            self.mic.terminate()

    def stop_listening(self):
        """Stop recording and throw it away."""
        mic, self.mic = self.mic, None
        if mic:
            mic.terminate()

    # speaking
    def say(self, text):
        text = speakable(text)
        if re.search(r"\w", text):
            with self.lock:
                self.waiting += 1
            self._set_speaking(True)   # counts from now on, so nobody listens while the sentence is still being made
            self.said.put((self.turn, text))

    def hush(self):
        self.turn += 1
        p = self.player
        if p:
            p.kill()

    def make(self, text, lang=None):
        c = so.GenerationConfig()
        c.sid, c.speed, c.num_steps, c.extra = self.voice, self.speed, 8, {"lang": lang or language(text)}
        a = self.tts.generate(text, c)
        return np.asarray(a.samples, np.float32), a.sample_rate

    def _speak_loop(self):
        while True:
            turn, text = self.said.get()
            if turn == self.turn:
                try:
                    samples, rate = self.make(text)
                    if turn == self.turn:
                        self.player = subprocess.Popen(["pw-cat", "-p", "--rate", str(rate), "--channels", "1", "--format", "f32", "--raw", "-"], stdin=subprocess.PIPE, stderr=subprocess.DEVNULL)
                        self.player.communicate(samples.tobytes())
                except (OSError, RuntimeError, ValueError) as e:
                    print("speaking failed:", e, file=sys.stderr, flush=True)
                self.player = None
            with self.lock:
                self.waiting -= 1
                last = not self.waiting
            if last:
                self._set_speaking(False)

    def _set_speaking(self, on):
        if on != self.speaking:
            self.speaking = on
            self.on_speaking(on)


if __name__ == "__main__":   # self-check: speak a sentence in every voice and see if it is understood
    import time
    t = time.time(); v = Voice(); print(f"load {time.time() - t:.1f}s, voices {v.tts.num_speakers}")
    for s in ("Open Firefox and look for a cheap train to Hamburg.", "Kannst du mir bitte zeigen, wo ich die Lautstärke ändern kann?"):
        for v.voice in range(v.tts.num_speakers):
            t = time.time(); x, r = v.make(s); a = time.time() - t
            y = np.interp(np.arange(0, len(x) / r, 1 / RATE), np.arange(len(x)) / r, x).astype(np.float32)
            t = time.time(); heard = v.text(y); print(f"voice {v.voice} {language(s)} {len(x) / r:.1f}s audio, made in {a:.2f}s, heard in {time.time() - t:.2f}s: {heard}")
    assert language("Mach bitte Firefox auf") == "de" and language("Open the browser") == "en"
    assert speakable("**Hi** [there](http://x.y) ```code```") == "Hi there"
