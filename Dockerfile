# Text -> MP3 (human-sounding voice) using Piper TTS + ffmpeg
#
# Build:
#   docker build -t txt2mp3 .
#
# Run (mount a folder containing your .txt file, output goes to the same folder):
#   docker run --rm -v "${PWD}:/data" txt2mp3 input.txt output.mp3
#
# Pick a different voice (see https://huggingface.co/rhasspy/piper-voices):
#   docker run --rm -e VOICE=en_US-amy-medium -v "${PWD}:/data" txt2mp3 input.txt output.mp3

FROM python:3.11-slim

ENV DEBIAN_FRONTEND=noninteractive \
    VOICE=en_US-lessac-medium \
    VOICES_DIR=/voices

RUN apt-get update \
 && apt-get install -y --no-install-recommends ffmpeg ca-certificates wget \
 && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir piper-tts==1.2.0

RUN mkdir -p ${VOICES_DIR}

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /data
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["input.txt", "output.mp3"]
