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

hit key computer_key_tap 0 0.3 0.06 0

# writing in clay: single drags, without the rumble and with less of the hiss at the top
C="highpass=f=150,highpass=f=150,highshelf=f=4500:g=-13,lowpass=f=4000,volume=4dB,alimiter=limit=0.4:attack=1:release=25:level=0"
hit write-1 writing_clay_1 0.235 0.50 0.12 26 "$C"
hit write-2 writing_clay_1 0.865 0.47 0.12 28 "$C"
hit write-3 writing_clay_1 1.445 0.40 0.12 29 "$C"
hit write-4 writing_clay_1 2.500 0.44 0.12 27 "$C"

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
long motif writing_repeat_motif 0 4.8 96k "volume=10dB" & # D A F E, one every 1.2 seconds: the key of the game and the pace of the beats above
long computers computers_motif 0 4.8 96k "anull" & # the same four notes, each twice, one every 0.6 seconds
long gears gears-spinning.mp3 0.42 6.4415 96k "highpass=f=80,volume=-6dB" & # from Pixabay too. the length makes the loop repeat in its own rhythm (see endless)
long drum Computer_drum_repeat 0 4.8 96k "anull" & # as long as the computers motif, and made to start together with it
long pluck Clay_writing_pluck 0.012 2.38 96k "volume=12dB" & # an F
long steam steam_2 0 4.8 96k "highpass=f=150,volume=18dB,afade=t=out:st=3.8:d=1" &
long rain rain.mp3 20 10 96k "highpass=f=150" & # from Pixabay, whose license allows this
# one line without end: the steady middles of the drags in all three takes, at the same level, blended into each other.
# twice, the second time a little lower, so that the repeat is harder to hear
# take, start, length, louder by (dB)
drags(){ cat <<'E'
1 0.36 0.30 28
3 2.25 0.33 27
2 2.20 0.45 28
1 0.98 0.28 28
3 1.26 0.24 30
2 0.78 0.22 30
3 3.42 0.24 27
1 2.08 0.28 32
2 0.16 0.26 27
3 2.84 0.24 27
E
}
line(){ in=; f=; n=0; for speed in 48000 44600; do while read -r t a l g; do
  in="$in -ss $a -t $l -i sounds/writing_clay_$t.wav"
  f="$f[$n]aformat=channel_layouts=mono,volume=${g}dB,asetrate=$speed,aresample=44100[s$n];"; n=$((n+1)); done <<E
$(drags)
E
 done
 last=s0; k=1; while [ $k -lt $n ]; do f="$f[$last][s$k]acrossfade=d=0.07:c1=qsin:c2=qsin[x$k];"; last=x$k; k=$((k+1)); done
 ffmpeg -nostdin -v error -y $in -filter_complex "$f[$last]$C" -ar 44100 -c:a libmp3lame -b:a 96k -map_metadata -1 -fflags +bitexact audio/drag.mp3; }
line &
long birds birds 5.2 8.8 96k "highpass=f=700,highpass=f=700" &
wait
