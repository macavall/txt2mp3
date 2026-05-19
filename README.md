# Text → MP3 (human-sounding voice)

A small Docker image that turns a `.txt` file into an `.mp3` using [Piper TTS](https://github.com/rhasspy/piper) (fast, offline, neural voices) and `ffmpeg`.

## Build

```powershell
docker build -t txt2mp3 .
```

## Use

Put your text file in this folder (e.g. `input.txt`) then run:

```powershell
docker run --rm -v "${PWD}:/data" txt2mp3 input.txt output.mp3
```

`output.mp3` will appear next to your `input.txt`.

## Choose a voice

Set the `VOICE` env var to any Piper voice id from
<https://huggingface.co/rhasspy/piper-voices>:

```powershell
docker run --rm -e VOICE=en_US-amy-medium     -v "${PWD}:/data" txt2mp3 input.txt amy.mp3
docker run --rm -e VOICE=en_GB-alan-medium    -v "${PWD}:/data" txt2mp3 input.txt alan.mp3
docker run --rm -e VOICE=en_US-ryan-high      -v "${PWD}:/data" txt2mp3 input.txt ryan.mp3
```

Voice id format is `<lang>_<REGION>-<name>-<quality>` (e.g. `en_US-lessac-medium`).
Default voice: `en_US-lessac-medium`.

## Cache voices between runs (optional)

Voices are ~20–60 MB and downloaded on first use. Persist them with a named volume:

```powershell
docker run --rm -v piper-voices:/voices -v "${PWD}:/data" txt2mp3 input.txt output.mp3
```
