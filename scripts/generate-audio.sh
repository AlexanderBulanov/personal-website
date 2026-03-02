#!/bin/bash
# Generate TTS audio for all audience lines using macOS `say` + ffmpeg
# Each audience member gets a unique voice

set -e

OUT_DIR="../public/audio/audience"
mkdir -p "$OUT_DIR"

# 5 voices for 5 audience members
VOICES=("Samantha" "Fred" "Karen" "Junior" "Whisper")

# All lines grouped by phase
declare -a LINES_start=(
  "oh no not again"
  "this looks hard"
  "you got this maybe"
  "i'm nervous for them"
  "oh god here we go"
  "please don't mess up"
  "my palms are sweating"
  "not the wire game"
  "FOCUS"
  "i can't watch"
  "deep breaths"
  "wait which color is which"
)

declare -a LINES_idle=(
  "take your time wait no DON'T"
  "why are they HESITATING"
  "DO SOMETHING"
  "the clock is TICKING"
  "just guess"
  "they're completely frozen"
  "somebody HELP THEM"
  "this is painful to watch"
  "nervous laughter"
  "just connect a wire PLEASE"
  "come on come on COME ON"
  "my heart literally cannot take this"
  "they're thinking so hard right now"
  "i'm gonna be sick"
  "i can feel my blood pressure rising"
  "this is AGONY"
  "why is this taking so long"
  "MAKE A MOVE"
  "i'm literally shaking"
  "ARE THEY OK"
  "someone call 911"
  "this has to be a record for slowest attempt"
  "PLEASE I'M BEGGING"
)

declare -a LINES_connect=(
  "WAIT"
  "oh was that right"
  "i think that's right"
  "no way they got that"
  "ok ok ok"
  "one down"
  "LETS GO"
  "oh my god they did it"
  "wait did that match"
  "nice nice nice"
  "ok maybe they know what they're doing"
)

declare -a LINES_lowTime=(
  "HURRY UP"
  "5 SECONDS LEFT"
  "OH NO OH NO"
  "FASTER FASTER FASTER"
  "THEY'RE GONNA FAIL"
  "I CAN'T LOOK"
  "PLEASE GOD"
  "GO GO GO"
  "TIME'S ALMOST UP"
  "NO NO NO NO NO"
  "THIS IS SO STRESSFUL I'M DYING"
  "my heart is about to EXPLODE"
  "WE'RE ALL GONNA DIE"
  "THIS IS NOT A DRILL"
  "I'M HYPERVENTILATING"
  "SOMEBODY DO SOMETHING"
  "MOVE YOUR HANDS"
  "it's over. it's so over."
  "WHY DID THEY STOP MOVING"
)

declare -a LINES_fail=(
  "NOOOO"
  "oh no"
  "i knew it"
  "RIP"
  "oh no oh no"
  "that's rough buddy"
  "the fire"
  "LMAO"
  "F in the chat"
  "they had ONE job"
  "it's so over"
)

declare -a LINES_success=(
  "YESSS"
  "LETS GOOO"
  "THEY DID IT"
  "NO WAY"
  "i never doubted them"
  "CLUTCH"
  "W"
  "incredible"
  "GOATED"
  "standing ovation"
  "GENIUS"
  "EZ"
)

generate_phase() {
  local phase="$1"
  shift
  local lines=("$@")
  local count=${#lines[@]}

  echo "  Generating $count lines for phase: $phase"

  for i in "${!lines[@]}"; do
    local text="${lines[$i]}"
    # Pick a voice (cycle through the 5)
    local voice_idx=$((i % 5))
    local voice="${VOICES[$voice_idx]}"
    local filename="${phase}_${i}"
    local aiff_file="/tmp/tts_${filename}.aiff"
    local mp3_file="${OUT_DIR}/${filename}.mp3"

    # Skip if already generated
    if [ -f "$mp3_file" ]; then
      continue
    fi

    # Generate with say
    say -v "$voice" -o "$aiff_file" "$text"

    # Convert to mp3 with ffmpeg (low bitrate, mono, fast)
    ffmpeg -y -i "$aiff_file" -ac 1 -ab 64k -ar 22050 "$mp3_file" 2>/dev/null

    # Cleanup temp
    rm -f "$aiff_file"
  done
}

echo "Generating audience TTS audio..."
echo ""

generate_phase "start" "${LINES_start[@]}"
generate_phase "idle" "${LINES_idle[@]}"
generate_phase "connect" "${LINES_connect[@]}"
generate_phase "lowTime" "${LINES_lowTime[@]}"
generate_phase "fail" "${LINES_fail[@]}"
generate_phase "success" "${LINES_success[@]}"

# Generate the vine boom as a deep bass hit
echo "  Generating vine boom..."
if [ ! -f "${OUT_DIR}/../vineboom.mp3" ]; then
  # Use ffmpeg to synthesize a deep bass boom
  # Low sine sweep + noise burst + sub-bass
  ffmpeg -y -f lavfi -i "sine=frequency=60:duration=0.8" \
    -f lavfi -i "sine=frequency=30:duration=0.8" \
    -filter_complex "[0:a][1:a]amix=inputs=2:duration=longest,volume=2.0,afade=t=out:st=0.3:d=0.5,aformat=sample_rates=22050" \
    -ac 1 -ab 128k "${OUT_DIR}/../vineboom.mp3" 2>/dev/null
fi

echo ""
echo "Done! Generated audio files:"
ls -la "$OUT_DIR"/*.mp3 2>/dev/null | wc -l
echo " audience lines"
ls -la "${OUT_DIR}/../vineboom.mp3" 2>/dev/null && echo " vine boom"
