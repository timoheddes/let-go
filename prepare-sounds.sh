#!/bin/sh
# Turns the original recordings in sounds/ (not in git, they are large) into the small files in audio/ that the game loads.
# Run it again after changing a recording or a line below. Needs ffmpeg.
set -e
cd "$(dirname "$0")"; mkdir -p audio

# short sounds: uncompressed, because compression adds a few milliseconds of silence in front and then they feel late
# name, recording, start, length, fade out, louder by (dB), anything else
hit(){ ffmpeg -nostdin -v error -y -ss "$3" -t "$4" -i "sounds/$2.wav" -ac 1 -ar 44100 -c:a pcm_s16le \
 -af "highpass=f=45,volume=$6dB,${7:-anull},afade=t=in:d=0.003,afade=t=out:st=0$(echo "$4-$5"|bc):d=$5" -map_metadata -1 -fflags +bitexact "audio/$1.wav"; }
hit stone-1 stone_on_ground_1 0.050 0.139 0.03 12
hit stone-2 stone_on_ground_2 0.036 0.170 0.03 11
hit stone-3 stone_on_ground_3 0    0.144 0.03 10.5
hit stone-4 stone_on_ground_4 0.050 0.179 0.03 6.5
hit stone-5 stone_on_ground_5 0.036 0.144 0.03 4.5
hit strike-1 stone_strike_1 0.025 0.35 0.1 1
hit strike-2 stone_strike_2 0.125 0.37 0.1 5.5 "asetnsamples=240,volume=-14dB:enable='gte(t,0.12)'" # the chip in it is as loud as the blow, and sounded like a second one
hit strike-3 stone_strike_3 0.077 0.19 0.1 6
hit strike-4 stone_strike_4 0.068 0.29 0.1 6
hit strike-ring Stone_strike_gem 0.161 0.311 0.2 6.5
hit soil-1 Ground_digging 0.300  0.24 0.07 18
hit soil-2 Ground_digging 1.090 0.20 0.07 18
hit soil-3 Ground_digging 1.945 0.18 0.07 18
hit soil-4 Ground_digging 3.215 0.22 0.07 16
hit soil-5 Ground_digging 3.605 0.21 0.07 16
hit soil-6 Ground_digging 5.655 0.24 0.07 13
hit soil-7 Ground_digging 8.465 0.18 0.07 18
# both a little lower, so that they ring at the same D as the game (the second was a semitone higher)
hit seed-1 Seed_sow_1 0.010 0.15 0.08 15 "asetrate=47315,aresample=44100" # a second, softer tick follows at 0.25, left out
hit seed-2 Seed_sow_2 0.007 0.15 0.08 16 "asetrate=44743,aresample=44100"

# chalk, made to sound like wet clay until there are recordings of clay: slower and so lower, without the bright, dry part,
# and with the tap at the start held back and rounded off
C="asetrate=30000,aresample=44100,highpass=f=95,highpass=f=95,lowpass=f=650,lowpass=f=900,alimiter=level_in=20:limit=0.3:attack=3:release=40:level=0,lowpass=f=1100,afade=t=in:d=0.025,atrim=end=0.75"
hit write-1 Writing_short_1 0     0.60 0.25 0 "$C"
hit write-2 Writing_short_2 0.040 0.70 0.25 0 "$C"
hit write-3 Writing_short_3 0     0.75 0.25 0 "$C"
hit write-4 Writing_short_4 0     0.55 0.25 0 "$C"

# long sounds: compressed. the game blends the loops (fire, drone) into themselves
# name, recording, start, length, bits, clean-up
long(){ case $2 in *.*) file=$2;; *) file=$2.wav;; esac; ffmpeg -nostdin -v error -y -ss "$3" -t "$4" -i "sounds/$file" -af "$6" -ar 44100 -c:a libmp3lame -b:a "$5" -map_metadata -1 -fflags +bitexact "audio/$1.mp3"; }
long fire Fire_crackle 0.1 42 96k "volume=16dB,alimiter=limit=0.5:attack=1:release=40:level=0" &
long drone Drone 0.2 75.7 64k "asetrate=47616,aresample=44100" & # 0.8% lower, so its D is the D of the game
long gusts wind 0 16.7 96k "highpass=f=110,highpass=f=110" & # without the rumble of wind on the microphone
long breeze wind2 10 20 96k "anull" &
long wolf wolf 1.0 6.6 96k "highpass=f=120" &
long sprout Trees_grow_v2 4.797 4.803 96k "volume=14dB" & # the second half: eight beats, 0.6 seconds apart, with a roll at the end that leads on
long settle Trees_grow_continue 0 4.745 96k "volume=11dB" & # four slow beats, twice as far apart
long rain rain.mp3 20 10 96k "highpass=f=150" & # from Pixabay, whose license allows this
# one line without end: the two strokes in the recording, brought to the same level and joined without the pause between them
ffmpeg -nostdin -v error -y -i sounds/Writing_long.wav -filter_complex "[0]highpass=f=110,highpass=f=110,asplit[a][b];[a]atrim=1:3.2,asetpts=N/SR/TB,volume=29dB[c];[b]atrim=4:6.95,asetpts=N/SR/TB,volume=25dB[d];[c][d]acrossfade=d=0.3:c1=qsin:c2=qsin,asetrate=28000,aresample=44100,lowpass=f=600,lowpass=f=850,volume=8dB" \
 -ar 44100 -c:a libmp3lame -b:a 96k -map_metadata -1 -fflags +bitexact audio/chalk.mp3 &
long birds birds 5.2 8.8 96k "highpass=f=700,highpass=f=700" &
wait
