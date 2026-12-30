#!/bin/bash
arg="$1"
[[ "$arg" == play://* ]] && arg="${arg#play://}"
arg=$(printf '%b' "${arg//%/\\x}")
[[ -e "$arg" ]] || arg="$HOME/share/roms$arg"
set -- "$arg" "${@:2}"
# The browser fires play:// twice for one click at times: a second start of
# the same game within 10 s is dropped. Two RetroArch instances raced, one
# updated the core under the other, and both froze (EKA2L1, 3.12.2026).
{
  flock 9
  now=$(date +%s); last="${XDG_RUNTIME_DIR:-/tmp}/gameflix-play.last"
  if [[ -f "$last" ]] && read -r t u < "$last" && [[ "$u" == "$1" ]] && (( now - t < 10 )); then
    echo "Already starting $1"; exit 0
  fi
  printf '%s %s\n' "$now" "$1" > "$last"
} 9> "${XDG_RUNTIME_DIR:-/tmp}/gameflix-play.lock"
head "$1" > /dev/null 2>&1  # wakes a mounted archive; the bytes are not wanted
adresar=$(dirname "$1")
adresar2="${adresar##*/}"
case "$adresar/" in
*"/TIC-80/"*) core="tic80_libretro"; src="https://tic80.com/cart/";;
*"LowresNX/"*) core="lowresnx_libretro";;
*"/wasm4/"*) core="wasm4_libretro";;
*"PICO-8/"*) core="pico8 -run";;
*"Voxatron/"*) core="vox";;
*"/Lutro/"*) core="lutro_libretro"; src="https://buildbot.libretro.com/assets/cores/Lutro/";;
*"/ChaiLove/"*) core="chailove_libretro"; src="https://buildbot.libretro.com/assets/cores/ChaiLove/";;
*"/VaporSpec/"*) core="vaporspec_libretro"; src="https://buildbot.libretro.com/assets/cores/VaporSpec/";;
*"/scummvm/eXo/"*) core="scummvm_libretro"; ext="scummvm"; src="https://archive.org/download/eXoScummVM_v2/eXo/eXoScummVM/";;
*"/arduboy/NoIntro/"*) core="arduous_libretro"; src="https://archive.org/download/ni-roms/roms/Arduboy%20Inc%20-%20Arduboy.zip/";;
*"/arduboy/TOSEC/"*) core="arduous_libretro"; src="https://archive.org/download/tosec-main/Arduboy/Arduboy/Games/%5BARDUBOY%5D/Arduboy%20Arduboy%20-%20Games%20-%20%5BARDUBOY%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/arduboy/Demo/"*) core="arduous_libretro"; src="https://archive.org/download/tosec-main/Arduboy/Arduboy/Demos/Arduboy%20Arduboy%20-%20Demos%20%28TOSEC-v2024-01-15%29.zip/";;
*"/uzebox/MAME/"*) core="mame_libretro uzebox -cart"; src="https://archive.org/download/mame-sl/mame-sl/uzebox.zip/uzebox/";;
*"/commanderx16/Games/"*) core="x16emu_libretro"; ext="img"; src="https://archive.org/download/tosec-main/8-Bit%20Productions/Commander%20X16/Games/%5BIMG%5D/8-Bit%20Productions%20Commander%20X16%20-%20Games%20-%20%5BIMG%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/commanderx16/Demo/"*) core="x16emu_libretro"; ext="img"; src="https://archive.org/download/tosec-main/8-Bit%20Productions/Commander%20X16/Demos/8-Bit%20Productions%20Commander%20X16%20-%20Demos%20%28TOSEC-v2023-08-29%29.zip/";;
*"/vircon32/Vircon32/"*) core="vircon32_libretro"; src="https://archive.org/download/all_vircon32_roms_and_media/all_vircon32_roms_and_media/";;
*"/chip8/MAME/"*) core="mame_libretro d6800 -quik"; src="https://archive.org/download/mame-sl/mame-sl/chip8_quik.zip/chip8_quik/";;
*"/atari2600/ROMS/"*) core="stella_libretro"; src="https://archive.org/download/atari-2600-vcs-roms/ROMS/";;
*"/atari2600/NoIntro/"*) core="stella_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%202600.zip/";;
*"/atari2600/TOSEC/"*) core="stella_libretro"; src="https://archive.org/download/tosec-main/Atari/2600%20%26%20VCS/Games/Atari%202600%20%26%20VCS%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari2600/Homebrew/"*) core="stella_libretro"; src="https://archive.org/download/tosec-main/Atari/2600%20%26%20VCS/Homebrew/Games/AtariAge%20Design%20Contest/Atari%202600%20%26%20VCS%20-%20Homebrew%20-%20Games%20-%20AtariAge%20Design%20Contest%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atari2600/Applications/"*) core="stella_libretro"; src="https://archive.org/download/tosec-main/Atari/2600%20%26%20VCS/Applications/Atari%202600%20%26%20VCS%20-%20Applications%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atari2600/Educational/"*) core="stella_libretro"; src="https://archive.org/download/tosec-main/Atari/2600%20%26%20VCS/Educational/Atari%202600%20%26%20VCS%20-%20Educational%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari2600/Demo [A26]/"*) core="stella_libretro"; src="https://archive.org/download/tosec-main/Atari/2600%20%26%20VCS/Demos/%5BA26%5D/Atari%202600%20%26%20VCS%20-%20Demos%20-%20%5BA26%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/atari2600/Demo [BIN]/"*) core="stella_libretro"; src="https://archive.org/download/tosec-main/Atari/2600%20%26%20VCS/Demos/%5BBIN%5D/Atari%202600%20%26%20VCS%20-%20Demos%20-%20%5BBIN%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari2600/Demo [MP3]/"*) core="stella_libretro"; src="https://archive.org/download/tosec-main/Atari/2600%20%26%20VCS/Demos/%5BMP3%5D/Atari%202600%20%26%20VCS%20-%20Demos%20-%20%5BMP3%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/atari2600/MAME/"*) core="mame_libretro a2600 -cart"; src="https://archive.org/download/mame-sl/mame-sl/a2600.zip/a2600/";;
*"/atari2600/Cass MAME/"*) core="mame_libretro a2600 scharger -cass"; src="https://archive.org/download/mame-sl/mame-sl/a2600_cass.zip/a2600_cass/";;
*"/atari5200/NoIntro/"*) core="a5200_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%205200.zip/";;
*"/atari5200/TOSEC/"*) core="a5200_libretro"; src="https://archive.org/download/tosec-main/Atari/5200/Games/Atari%205200%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari5200/Homebrew/"*) core="a5200_libretro"; src="https://archive.org/download/tosec-main/Atari/5200/Homebrew/Games/Atari%205200%20-%20Homebrew%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari5200/App/"*) core="a5200_libretro"; src="https://archive.org/download/tosec-main/Atari/5200/Applications/Atari%205200%20-%20Applications%20%28TOSEC-v2022-12-21%29.zip/";;
*"/atari5200/Demo/"*) core="a5200_libretro"; src="https://archive.org/download/tosec-main/Atari/5200/Demos/Atari%205200%20-%20Demos%20%28TOSEC-v2021-07-25%29.zip/";;
*"/atari5200/MAME/"*) core="mame_libretro a5200 -cart"; src="https://archive.org/download/mame-sl/mame-sl/a5200.zip/a5200/";;
*"/atari7800/NoIntro/"*) core="prosystem_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%207800%20%28BIN%29.zip/";;
*"/atari7800/TOSEC/"*) core="prosystem_libretro"; src="https://archive.org/download/tosec-main/Atari/7800/Games/Atari%207800%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari7800/Homebrew/"*) core="prosystem_libretro"; src="https://archive.org/download/tosec-main/Atari/7800/Homebrew/Games/Atari%207800%20-%20Homebrew%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari7800/App/"*) core="prosystem_libretro"; src="https://archive.org/download/tosec-main/Atari/7800/Applications/Atari%207800%20-%20Applications%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atari7800/MAME/"*) core="mame_libretro a7800 -cart"; src="https://archive.org/download/mame-sl/mame-sl/a7800.zip/a7800/";;
*"/atari7800/NoIntro A78/"*) core="prosystem_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%207800%20%28A78%29.zip/";;
*"/atari800/NoIntro/"*) core="atari800_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%208-bit%20Family.zip/";;
*"/atari800/Games ATR/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Games/%5BATR%5D/Atari%208bit%20-%20Games%20-%20%5BATR%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari800/Games XEX/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Games/%5BXEX%5D/Atari%208bit%20-%20Games%20-%20%5BXEX%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari800/Games CAR/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Games/%5BCAR%5D/Atari%208bit%20-%20Games%20-%20%5BCAR%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari800/Games ATX/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Games/%5BATX%5D/Atari%208bit%20-%20Games%20-%20%5BATX%5D%20%28TOSEC-v2022-06-12%29.zip/";;
*"/atari800/Games CAS/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Games/%5BCAS%5D/Atari%208bit%20-%20Games%20-%20%5BCAS%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atari800/Compilations/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Compilations/Games/%5BATR%5D/Atari%208bit%20-%20Compilations%20-%20Games%20-%20%5BATR%5D%20%28TOSEC-v2023-08-29%29.zip/";;
*"/atari800/Applications/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Applications/%5BATR%5D/Atari%208bit%20-%20Applications%20-%20%5BATR%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atari800/Educational/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Compilations/Educational/%5BATR%5D/Atari%208bit%20-%20Compilations%20-%20Educational%20-%20%5BATR%5D%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atari800/Edu Comp [CAS]/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Compilations/Educational/%5BCAS%5D/Atari%208bit%20-%20Compilations%20-%20Educational%20-%20%5BCAS%5D%20%28TOSEC-v2012-07-18%29.zip/";;
*"/atari800/Demo Graphics/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Demos/Graphics/Atari%208bit%20-%20Demos%20-%20Graphics%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari800/Demo Music/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Demos/Music/Atari%208bit%20-%20Demos%20-%20Music%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari800/Demo [ATR]/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Demos/%5BATR%5D/Atari%208bit%20-%20Demos%20-%20%5BATR%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari800/Demo [XEX]/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Demos/%5BXEX%5D/Atari%208bit%20-%20Demos%20-%20%5BXEX%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atari800/Edu [ATR]/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Educational/%5BATR%5D/Atari%208bit%20-%20Educational%20-%20%5BATR%5D%20%28TOSEC-v2022-06-12%29.zip/";;
*"/atari800/Edu [ATX]/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Educational/%5BATX%5D/Atari%208bit%20-%20Educational%20-%20%5BATX%5D%20%28TOSEC-v2021-12-10%29.zip/";;
*"/atari800/Edu [BAS]/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Educational/%5BBAS%5D/Atari%208bit%20-%20Educational%20-%20%5BBAS%5D%20%28TOSEC-v2022-06-12%29.zip/";;
*"/atari800/Edu [BIN]/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Educational/%5BBIN%5D/Atari%208bit%20-%20Educational%20-%20%5BBIN%5D%20%28TOSEC-v2022-06-12%29.zip/";;
*"/atari800/Edu [CAS]/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Educational/%5BCAS%5D/Atari%208bit%20-%20Educational%20-%20%5BCAS%5D%20%28TOSEC-v2021-12-10%29.zip/";;
*"/atari800/Edu [XEX]/"*) core="atari800_libretro"; src="https://archive.org/download/tosec-main/Atari/8bit/Educational/%5BXEX%5D/Atari%208bit%20-%20Educational%20-%20%5BXEX%5D%20%28TOSEC-v2022-06-12%29.zip/";;
*"/atari800/MAME/"*) core="mame_libretro a800 -cart1"; src="https://archive.org/download/mame-sl/mame-sl/a800.zip/a800/";;
*"/atari800/Flop MAME/"*) core="mame_libretro a800 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/a800_flop.zip/a800_flop/";;
*"/xegs/MAME/"*) core="mame_libretro xegs -cart"; src="https://archive.org/download/mame-sl/mame-sl/xegs.zip/xegs/";;
*"/atarist/NoIntro/"*) core="hatari_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%20ST.zip/";;
*"/atarist/Games ST/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BST%5D/Atari%20ST%20-%20Games%20-%20%5BST%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atarist/Games STX/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BSTX%5D/Atari%20ST%20-%20Games%20-%20%5BSTX%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atarist/Compilations/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Games/%5BSTX%5D/Atari%20ST%20-%20Compilations%20-%20Games%20-%20%5BSTX%5D%20%28TOSEC-v2015-05-07%29.zip/";;
*"/atarist/Applications/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Applications/%5BIMG%5D/Atari%20ST%20-%20Applications%20-%20%5BIMG%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/atarist/Educational/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Educational/Atari%20ST%20-%20Compilations%20-%20Educational%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Demo [Multipart]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BMultipart%5D/Atari%20ST%20-%20Demos%20-%20%5BMultipart%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atarist/Demo [PRG]/"*) core="hatarib_libretro"; ext="prg"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BPRG%5D/Atari%20ST%20-%20Demos%20-%20%5BPRG%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atarist/Demo [STX]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BSTX%5D/Atari%20ST%20-%20Demos%20-%20%5BSTX%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Demo [ST]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BST%5D/Atari%20ST%20-%20Demos%20-%20%5BST%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atarist/Demo [TOS]/"*) core="hatarib_libretro"; ext="tos"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BTOS%5D/Atari%20ST%20-%20Demos%20-%20%5BTOS%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atarist/Edu [SCP]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Educational/%5BSCP%5D/Atari%20ST%20-%20Educational%20-%20%5BSCP%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Edu [STT]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Educational/%5BSTT%5D/Atari%20ST%20-%20Educational%20-%20%5BSTT%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Edu [STX]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Educational/%5BSTX%5D/Atari%20ST%20-%20Educational%20-%20%5BSTX%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Edu [ST]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Educational/%5BST%5D/Atari%20ST%20-%20Educational%20-%20%5BST%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Games IPF/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BIPF%5D/Atari%20ST%20-%20Games%20-%20%5BIPF%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Games DIM/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BDIM%5D/Atari%20ST%20-%20Games%20-%20%5BDIM%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Games PRG/"*) core="hatarib_libretro"; ext="prg"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BPRG%5D/Atari%20ST%20-%20Games%20-%20%5BPRG%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atarist/Games TOS/"*) core="hatarib_libretro"; ext="tos"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BTOS%5D/Atari%20ST%20-%20Games%20-%20%5BTOS%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atarist/Applications ST/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Applications/%5BST%5D/Atari%20ST%20-%20Applications%20-%20%5BST%5D%20%28TOSEC-v2024-04-20%29.zip/";;
*"/atarist/Applications STX/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Applications/%5BSTX%5D/Atari%20ST%20-%20Applications%20-%20%5BSTX%5D%20%28TOSEC-v2018-10-19%29.zip/";;
*"/atarist/Compilations Apps/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Applications/%5BST%5D/Atari%20ST%20-%20Compilations%20-%20Applications%20-%20%5BST%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/atarist/Compilations Demos/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Demos/Atari%20ST%20-%20Compilations%20-%20Demos%20%28TOSEC-v2015-05-07%29.zip/";;
*"/atarist/Compilations ST/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Games/%5BST%5D/Atari%20ST%20-%20Compilations%20-%20Games%20-%20%5BST%5D%20%28TOSEC-v2024-04-20%29.zip/";;
*"/atarist/Coverdisks/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Coverdisks/%5BST%5D/Atari%20ST%20-%20Coverdisks%20-%20%5BST%5D%20%28TOSEC-v2019-05-03%29.zip/";;
*"/atarist/Coverdisks IPF/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Coverdisks/%5BIPF%5D/Atari%20ST%20-%20Coverdisks%20-%20%5BIPF%5D%20%28TOSEC-v2019-05-03%29.zip/";;
*"/atarist/Diskmags/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Diskmags/%5BST%5D/Atari%20ST%20-%20Diskmags%20-%20%5BST%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Diskmags STX/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Diskmags/%5BSTX%5D/Atari%20ST%20-%20Diskmags%20-%20%5BSTX%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Edu [IPF]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Educational/%5BIPF%5D/Atari%20ST%20-%20Educational%20-%20%5BIPF%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/4U/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/4U/Atari%20ST%20-%20Collections%20-%204U%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/ACN/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/ACN/Atari%20ST%20-%20Collections%20-%20ACN%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Atari Inside/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Atari%20Inside/Atari%20ST%20-%20Collections%20-%20Atari%20Inside%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Atari Journal/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Atari%20Journal/Atari%20ST%20-%20Collections%20-%20Atari%20Journal%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Atari Magazin/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Atari%20Magazin/Atari%20ST%20-%20Collections%20-%20Atari%20Magazin%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Bitz/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Bitz/Atari%20ST%20-%20Collections%20-%20Bitz%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Budgie UK/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Budgie%20UK/Atari%20ST%20-%20Collections%20-%20Budgie%20UK%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Cobra/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Cobra/Atari%20ST%20-%20Collections%20-%20Cobra%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Delta Labs/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Delta%20Labs/Atari%20ST%20-%20Collections%20-%20Delta%20Labs%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Diverse/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Diverse/Atari%20ST%20-%20Collections%20-%20Diverse%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/FaST Club/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/FaST%20Club/Atari%20ST%20-%20Collections%20-%20FaST%20Club%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Floppyshop/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Floppyshop/Atari%20ST%20-%20Collections%20-%20Floppyshop%20%28TOSEC-v2011-03-07%29.zip/";;
*"/atarist/GFA Club/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/GFA%20Club/Atari%20ST%20-%20Collections%20-%20GFA%20Club%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Heim Special Line/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Heim%20Special%20Line/Atari%20ST%20-%20Collections%20-%20Heim%20Special%20Line%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Kontrast/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Kontrast/Atari%20ST%20-%20Collections%20-%20Kontrast%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Poolware/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Poolware/Atari%20ST%20-%20Collections%20-%20Poolware%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/ST Computer/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/ST%20Computer/Atari%20ST%20-%20Collections%20-%20ST%20Computer%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/ST Vision/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/ST%20Vision/Atari%20ST%20-%20Collections%20-%20ST%20Vision%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/XEST/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/XEST/Atari%20ST%20-%20Collections%20-%20XEST%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/MAME/"*) core="mame_libretro st -flop"; src="https://archive.org/download/mame-sl/mame-sl/st_flop.zip/st_flop/";;
*"/atarist/Cart MAME/"*) core="mame_libretro st -rom"; src="https://archive.org/download/mame-sl/mame-sl/st_cart.zip/st_cart/";;
*"/atarist/NoIntro/"*) core="hatari_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%20ST.zip/";;
*"/atarist/Games ST/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BST%5D/Atari%20ST%20-%20Games%20-%20%5BST%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atarist/Games STX/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BSTX%5D/Atari%20ST%20-%20Games%20-%20%5BSTX%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atarist/Compilations/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Games/%5BSTX%5D/Atari%20ST%20-%20Compilations%20-%20Games%20-%20%5BSTX%5D%20%28TOSEC-v2015-05-07%29.zip/";;
*"/atarist/Applications/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Applications/%5BIMG%5D/Atari%20ST%20-%20Applications%20-%20%5BIMG%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/atarist/Educational/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Educational/Atari%20ST%20-%20Compilations%20-%20Educational%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Demo [Multipart]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BMultipart%5D/Atari%20ST%20-%20Demos%20-%20%5BMultipart%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atarist/Demo [PRG]/"*) core="hatarib_libretro"; ext="prg"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BPRG%5D/Atari%20ST%20-%20Demos%20-%20%5BPRG%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atarist/Demo [STX]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BSTX%5D/Atari%20ST%20-%20Demos%20-%20%5BSTX%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Demo [ST]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BST%5D/Atari%20ST%20-%20Demos%20-%20%5BST%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atarist/Demo [TOS]/"*) core="hatarib_libretro"; ext="tos"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BTOS%5D/Atari%20ST%20-%20Demos%20-%20%5BTOS%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atarist/Edu [SCP]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Educational/%5BSCP%5D/Atari%20ST%20-%20Educational%20-%20%5BSCP%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Edu [STT]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Educational/%5BSTT%5D/Atari%20ST%20-%20Educational%20-%20%5BSTT%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Edu [STX]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Educational/%5BSTX%5D/Atari%20ST%20-%20Educational%20-%20%5BSTX%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Edu [ST]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Educational/%5BST%5D/Atari%20ST%20-%20Educational%20-%20%5BST%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Games IPF/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BIPF%5D/Atari%20ST%20-%20Games%20-%20%5BIPF%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Games DIM/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BDIM%5D/Atari%20ST%20-%20Games%20-%20%5BDIM%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Games PRG/"*) core="hatarib_libretro"; ext="prg"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BPRG%5D/Atari%20ST%20-%20Games%20-%20%5BPRG%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atarist/Games TOS/"*) core="hatarib_libretro"; ext="tos"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BTOS%5D/Atari%20ST%20-%20Games%20-%20%5BTOS%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atarist/Applications ST/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Applications/%5BST%5D/Atari%20ST%20-%20Applications%20-%20%5BST%5D%20%28TOSEC-v2024-04-20%29.zip/";;
*"/atarist/Applications STX/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Applications/%5BSTX%5D/Atari%20ST%20-%20Applications%20-%20%5BSTX%5D%20%28TOSEC-v2018-10-19%29.zip/";;
*"/atarist/Compilations Apps/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Applications/%5BST%5D/Atari%20ST%20-%20Compilations%20-%20Applications%20-%20%5BST%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/atarist/Compilations Demos/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Demos/Atari%20ST%20-%20Compilations%20-%20Demos%20%28TOSEC-v2015-05-07%29.zip/";;
*"/atarist/Compilations ST/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Games/%5BST%5D/Atari%20ST%20-%20Compilations%20-%20Games%20-%20%5BST%5D%20%28TOSEC-v2024-04-20%29.zip/";;
*"/atarist/Coverdisks/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Coverdisks/%5BST%5D/Atari%20ST%20-%20Coverdisks%20-%20%5BST%5D%20%28TOSEC-v2019-05-03%29.zip/";;
*"/atarist/Coverdisks IPF/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Coverdisks/%5BIPF%5D/Atari%20ST%20-%20Coverdisks%20-%20%5BIPF%5D%20%28TOSEC-v2019-05-03%29.zip/";;
*"/atarist/Diskmags/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Diskmags/%5BST%5D/Atari%20ST%20-%20Diskmags%20-%20%5BST%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Diskmags STX/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Diskmags/%5BSTX%5D/Atari%20ST%20-%20Diskmags%20-%20%5BSTX%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/Edu [IPF]/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Educational/%5BIPF%5D/Atari%20ST%20-%20Educational%20-%20%5BIPF%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/atarist/4U/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/4U/Atari%20ST%20-%20Collections%20-%204U%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/ACN/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/ACN/Atari%20ST%20-%20Collections%20-%20ACN%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Atari Inside/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Atari%20Inside/Atari%20ST%20-%20Collections%20-%20Atari%20Inside%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Atari Journal/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Atari%20Journal/Atari%20ST%20-%20Collections%20-%20Atari%20Journal%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Atari Magazin/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Atari%20Magazin/Atari%20ST%20-%20Collections%20-%20Atari%20Magazin%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Bitz/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Bitz/Atari%20ST%20-%20Collections%20-%20Bitz%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Budgie UK/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Budgie%20UK/Atari%20ST%20-%20Collections%20-%20Budgie%20UK%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Cobra/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Cobra/Atari%20ST%20-%20Collections%20-%20Cobra%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Delta Labs/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Delta%20Labs/Atari%20ST%20-%20Collections%20-%20Delta%20Labs%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Diverse/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Diverse/Atari%20ST%20-%20Collections%20-%20Diverse%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/FaST Club/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/FaST%20Club/Atari%20ST%20-%20Collections%20-%20FaST%20Club%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Floppyshop/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Floppyshop/Atari%20ST%20-%20Collections%20-%20Floppyshop%20%28TOSEC-v2011-03-07%29.zip/";;
*"/atarist/GFA Club/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/GFA%20Club/Atari%20ST%20-%20Collections%20-%20GFA%20Club%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Heim Special Line/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Heim%20Special%20Line/Atari%20ST%20-%20Collections%20-%20Heim%20Special%20Line%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Kontrast/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Kontrast/Atari%20ST%20-%20Collections%20-%20Kontrast%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/Poolware/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Poolware/Atari%20ST%20-%20Collections%20-%20Poolware%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/ST Computer/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/ST%20Computer/Atari%20ST%20-%20Collections%20-%20ST%20Computer%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/ST Vision/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/ST%20Vision/Atari%20ST%20-%20Collections%20-%20ST%20Vision%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/XEST/"*) core="hatari_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/XEST/Atari%20ST%20-%20Collections%20-%20XEST%20%28TOSEC-v2013-12-13%29.zip/";;
*"/atarist/MAME/"*) core="mame_libretro st -flop"; src="https://archive.org/download/mame-sl/mame-sl/st_flop.zip/st_flop/";;
*"/atarist/Cart MAME/"*) core="mame_libretro st -rom"; src="https://archive.org/download/mame-sl/mame-sl/st_cart.zip/st_cart/";;
*"/falcon/Games/"*) core="hatarib_libretro"; src="https://archive.org/download/atari-falcon_202301/Atari%20Falcon.zip/Atari%20Falcon/ARCHIVE/";;
*"/falcon/Demos/"*) core="hatarib_libretro"; src="https://archive.org/download/atari-falcon_202301/Atari%20Falcon.zip/Atari%20Falcon/ARCHIVE/";;
*"/falcon/TT/"*) core="hatarib_libretro"; src="https://archive.org/download/atari-tt/Atari%20TT.zip/Atari%20TT/tos306uk/";;
*"/falcon/PD Collection/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Collections/Falcon/Atari%20ST%20-%20Collections%20-%20Falcon%20%28TOSEC-v2013-12-13%29.zip/";;
*"/falcon/TOSEC Applications/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Applications/%5BST%5D/Atari%20ST%20-%20Applications%20-%20%5BST%5D%20%28TOSEC-v2024-04-20%29.zip/";;
*"/falcon/TOSEC Demos/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BST%5D/Atari%20ST%20-%20Demos%20-%20%5BST%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/falcon/TOSEC Diskmags/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Diskmags/%5BST%5D/Atari%20ST%20-%20Diskmags%20-%20%5BST%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/falcon/TOSEC Compilations/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Applications/%5BST%5D/Atari%20ST%20-%20Compilations%20-%20Applications%20-%20%5BST%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/falcon/TT Applications/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Applications/%5BST%5D/Atari%20ST%20-%20Applications%20-%20%5BST%5D%20%28TOSEC-v2024-04-20%29.zip/";;
*"/atariste/Games/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BST%5D/Atari%20ST%20-%20Games%20-%20%5BST%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atariste/Games STX/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Games/%5BSTX%5D/Atari%20ST%20-%20Games%20-%20%5BSTX%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/atariste/Demo [ST]/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BST%5D/Atari%20ST%20-%20Demos%20-%20%5BST%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atariste/Demo [TOS]/"*) core="hatarib_libretro"; ext="tos"; src="https://archive.org/download/tosec-main/Atari/ST/Demos/%5BTOS%5D/Atari%20ST%20-%20Demos%20-%20%5BTOS%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/atariste/Applications/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Applications/%5BST%5D/Atari%20ST%20-%20Applications%20-%20%5BST%5D%20%28TOSEC-v2024-04-20%29.zip/";;
*"/atariste/Compilations Apps/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Applications/%5BST%5D/Atari%20ST%20-%20Compilations%20-%20Applications%20-%20%5BST%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/atariste/Compilations Demos/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Demos/Atari%20ST%20-%20Compilations%20-%20Demos%20%28TOSEC-v2015-05-07%29.zip/";;
*"/atariste/Compilations/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Compilations/Games/%5BST%5D/Atari%20ST%20-%20Compilations%20-%20Games%20-%20%5BST%5D%20%28TOSEC-v2024-04-20%29.zip/";;
*"/atariste/Diskmags/"*) core="hatarib_libretro"; src="https://archive.org/download/tosec-main/Atari/ST/Diskmags/%5BST%5D/Atari%20ST%20-%20Diskmags%20-%20%5BST%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/jaguar/NoIntro/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%20Jaguar%20%28J64%29.zip/";;
*"/jaguar/Games J64/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/tosec-main/Atari/Jaguar/Games/%5BJ64%5D/Atari%20Jaguar%20-%20Games%20-%20%5BJ64%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/jaguar/Games ROM/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/tosec-main/Atari/Jaguar/Games/%5BROM%5D/Atari%20Jaguar%20-%20Games%20-%20%5BROM%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/jaguar/Demo [BIN]/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/tosec-main/Atari/Jaguar/Demos/%5BBIN%5D/Atari%20Jaguar%20-%20Demos%20-%20%5BBIN%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/jaguar/Demo [COF]/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/tosec-main/Atari/Jaguar/Demos/%5BCOF%5D/Atari%20Jaguar%20-%20Demos%20-%20%5BCOF%5D%20%28TOSEC-v2018-07-01%29.zip/";;
*"/jaguar/Demo [J64]/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/tosec-main/Atari/Jaguar/Demos/%5BJ64%5D/Atari%20Jaguar%20-%20Demos%20-%20%5BJ64%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/jaguar/Demo [JAG]/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/tosec-main/Atari/Jaguar/Demos/%5BJAG%5D/Atari%20Jaguar%20-%20Demos%20-%20%5BJAG%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/jaguar/Demo [ROM]/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/tosec-main/Atari/Jaguar/Demos/%5BROM%5D/Atari%20Jaguar%20-%20Demos%20-%20%5BROM%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/jaguar/MAME/"*) core="mame_libretro jaguar -cart"; src="https://archive.org/download/mame-sl/mame-sl/jaguar.zip/jaguar/";;
*"/jaguar/NoIntro ABS/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%20Jaguar%20%28ABS%29.zip/";;
*"/jaguar/NoIntro COF/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%20Jaguar%20%28COF%29.zip/";;
*"/jaguar/NoIntro JAG/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%20Jaguar%20%28JAG%29.zip/";;
*"/jaguar/NoIntro ROM/"*) core="virtualjaguar_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%20Jaguar%20%28ROM%29.zip/";;
*"/jaguarcd/Redump/"*) core="virtualjaguar_libretro"; ext="cue"; src="https://archive.org/download/atari-jaguarcd-redump/";;
*"/jaguarcd/NonRedump/"*) core="virtualjaguar_libretro"; ext="cdi"; src="https://archive.org/download/non-redump_atari-jaguar-cd/";;
*"/lynx/NoIntro/"*) core="mednafen_lynx_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%20Lynx%20%28LYX%29.zip/";;
*"/lynx/TOSEC/"*) core="mednafen_lynx_libretro"; src="https://archive.org/download/tosec-main/Atari/Lynx/Compilations/Games/%5BLNX%5D/Atari%20Lynx%20-%20Compilations%20-%20Games%20-%20%5BLNX%5D%20%28TOSEC-v2022-06-08%29.zip/";;
*"/lynx/Demo [LNX]/"*) core="mednafen_lynx_libretro"; src="https://archive.org/download/tosec-main/Atari/Lynx/Demos/%5BLNX%5D/Atari%20Lynx%20-%20Demos%20-%20%5BLNX%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/lynx/Demo [Multipart]/"*) core="mednafen_lynx_libretro"; src="https://archive.org/download/tosec-main/Atari/Lynx/Demos/%5BMultipart%5D/Atari%20Lynx%20-%20Demos%20-%20%5BMultipart%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/lynx/MAME/"*) core="mame_libretro lynx -cart"; ext="bin"; src="https://archive.org/download/mame-sl/mame-sl/lynx.zip/lynx/";;
*"/lynx/NoIntro LNX/"*) core="mednafen_lynx_libretro"; src="https://archive.org/download/ni-roms/roms/Atari%20-%20Lynx%20%28LNX%29.zip/";;
*"/atarivcs/Store/"*) core="atarivcs"; src="https://archive.org/download/atari-vcs-complete-store-archive-2026/Atari-VCS-Software/games/";;
*"/apple1/TOSEC/"*) core="mame_libretro apple1 -gameflix_lua apple1 -cass"; src="https://archive.org/download/tosec-main/Apple/1/Games/Apple%201%20-%20Games%20%28TOSEC-v2023-08-29%29.zip/";;
*"/apple1/App/"*) core="mame_libretro apple1 -gameflix_lua apple1 -cass"; src="https://archive.org/download/tosec-main/Apple/1/Applications/Apple%201%20-%20Applications%20%28TOSEC-v2023-08-29%29.zip/";;
*"/apple1/Demo/"*) core="mame_libretro apple1 -gameflix_lua apple1 -cass"; src="https://archive.org/download/tosec-main/Apple/1/Demos/Apple%201%20-%20Demos%20%28TOSEC-v2023-08-29%29.zip/";;
*"/apple1/MAME/"*) core="mame_libretro apple1 -gameflix_lua apple1 -cass"; src="https://archive.org/download/mame-sl/mame-sl/apple1.zip/apple1/";;
*"/apple2/Compilations/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Compilations/Games/Homemade/Apple%20II%20-%20Compilations%20-%20Games%20-%20Homemade%20%28TOSEC-v2024-07-03%29.zip/";;
*"/apple2/Educational/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Compilations/Educational/%5BA2R%5D/Apple%20II%20-%20Compilations%20-%20Educational%20-%20%5BA2R%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/apple2/Applications/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Applications/%5B2MG%5D/Apple%20II%20-%20Applications%20-%20%5B2MG%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/apple2/Edu Comp [DSK]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Compilations/Educational/%5BDSK%5D/Apple%20II%20-%20Compilations%20-%20Educational%20-%20%5BDSK%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/apple2/Edu Comp [EDD]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Compilations/Educational/%5BEDD%5D/Apple%20II%20-%20Compilations%20-%20Educational%20-%20%5BEDD%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/apple2/Edu Comp [WOZ]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Compilations/Educational/%5BWOZ%5D/Apple%20II%20-%20Compilations%20-%20Educational%20-%20%5BWOZ%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/apple2/Demo [AIF]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Demos/%5BAIF%5D/Apple%20II%20-%20Demos%20-%20%5BAIF%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/apple2/Demo [DSK]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Demos/%5BDSK%5D/Apple%20II%20-%20Demos%20-%20%5BDSK%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/apple2/Demo [NIB]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Demos/%5BNIB%5D/Apple%20II%20-%20Demos%20-%20%5BNIB%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/apple2/Demo [PO]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Demos/%5BPO%5D/Apple%20II%20-%20Demos%20-%20%5BPO%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/apple2/Demo [WAV]/"*) core="mame_libretro apple2ee -cass"; src="https://archive.org/download/tosec-main/Apple/II/Demos/%5BWAV%5D/Apple%20II%20-%20Demos%20-%20%5BWAV%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/apple2/Demo [WOZ]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Demos/%5BWOZ%5D/Apple%20II%20-%20Demos%20-%20%5BWOZ%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/apple2/Edu [2MG]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Educational/%5B2MG%5D/Apple%20II%20-%20Educational%20-%20%5B2MG%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/apple2/Edu [A2R]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Educational/%5BA2R%5D/Apple%20II%20-%20Educational%20-%20%5BA2R%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/apple2/Edu [DSK]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Educational/%5BDSK%5D/Apple%20II%20-%20Educational%20-%20%5BDSK%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/apple2/Edu [EDD]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Educational/%5BEDD%5D/Apple%20II%20-%20Educational%20-%20%5BEDD%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/apple2/Edu [NIB]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Educational/%5BNIB%5D/Apple%20II%20-%20Educational%20-%20%5BNIB%5D%20%28TOSEC-v2023-08-29%29.zip/";;
*"/apple2/Edu [WAV]/"*) core="mame_libretro apple2ee -cass"; src="https://archive.org/download/tosec-main/Apple/II/Educational/%5BWAV%5D/Apple%20II%20-%20Educational%20-%20%5BWAV%5D%20%28TOSEC-v2023-10-03%29.zip/";;
*"/apple2/Edu [WOZ]/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/tosec-main/Apple/II/Educational/%5BWOZ%5D/Apple%20II%20-%20Educational%20-%20%5BWOZ%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/apple2/Cracked MAME/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/mame-sl/mame-sl/apple2_flop_clcracked.zip/apple2_flop_clcracked/";;
*"/apple2/Misc MAME/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/mame-sl/mame-sl/apple2_flop_misc.zip/apple2_flop_misc/";;
*"/apple2/Orig MAME/"*) core="mame_libretro apple2ee -flop1"; src="https://archive.org/download/mame-sl/mame-sl/apple2_flop_orig.zip/apple2_flop_orig/";;
*"/apple2/Cass MAME/"*) core="mame_libretro apple2ee -cass"; src="https://archive.org/download/mame-sl/mame-sl/apple2_cass.zip/apple2_cass/";;
*"/apple2gs/eXo/"*) core="mame_libretro apple2gs -gameflix_exoiigs"; src="https://archive.org/download/eXoAppleIIGS/eXo/eXoAppleIIGS/";;
*"/apple2gs/2MG/"*) core="mame_libretro apple2gs -flop3"; src="https://archive.org/download/tosec-main/Apple/IIGS/Compilations/Games/Apple%20IIGS%20-%20Compilations%20-%20Games%20%28TOSEC-v2023-06-14%29.zip/";;
*"/apple2gs/Edu/"*) core="mame_libretro apple2gs -flop3"; src="https://archive.org/download/tosec-main/Apple/IIGS/Educational/%5B2MG%5D/Apple%20IIGS%20-%20Educational%20-%20%5B2MG%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/apple2gs/App/"*) core="mame_libretro apple2gs -flop3"; src="https://archive.org/download/tosec-main/Apple/IIGS/Applications/%5B2MG%5D/Apple%20IIGS%20-%20Applications%20-%20%5B2MG%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/apple2gs/Demo [2MG]/"*) core="mame_libretro apple2gs -flop3"; src="https://archive.org/download/tosec-main/Apple/IIGS/Demos/%5B2MG%5D/Apple%20IIGS%20-%20Demos%20-%20%5B2MG%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/apple2gs/Demo [PO]/"*) core="mame_libretro apple2gs -flop1"; src="https://archive.org/download/tosec-main/Apple/IIGS/Demos/%5BPO%5D/Apple%20IIGS%20-%20Demos%20-%20%5BPO%5D%20%28TOSEC-v2023-08-29%29.zip/";;
*"/apple2gs/Edu [A2R]/"*) core="mame_libretro apple2gs -flop3"; src="https://archive.org/download/tosec-main/Apple/IIGS/Educational/%5BA2R%5D/Apple%20IIGS%20-%20Educational%20-%20%5BA2R%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/apple2gs/Edu [PO]/"*) core="mame_libretro apple2gs -flop1"; src="https://archive.org/download/tosec-main/Apple/IIGS/Educational/%5BPO%5D/Apple%20IIGS%20-%20Educational%20-%20%5BPO%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/apple2gs/Edu [WOZ]/"*) core="mame_libretro apple2gs -flop3"; src="https://archive.org/download/tosec-main/Apple/IIGS/Educational/%5BWOZ%5D/Apple%20IIGS%20-%20Educational%20-%20%5BWOZ%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/apple2gs/Cracked MAME/"*) core="mame_libretro apple2gs -flop3"; src="https://archive.org/download/mame-sl/mame-sl/apple2gs_flop_clcracked.zip/apple2gs_flop_clcracked/";;
*"/apple2gs/Misc MAME/"*) core="mame_libretro apple2gs -flop3"; src="https://archive.org/download/mame-sl/mame-sl/apple2gs_flop_misc.zip/apple2gs_flop_misc/";;
*"/apple2gs/Orig MAME/"*) core="mame_libretro apple2gs -flop3"; src="https://archive.org/download/mame-sl/mame-sl/apple2gs_flop_orig.zip/apple2gs_flop_orig/";;
*"/apple3/TOSEC/"*) core="mame_libretro apple3 -flop1"; src="https://archive.org/download/tosec-main/Apple/III/Games/Apple%20III%20-%20Games%20%28TOSEC-v2023-08-29%29.zip/";;
*"/apple3/Applications/"*) core="mame_libretro apple3 -flop1"; src="https://archive.org/download/tosec-main/Apple/III/Applications/%5BDSK%5D/Apple%20III%20-%20Applications%20-%20%5BDSK%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/apple3/WAP PD/"*) core="mame_libretro apple3 -flop1"; src="https://archive.org/download/tosec-main/Apple/III/Collections/WAP%20III%20SIG%20Public%20Domain%20Library/Apple%20III%20-%20Collections%20-%20WAP%20III%20SIG%20Public%20Domain%20Library%20%28TOSEC-v2012-08-27%29.zip/";;
*"/apple3/Demo/"*) core="mame_libretro apple3 -flop1"; src="https://archive.org/download/tosec-main/Apple/III/Demos/Apple%20III%20-%20Demos%20%28TOSEC-v2023-08-29%29.zip/";;
*"/apple3/Edu/"*) core="mame_libretro apple3 -flop1"; src="https://archive.org/download/tosec-main/Apple/III/Educational/Apple%20III%20-%20Educational%20%28TOSEC-v2025-01-15%29.zip/";;
*"/apple3/MAME/"*) core="mame_libretro apple3 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/apple3.zip/apple3/";;
*"/lisa/Applications/"*) core="mame_libretro lisa -flop1"; src="https://archive.org/download/tosec-main/Apple/Lisa/Applications/%5BA2R%5D/Apple%20Lisa%20-%20Applications%20-%20%5BA2R%5D%20%28TOSEC-v2022-12-21%29.zip/";;
*"/lisa/MAME/"*) core="mame_libretro lisa -flop1"; src="https://archive.org/download/mame-sl/mame-sl/lisa.zip/lisa/";;
*"/macintosh/Flop MAME/"*) core="mame_libretro macse -flop1"; src="https://archive.org/download/mame-sl/mame-sl/mac_flop.zip/mac_flop/";;
*"/macintosh/Orig MAME/"*) core="mame_libretro macclasc -gameflix_lua macopen -flop1"; src="https://archive.org/download/mame-sl/mame-sl/mac_flop_orig.zip/mac_flop_orig/";;
*"/macintosh/Cracked MAME/"*) core="mame_libretro macse -flop1"; src="https://archive.org/download/mame-sl/mame-sl/mac_flop_clcracked.zip/mac_flop_clcracked/";;
*"/macintosh/HDflop MAME/"*) core="mame_libretro macse -flop1"; src="https://archive.org/download/mame-sl/mame-sl/mac_hdflop.zip/mac_hdflop/";;
*"/macintosh/HDD CHD/"*) core="mame_libretro macse -hard"; src="https://archive.org/download/mame-software-list-chds-2/mac_hdd/";;
*"/macintosh/Games/"*) core="mame_libretro macse -flop1"; src="https://archive.org/download/tosec-main/Apple/Macintosh/Games/%5BDSK%5D/Apple%20Macintosh%20-%20Games%20-%20%5BDSK%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/macintosh/Redump CD/"*) core="livadix_libretro macintosh_auto"; ext="cue"; src="https://archive.org/download/apple-macintosh-redump-2/";;
*"/zx80/MAME/"*) core="mame_libretro zx80 -gameflix_tape 'W\n|R\n|4|2' -cass"; src="https://archive.org/download/mame-sl/mame-sl/zx80_cass.zip/zx80_cass/";;
*"/zx80/TOSEC/"*) core="mame_libretro zx80 -gameflix_tape 'W\n|R\n|4|2' -cass"; src="https://archive.org/download/tosec-main/Sinclair/ZX80/Games/Sinclair%20ZX80%20-%20Games%20%28TOSEC-v2021-07-25%29.zip/";;
*"/zx81/TOSEC/"*) core="81_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX81/Games/%5BMultipart%5D/Sinclair%20ZX81%20-%20Games%20-%20%5BMultipart%5D%20%28TOSEC-v2011-09-24%29.zip/";;
*"/zx81/App/"*) core="81_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX81/Applications/%5BMultipart%5D/Sinclair%20ZX81%20-%20Applications%20-%20%5BMultipart%5D%20%28TOSEC-v2011-09-24%29.zip/";;
*"/zx81/Demo [P]/"*) core="81_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX81/Demos/%5BP%5D/Sinclair%20ZX81%20-%20Demos%20-%20%5BP%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/zx81/Edu/"*) core="81_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX81/Educational/Sinclair%20ZX81%20-%20Educational%20%28TOSEC-v2011-09-24%29.zip/";;
*"/zx81/MAME/"*) core="mame_libretro zx81 -autoboot_command 'J\"\"\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/zx81_cass.zip/zx81_cass/";;
*"/zxspectrum/Compilations/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Compilations/Games/%5B%24B%5D/Sinclair%20ZX%20Spectrum%20-%20Compilations%20-%20Games%20-%20%5B%24B%5D%20%28TOSEC-v2011-09-24%29.zip/";;
*"/zxspectrum/Educational/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Compilations/Educational/%5BTAP%5D/Sinclair%20ZX%20Spectrum%20-%20Compilations%20-%20Educational%20-%20%5BTAP%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Applications/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Applications/%5B%24B%5D/Sinclair%20ZX%20Spectrum%20-%20Applications%20-%20%5B%24B%5D%20%28TOSEC-v2011-09-24%29.zip/";;
*"/zxspectrum/Edu Comp [TRD]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Compilations/Educational/%5BTRD%5D/Sinclair%20ZX%20Spectrum%20-%20Compilations%20-%20Educational%20-%20%5BTRD%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Edu Comp [TZX]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Compilations/Educational/%5BTZX%5D/Sinclair%20ZX%20Spectrum%20-%20Compilations%20-%20Educational%20-%20%5BTZX%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Edu Comp [Z80]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Compilations/Educational/%5BZ80%5D/Sinclair%20ZX%20Spectrum%20-%20Compilations%20-%20Educational%20-%20%5BZ80%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Demo [\$B]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5B%24B%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5B%24B%5D%20%28TOSEC-v2011-09-24%29.zip/";;
*"/zxspectrum/Demo [\$C]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5B%24C%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5B%24C%5D%20%28TOSEC-v2011-09-24%29.zip/";;
*"/zxspectrum/Demo [\$M]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5B%24M%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5B%24M%5D%20%28TOSEC-v2011-09-24%29.zip/";;
*"/zxspectrum/Demo [BIN]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BBIN%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BBIN%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/zxspectrum/Demo [DSK]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BDSK%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BDSK%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Demo [FDI]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BFDI%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BFDI%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Demo [Multipart]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BMultipart%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BMultipart%5D%20%28TOSEC-v2011-09-24%29.zip/";;
*"/zxspectrum/Demo [SCL]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BSCL%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BSCL%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Demo [SNA]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BSNA%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BSNA%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Demo [SPG]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BSPG%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BSPG%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Demo [SP]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BSP%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BSP%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Demo [TAP]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BTAP%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BTAP%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/zxspectrum/Demo [TRD]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BTRD%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BTRD%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Demo [TZX]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BTZX%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BTZX%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Demo [Z80]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Demos/%5BZ80%5D/Sinclair%20ZX%20Spectrum%20-%20Demos%20-%20%5BZ80%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Edu [D40]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Educational/%5BD40%5D/Sinclair%20ZX%20Spectrum%20-%20Educational%20-%20%5BD40%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Edu [D80]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Educational/%5BD80%5D/Sinclair%20ZX%20Spectrum%20-%20Educational%20-%20%5BD80%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Edu [DSK]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Educational/%5BDSK%5D/Sinclair%20ZX%20Spectrum%20-%20Educational%20-%20%5BDSK%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Edu [SCL]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Educational/%5BSCL%5D/Sinclair%20ZX%20Spectrum%20-%20Educational%20-%20%5BSCL%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Edu [SZX]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Educational/%5BSZX%5D/Sinclair%20ZX%20Spectrum%20-%20Educational%20-%20%5BSZX%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Edu [TAP]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Educational/%5BTAP%5D/Sinclair%20ZX%20Spectrum%20-%20Educational%20-%20%5BTAP%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Edu [TRD]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Educational/%5BTRD%5D/Sinclair%20ZX%20Spectrum%20-%20Educational%20-%20%5BTRD%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Edu [TZX]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Educational/%5BTZX%5D/Sinclair%20ZX%20Spectrum%20-%20Educational%20-%20%5BTZX%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/Edu [Z80]/"*) core="fuse_libretro"; src="https://archive.org/download/tosec-main/Sinclair/ZX%20Spectrum/Educational/%5BZ80%5D/Sinclair%20ZX%20Spectrum%20-%20Educational%20-%20%5BZ80%5D%20%28TOSEC-v2023-06-10%29.zip/";;
*"/zxspectrum/MAME/"*) core="mame_libretro spectrum -gameflix_lua spec -cass"; src="https://archive.org/download/mame-sl/mame-sl/spectrum_cass.zip/spectrum_cass/";;
*"/zxspectrum/Cass MAME/"*) core="mame_libretro ts2068 -autoboot_command 'J\"\"\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/timex_cass.zip/timex_cass/";;
*"/zxspectrum/Beta Disc MAME/"*) core="mame_libretro pentagon -flop1"; src="https://archive.org/download/mame-sl/mame-sl/spectrum_betadisc_flop.zip/spectrum_betadisc_flop/";;
*"/zxspectrum/Opus Flop MAME/"*) core="mame_libretro spec128 -exp opus -flop1"; src="https://archive.org/download/mame-sl/mame-sl/spectrum_flop_opus.zip/spectrum_flop_opus/";;
*"/zxspectrum/Cart MAME/"*) core="mame_libretro specpls3 -cart"; src="https://archive.org/download/mame-sl/mame-sl/spectrum_cart.zip/spectrum_cart/";;
*"/zxspectrum/MGT Flop MAME/"*) core="mame_libretro spec128 -exp plusd -flop1"; src="https://archive.org/download/mame-sl/mame-sl/spectrum_mgt_flop.zip/spectrum_mgt_flop/";;
*"/zxspectrum/TS-2068 Dock MAME/"*) core="mame_libretro ts2068 -cart"; src="https://archive.org/download/mame-sl/mame-sl/timex_dock.zip/timex_dock/";;
*"/zxspectrum/Pentagon Cass MAME/"*) core="mame_libretro pentagon -gameflix_tape '\n||3' -cass"; src="https://archive.org/download/mame-sl/mame-sl/pentagon_cass.zip/pentagon_cass/";;
*"/specpls3/MAME/"*) core="mame_libretro specpls3 -flop"; src="https://archive.org/download/mame-sl/mame-sl/specpls3_flop.zip/specpls3_flop/";;
*"/ql/Demos MDV/"*) core="mame_libretro ql -gameflix_lua qlrun -gameflix_nomedia"; ext="bas"; src="https://archive.org/download/tosec-main/Sinclair/QL/Demos/%5BBAS%5D/Sinclair%20QL%20-%20Demos%20-%20%5BBAS%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/ql/Demo [MDV]/"*) core="mame_libretro ql -gameflix_lua qlrun -utap1"; ext="mdv"; src="https://archive.org/download/tosec-main/Sinclair/QL/Demos/%5BMDV%5D/Sinclair%20QL%20-%20Demos%20-%20%5BMDV%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/ql/Cass MAME/"*) core="mame_libretro ql -autoboot_command 'BOOT\n' -autoboot_delay 5 -utap1"; src="https://archive.org/download/mame-sl/mame-sl/ql_cass.zip/ql_cass/";;
*"/ql/Cart MAME/"*) core="mame_libretro ql -cart"; src="https://archive.org/download/mame-sl/mame-sl/ql_cart.zip/ql_cart/";;
*"/ql/Flop MAME/"*) core="mame_libretro ql -exp trump -flop"; src="https://archive.org/download/mame-sl/mame-sl/ql_flop.zip/ql_flop/";;
*"/jupace/MAME/"*) core="mame_libretro jupace -ramsize 48K -gameflix_tape 'load\n||5||0.15||usage' -cass"; src="https://archive.org/download/mame-sl/mame-sl/jupace_cass.zip/jupace_cass/";;
*"/jupace/Snap MAME/"*) core="mame_libretro jupace -dump"; src="https://archive.org/download/mame-sl/mame-sl/jupace_snap.zip/jupace_snap/";;
*"/jupace/TOSEC/"*) core="mame_libretro jupace -ramsize 48K -dump"; src="https://archive.org/download/tosec-main/Jupiter%20Cantab/Jupiter%20Ace/Games/%5BACE%5D/Jupiter%20Cantab%20Jupiter%20Ace%20-%20Games%20-%20%5BACE%5D%20%28TOSEC-v2014-08-11%29.zip/";;
*"/jupace/App/"*) core="mame_libretro jupace -ramsize 48K -dump"; src="https://archive.org/download/tosec-main/Jupiter%20Cantab/Jupiter%20Ace/Applications/%5BACE%5D/Jupiter%20Cantab%20Jupiter%20Ace%20-%20Applications%20-%20%5BACE%5D%20%28TOSEC-v2014-04-10%29.zip/";;
*"/jupace/Demo/"*) core="mame_libretro jupace -ramsize 48K -dump"; src="https://archive.org/download/tosec-main/Jupiter%20Cantab/Jupiter%20Ace/Demos/%5BACE%5D/Jupiter%20Cantab%20Jupiter%20Ace%20-%20Demos%20-%20%5BACE%5D%20%28TOSEC-v2014-04-10%29.zip/";;
*"/jupace/Edu/"*) core="mame_libretro jupace -ramsize 48K -dump"; src="https://archive.org/download/tosec-main/Jupiter%20Cantab/Jupiter%20Ace/Educational/%5BACE%5D/Jupiter%20Cantab%20Jupiter%20Ace%20-%20Educational%20-%20%5BACE%5D%20%28TOSEC-v2014-04-10%29.zip/";;
*"/jupace/Compilations/"*) core="mame_libretro jupace -ramsize 48K -dump"; src="https://archive.org/download/tosec-main/Jupiter%20Cantab/Jupiter%20Ace/Compilations/Games/%5BACE%5D/Jupiter%20Cantab%20Jupiter%20Ace%20-%20Compilations%20-%20Games%20-%20%5BACE%5D%20%28TOSEC-v2014-08-11%29.zip/";;
*"/jupace/Compilations App/"*) core="mame_libretro jupace -ramsize 48K -dump"; src="https://archive.org/download/tosec-main/Jupiter%20Cantab/Jupiter%20Ace/Compilations/Applications/%5BACE%5D/Jupiter%20Cantab%20Jupiter%20Ace%20-%20Compilations%20-%20Applications%20-%20%5BACE%5D%20%28TOSEC-v2014-04-10%29.zip/";;
*"/jupace/Compilations Demo/"*) core="mame_libretro jupace -ramsize 48K -dump"; src="https://archive.org/download/tosec-main/Jupiter%20Cantab/Jupiter%20Ace/Compilations/Demos/%5BACE%5D/Jupiter%20Cantab%20Jupiter%20Ace%20-%20Compilations%20-%20Demos%20-%20%5BACE%5D%20%28TOSEC-v2014-04-10%29.zip/";;
*"/z88/MAME/"*) core="mame_libretro z88 -cart1"; src="https://archive.org/download/mame-sl/mame-sl/z88_cart.zip/z88_cart/";;
*"/amstradcpc/Games DSK/"*) core="cap32_libretro"; src="https://archive.org/download/tosec-main/Amstrad/CPC/Games/%5BDSK%5D/Amstrad%20CPC%20-%20Games%20-%20%5BDSK%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/amstradcpc/Compilations DSK/"*) core="cap32_libretro"; src="https://archive.org/download/tosec-main/Amstrad/CPC/Compilations/Games/%5BDSK%5D/Amstrad%20CPC%20-%20Compilations%20-%20Games%20-%20%5BDSK%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/amstradcpc/App/"*) core="cap32_libretro"; src="https://archive.org/download/tosec-main/Amstrad/CPC/Applications/%5BBIN%5D/Amstrad%20CPC%20-%20Applications%20-%20%5BBIN%5D%20%28TOSEC-v2014-10-28%29.zip/";;
*"/amstradcpc/Demo [CDT]/"*) core="cap32_libretro"; src="https://archive.org/download/tosec-main/Amstrad/CPC/Demos/%5BCDT%5D/Amstrad%20CPC%20-%20Demos%20-%20%5BCDT%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/amstradcpc/Demo [DSK]/"*) core="cap32_libretro"; src="https://archive.org/download/tosec-main/Amstrad/CPC/Demos/%5BDSK%5D/Amstrad%20CPC%20-%20Demos%20-%20%5BDSK%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/amstradcpc/Edu/"*) core="cap32_libretro"; src="https://archive.org/download/tosec-main/Amstrad/CPC/Educational/Amstrad%20CPC%20-%20Educational%20%28TOSEC-v2025-01-15%29.zip/";;
*"/amstradcpc/Cass MAME/"*) core="mame_libretro cpc464 -autoboot_command 'RUN\"\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/cpc_cass.zip/cpc_cass/";;
*"/amstradcpc/Flop MAME/"*) core="mame_libretro cpc6128 -gameflix_tape 'RUN\"DISC\n||3|1|||cpc' -flop1"; src="https://archive.org/download/mame-sl/mame-sl/cpc_flop.zip/cpc_flop/";;
*"/gx4000/TOSEC/"*) core="cap32_libretro"; src="https://archive.org/download/tosec-main/Amstrad/GX4000/Games/Amstrad%20GX4000%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/gx4000/Demo/"*) core="cap32_libretro"; src="https://archive.org/download/tosec-main/Amstrad/GX4000/Demos/Amstrad%20GX4000%20-%20Demos%20%28TOSEC-v2022-06-08%29.zip/";;
*"/gx4000/MAME/"*) core="mame_libretro gx4000 -cart"; src="https://archive.org/download/mame-sl/mame-sl/gx4000.zip/gx4000/";;
*"/pcw/MAME/"*) core="mame_libretro pcw8256 -flop"; src="https://archive.org/download/mame-sl/mame-sl/pcw.zip/pcw/";;
*"/pet/TOSEC/"*) core="vice_xpet_libretro"; src="https://archive.org/download/tosec-main/Commodore/PET/Compilations/Games/Commodore%20PET%20-%20Compilations%20-%20Games%20%28TOSEC-v2011-10-06%29.zip/";;
*"/pet/MAME/"*) core="mame_libretro pet2001n -ramsize 32k -gameflix_tape 'LOAD\n|RUN\n|4||||usage' -cass1"; src="https://archive.org/download/mame-sl/mame-sl/pet_cass.zip/pet_cass/";;
*"/pet/Flop MAME/"*) core="mame_libretro pet2001n -flop1"; src="https://archive.org/download/mame-sl/mame-sl/pet_flop.zip/pet_flop/";;
*"/pet/ROM MAME/"*) core="mame_libretro pet2001n -rom"; src="https://archive.org/download/mame-sl/mame-sl/pet_rom.zip/pet_rom/";;
*"/pet/Quik MAME/"*) core="mame_libretro pet2001n -quik"; src="https://archive.org/download/mame-sl/mame-sl/pet_quik.zip/pet_quik/";;
*"/cplus4/NoIntro/"*) core="vice_xplus4_libretro"; src="https://archive.org/download/ni-roms/roms/Commodore%20-%20Plus-4.zip/";;
*"/cplus4/PRG/"*) core="vice_xplus4_libretro"; src="https://archive.org/download/tosec-main/Commodore/C16%2C%20C116%20%26%20Plus-4/Games/%5BPRG%5D/Commodore%20C16%2C%20C116%20%26%20Plus-4%20-%20Games%20-%20%5BPRG%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/cplus4/TAP/"*) core="vice_xplus4_libretro"; src="https://archive.org/download/tosec-main/Commodore/C16%2C%20C116%20%26%20Plus-4/Games/%5BTAP%5D/Commodore%20C16%2C%20C116%20%26%20Plus-4%20-%20Games%20-%20%5BTAP%5D%20%28TOSEC-v2014-02-01%29.zip/";;
*"/cplus4/Utils/"*) core="vice_xplus4_libretro"; src="https://archive.org/download/tosec-main/Commodore/C16%2C%20C116%20%26%20Plus-4/Utilities/%5BPRG%5D/Commodore%20C16%2C%20C116%20%26%20Plus-4%20-%20Utilities%20-%20%5BPRG%5D%20%28TOSEC-v2023-03-18%29.zip/";;
*"/cplus4/MAME/"*) core="mame_libretro c16 -cart"; src="https://archive.org/download/mame-sl/mame-sl/plus4_cart.zip/plus4_cart/";;
*"/cplus4/Flop MAME/"*) core="mame_libretro c16 -flop"; src="https://archive.org/download/mame-sl/mame-sl/plus4_flop.zip/plus4_flop/";;
*"/cplus4/Cass MAME/"*) core="mame_libretro c16 -autoboot_command 'LOAD\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/plus4_cass.zip/plus4_cass/";;
*"/vic10/MAME/"*) core="mame_libretro vic10"; src="https://archive.org/download/mame-sl/mame-sl/vic10.zip/vic10/";;
*"/c20/NoIntro/"*) core="vice_xvic_libretro"; src="https://archive.org/download/ni-roms/roms/Commodore%20-%20VIC-20.zip/";;
*"/c20/Compilations/"*) core="vice_xvic_libretro"; src="https://archive.org/download/tosec-main/Commodore/VIC20/Compilations/Games/Commodore%20VIC20%20-%20Compilations%20-%20Games%20%28TOSEC-v2011-11-07%29.zip/";;
*"/c20/App/"*) core="vice_xvic_libretro"; src="https://archive.org/download/tosec-main/Commodore/VIC20/Applications/Source/Commodore%20VIC20%20-%20Applications%20-%20Source%20%28TOSEC-v2017-10-23%29.zip/";;
*"/c20/Demo Source/"*) core="vice_xvic_libretro"; src="https://archive.org/download/tosec-main/Commodore/VIC20/Demos/Source/Commodore%20VIC20%20-%20Demos%20-%20Source%20%28TOSEC-v2017-10-23%29.zip/";;
*"/c20/Demo [CRT]/"*) core="vice_xvic_libretro"; src="https://archive.org/download/tosec-main/Commodore/VIC20/Demos/%5BCRT%5D/Commodore%20VIC20%20-%20Demos%20-%20%5BCRT%5D%20%28TOSEC-v2011-11-07%29.zip/";;
*"/c20/Demo [D64]/"*) core="vice_xvic_libretro"; src="https://archive.org/download/tosec-main/Commodore/VIC20/Demos/%5BD64%5D/Commodore%20VIC20%20-%20Demos%20-%20%5BD64%5D%20%28TOSEC-v2017-10-23%29.zip/";;
*"/c20/Demo [PRG] Multi/"*) core="vice_xvic_libretro"; src="https://archive.org/download/tosec-main/Commodore/VIC20/Demos/%5BPRG%5D/Multipart/Commodore%20VIC20%20-%20Demos%20-%20%5BPRG%5D%20-%20Multipart%20%28TOSEC-v2017-10-23%29.zip/";;
*"/c20/Demo [PRG] Single/"*) core="vice_xvic_libretro"; src="https://archive.org/download/tosec-main/Commodore/VIC20/Demos/%5BPRG%5D/Singlepart/Commodore%20VIC20%20-%20Demos%20-%20%5BPRG%5D%20-%20Singlepart%20%28TOSEC-v2017-10-23%29.zip/";;
*"/c20/Edu [TAP]/"*) core="vice_xvic_libretro"; src="https://archive.org/download/tosec-main/Commodore/VIC20/Educational/%5BTAP%5D/Commodore%20VIC20%20-%20Educational%20-%20%5BTAP%5D%20%28TOSEC-v2018-03-24%29.zip/";;
*"/c20/MAME/"*) core="mame_libretro vic20 -cart"; src="https://archive.org/download/mame-sl/mame-sl/vic1001_cart.zip/vic1001_cart/";;
*"/c20/Cass MAME/"*) core="mame_libretro vic20 -autoboot_command 'LOAD\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/vic1001_cass.zip/vic1001_cass/";;
*"/cbm2/Cart MAME/"*) core="mame_libretro b128 -cart"; src="https://archive.org/download/mame-sl/mame-sl/cbm2_cart.zip/cbm2_cart/";;
*"/cbm2/Flop MAME/"*) core="mame_libretro b128 -gameflix_tape 'DLOAD\"*\"\n|RUN\n|4|20' -flop1"; src="https://archive.org/download/mame-sl/mame-sl/cbm2_flop.zip/cbm2_flop/";;
*"/c64/NoIntro/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/ni-roms/roms/Commodore%20-%20Commodore%2064.zip/";;
*"/c64/PP/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/ni-roms/roms/Commodore%20-%20Commodore%2064%20%28PP%29.zip/";;
*"/c64/Tapes/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/ni-roms/roms/Commodore%20-%20Commodore%2064%20%28Tapes%29.zip/";;
*"/c64/Arcade/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Arcade/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Arcade%20-%20%5BD64%5D%20%28TOSEC-v2025-02-16%29.zip/";;
*"/c64/Adventure/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Adventure/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Adventure%20-%20%5BD64%5D%20%28TOSEC-v2025-02-16%29.zip/";;
*"/c64/Shoot'em Up/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Shoot%27em%20Up/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Shoot%27em%20Up%20-%20%5BD64%5D%20%28TOSEC-v2025-01-10%29.zip/";;
*"/c64/Sports/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Sports/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Sports%20-%20%5BD64%5D%20%28TOSEC-v2025-01-03%29.zip/";;
*"/c64/Racing/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Racing/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Racing%20-%20%5BD64%5D%20%28TOSEC-v2025-01-03%29.zip/";;
*"/c64/Strategy/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Strategy/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Strategy%20-%20%5BD64%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Simulation/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Simulation/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Simulation%20-%20%5BD64%5D%20%28TOSEC-v2025-01-03%29.zip/";;
*"/c64/Misc/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Misc/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Misc%20-%20%5BD64%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Boulder Dash/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Boulder%20Dash/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Boulder%20Dash%20-%20%5BD64%5D%20%28TOSEC-v2025-02-16%29.zip/";;
*"/c64/Board/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Board/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Board%20-%20%5BD64%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Gambling/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Gambling/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Gambling%20-%20%5BD64%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Cards/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Games/Cards/%5BD64%5D/Commodore%20C64%20-%20Games%20-%20Cards%20-%20%5BD64%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Educational/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Compilations/Educational/Commodore%20C64%20-%20Compilations%20-%20Educational%20%28TOSEC-v2018-12-16%29.zip/";;
*"/c64/Applications/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Applications/Test%20Disks/%5BD64%5D/Commodore%20C64%20-%20Applications%20-%20Test%20Disks%20-%20%5BD64%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/c64/Demo [ARC]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BARC%5D/Commodore%20C64%20-%20Demos%20-%20%5BARC%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Demo [ARK]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BARK%5D/Commodore%20C64%20-%20Demos%20-%20%5BARK%5D%20%28TOSEC-v2022-03-18%29.zip/";;
*"/c64/Demo [BIN]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BBIN%5D/Commodore%20C64%20-%20Demos%20-%20%5BBIN%5D%20%28TOSEC-v2021-08-10%29.zip/";;
*"/c64/Demo [CRT]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BCRT%5D/Commodore%20C64%20-%20Demos%20-%20%5BCRT%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Demo [D64]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BD64%5D/Commodore%20C64%20-%20Demos%20-%20%5BD64%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Demo [D81]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BD81%5D/Commodore%20C64%20-%20Demos%20-%20%5BD81%5D%20%28TOSEC-v2021-07-25%29.zip/";;
*"/c64/Demo [DFI]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BDFI%5D/Commodore%20C64%20-%20Demos%20-%20%5BDFI%5D%20%28TOSEC-v2021-06-16%29.zip/";;
*"/c64/Demo [G64]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BG64%5D/Commodore%20C64%20-%20Demos%20-%20%5BG64%5D%20%28TOSEC-v2023-05-19%29.zip/";;
*"/c64/Demo [LNX]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BLNX%5D/Commodore%20C64%20-%20Demos%20-%20%5BLNX%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Demo [N64]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BN64%5D/Commodore%20C64%20-%20Demos%20-%20%5BN64%5D%20%28TOSEC-v2019-04-20%29.zip/";;
*"/c64/Demo [NIB]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BNIB%5D/Commodore%20C64%20-%20Demos%20-%20%5BNIB%5D%20%28TOSEC-v2021-12-08%29.zip/";;
*"/c64/Demo [P00]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BP00%5D/Commodore%20C64%20-%20Demos%20-%20%5BP00%5D%20%28TOSEC-v2024-06-16%29.zip/";;
*"/c64/Demo [PRG]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BPRG%5D/Commodore%20C64%20-%20Demos%20-%20%5BPRG%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Demo [SDA]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BSDA%5D/Commodore%20C64%20-%20Demos%20-%20%5BSDA%5D%20%28TOSEC-v2023-05-19%29.zip/";;
*"/c64/Demo [SFX]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BSFX%5D/Commodore%20C64%20-%20Demos%20-%20%5BSFX%5D%20%28TOSEC-v2023-05-19%29.zip/";;
*"/c64/Demo [T64]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BT64%5D/Commodore%20C64%20-%20Demos%20-%20%5BT64%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Demo [TAP]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BTAP%5D/Commodore%20C64%20-%20Demos%20-%20%5BTAP%5D%20%28TOSEC-v2025-01-05%29.zip/";;
*"/c64/Demo [Z64]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Demos/%5BZ64%5D/Commodore%20C64%20-%20Demos%20-%20%5BZ64%5D%20%28TOSEC-v2024-07-12%29.zip/";;
*"/c64/Edu [ARC]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BARC%5D/Commodore%20C64%20-%20Educational%20-%20%5BARC%5D%20%28TOSEC-v2024-01-10%29.zip/";;
*"/c64/Edu [ARK]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BARK%5D/Commodore%20C64%20-%20Educational%20-%20%5BARK%5D%20%28TOSEC-v2022-04-18%29.zip/";;
*"/c64/Edu [BIN]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BBIN%5D/Commodore%20C64%20-%20Educational%20-%20%5BBIN%5D%20%28TOSEC-v2024-01-10%29.zip/";;
*"/c64/Edu [CRT]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BCRT%5D/Commodore%20C64%20-%20Educational%20-%20%5BCRT%5D%20%28TOSEC-v2024-01-10%29.zip/";;
*"/c64/Edu [D64]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BD64%5D/Commodore%20C64%20-%20Educational%20-%20%5BD64%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Edu [D81]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BD81%5D/Commodore%20C64%20-%20Educational%20-%20%5BD81%5D%20%28TOSEC-v2022-04-18%29.zip/";;
*"/c64/Edu [DFI]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BDFI%5D/Commodore%20C64%20-%20Educational%20-%20%5BDFI%5D%20%28TOSEC-v2022-06-06%29.zip/";;
*"/c64/Edu [DMP]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BDMP%5D/Commodore%20C64%20-%20Educational%20-%20%5BDMP%5D%20%28TOSEC-v2023-10-14%29.zip/";;
*"/c64/Edu [G64]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BG64%5D/Commodore%20C64%20-%20Educational%20-%20%5BG64%5D%20%28TOSEC-v2024-06-29%29.zip/";;
*"/c64/Edu [LNX]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BLNX%5D/Commodore%20C64%20-%20Educational%20-%20%5BLNX%5D%20%28TOSEC-v2025-01-05%29.zip/";;
*"/c64/Edu [NBZ]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BNBZ%5D/Commodore%20C64%20-%20Educational%20-%20%5BNBZ%5D%20%28TOSEC-v2024-05-27%29.zip/";;
*"/c64/Edu [NIB]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BNIB%5D/Commodore%20C64%20-%20Educational%20-%20%5BNIB%5D%20%28TOSEC-v2024-06-29%29.zip/";;
*"/c64/Edu [P00]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BP00%5D/Commodore%20C64%20-%20Educational%20-%20%5BP00%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Edu [PRG]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BPRG%5D/Commodore%20C64%20-%20Educational%20-%20%5BPRG%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Edu [SDA]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BSDA%5D/Commodore%20C64%20-%20Educational%20-%20%5BSDA%5D%20%28TOSEC-v2023-05-19%29.zip/";;
*"/c64/Edu [T64]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BT64%5D/Commodore%20C64%20-%20Educational%20-%20%5BT64%5D%20%28TOSEC-v2025-01-07%29.zip/";;
*"/c64/Edu [TAP]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BTAP%5D/Commodore%20C64%20-%20Educational%20-%20%5BTAP%5D%20%28TOSEC-v2025-01-03%29.zip/";;
*"/c64/Edu [Z64]/"*) core="vice_x64sc_libretro"; src="https://archive.org/download/tosec-main/Commodore/C64/Educational/%5BZ64%5D/Commodore%20C64%20-%20Educational%20-%20%5BZ64%5D%20%28TOSEC-v2024-06-29%29.zip/";;
*"/c64/Cart MAME/"*) core="mame_libretro c64 -cart"; src="https://archive.org/download/mame-sl/mame-sl/c64_cart.zip/c64_cart/";;
*"/c64/Cass MAME/"*) core="mame_libretro c64 -autoboot_command 'LOAD\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/c64_cass.zip/c64_cass/";;
*"/c64/Flop Orig MAME/"*) core="mame_libretro c64 -flop"; src="https://archive.org/download/mame-sl/mame-sl/c64_flop_orig.zip/c64_flop_orig/";;
*"/c64/Flop Misc MAME/"*) core="mame_libretro c64 -flop"; src="https://archive.org/download/mame-sl/mame-sl/c64_flop_misc.zip/c64_flop_misc/";;
*"/c128/Games/"*) core="vice_x128_libretro"; src="https://archive.org/download/tosec-main/Commodore/C128/Games/CPM/%5BD71%5D/Commodore%20C128%20-%20Games%20-%20CPM%20-%20%5BD71%5D%20%28TOSEC-v2018-03-25%29.zip/";;
*"/c128/App/"*) core="vice_x128_libretro"; src="https://archive.org/download/tosec-main/Commodore/C128/Applications/CPM/%5BD64%5D/Commodore%20C128%20-%20Applications%20-%20CPM%20-%20%5BD64%5D%20%28TOSEC-v2018-03-25%29.zip/";;
*"/c128/Demo [D64]/"*) core="vice_x128_libretro"; src="https://archive.org/download/tosec-main/Commodore/C128/Demos/%5BD64%5D/Commodore%20C128%20-%20Demos%20-%20%5BD64%5D%20%28TOSEC-v2021-07-23%29.zip/";;
*"/c128/Demo [PRG]/"*) core="vice_x128_libretro"; src="https://archive.org/download/tosec-main/Commodore/C128/Demos/%5BPRG%5D/Commodore%20C128%20-%20Demos%20-%20%5BPRG%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/c128/Demo [SFX]/"*) core="vice_x128_libretro"; src="https://archive.org/download/tosec-main/Commodore/C128/Demos/%5BSFX%5D/Commodore%20C128%20-%20Demos%20-%20%5BSFX%5D%20%28TOSEC-v2018-10-26%29.zip/";;
*"/c128/Demo [T64]/"*) core="vice_x128_libretro"; src="https://archive.org/download/tosec-main/Commodore/C128/Demos/%5BT64%5D/Commodore%20C128%20-%20Demos%20-%20%5BT64%5D%20%28TOSEC-v2020-04-19%29.zip/";;
*"/c128/Edu [D64]/"*) core="vice_x128_libretro"; src="https://archive.org/download/tosec-main/Commodore/C128/Educational/%5BD64%5D/Commodore%20C128%20-%20Educational%20-%20%5BD64%5D%20%28TOSEC-v2018-12-05%29.zip/";;
*"/c128/Edu [G64]/"*) core="vice_x128_libretro"; src="https://archive.org/download/tosec-main/Commodore/C128/Educational/%5BG64%5D/Commodore%20C128%20-%20Educational%20-%20%5BG64%5D%20%28TOSEC-v2021-07-14%29.zip/";;
*"/c128/Edu [NIB]/"*) core="vice_x128_libretro"; src="https://archive.org/download/tosec-main/Commodore/C128/Educational/%5BNIB%5D/Commodore%20C128%20-%20Educational%20-%20%5BNIB%5D%20%28TOSEC-v2021-07-14%29.zip/";;
*"/c128/Cart MAME/"*) core="mame_libretro c128 -cart"; src="https://archive.org/download/mame-sl/mame-sl/c128_cart.zip/c128_cart/";;
*"/c128/Flop MAME/"*) core="mame_libretro c128 -gameflix_tape 'LOAD\"*\",8\n|RUN\n|5|30' -flop"; src="https://archive.org/download/mame-sl/mame-sl/c128_flop.zip/c128_flop/";;
*"/c128/Rom MAME/"*) core="mame_libretro c128 -rom"; src="https://archive.org/download/mame-sl/mame-sl/c128_rom.zip/c128_rom/";;
*"/amiga500/NoIntro/"*) core="puae_libretro"; src="https://archive.org/download/ni-roms/roms/Commodore%20-%20Amiga.zip/";;
*"/amiga500/Games ADF/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Games/%5BADF%5D/Commodore%20Amiga%20-%20Games%20-%20%5BADF%5D%20%28TOSEC-v2025-01-30%29.zip/";;
*"/amiga500/Games SPS/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Games/SPS/Commodore%20Amiga%20-%20Games%20-%20SPS%20%28TOSEC-v2025-01-13%29.zip/";;
*"/amiga500/Games EXE/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Games/%5BEXE%5D/Commodore%20Amiga%20-%20Games%20-%20%5BEXE%5D%20%28TOSEC-v2011-11-01%29.zip/";;
*"/amiga500/Compilations/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Compilations/Games/Commodore%20Amiga%20-%20Compilations%20-%20Games%20%28TOSEC-v2023-01-13%29.zip/";;
*"/amiga500/Edu/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Educational/SPS/Commodore%20Amiga%20-%20Educational%20-%20SPS%20%28TOSEC-v2024-12-08%29.zip/";;
*"/amiga500/Applications/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Applications/Data/Commodore%20Amiga%20-%20Applications%20-%20Data%20%28TOSEC-v2025-01-08%29.zip/";;
*"/amiga500/Demo Animations and Videos/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Demos/Animations%20and%20Videos/Commodore%20Amiga%20-%20Demos%20-%20Animations%20and%20Videos%20%28TOSEC-v2025-01-12%29.zip/";;
*"/amiga500/Demo Music/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Demos/Music/Commodore%20Amiga%20-%20Demos%20-%20Music%20%28TOSEC-v2025-01-09%29.zip/";;
*"/amiga500/Demo Packs/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Demos/Packs/Commodore%20Amiga%20-%20Demos%20-%20Packs%20%28TOSEC-v2024-09-29%29.zip/";;
*"/amiga500/Demo Slideshows/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Demos/Slideshows/Commodore%20Amiga%20-%20Demos%20-%20Slideshows%20%28TOSEC-v2025-01-16%29.zip/";;
*"/amiga500/Demo Various [ADF]/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Demos/Various/%5BADF%5D/Commodore%20Amiga%20-%20Demos%20-%20Various%20-%20%5BADF%5D%20%28TOSEC-v2025-01-18%29.zip/";;
*"/amiga500/Demo Various [EXE]/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Demos/Various/%5BEXE%5D/Commodore%20Amiga%20-%20Demos%20-%20Various%20-%20%5BEXE%5D%20%28TOSEC-v2016-12-20%29.zip/";;
*"/amiga500/Edu [ADF]/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Educational/%5BADF%5D/Commodore%20Amiga%20-%20Educational%20-%20%5BADF%5D%20%28TOSEC-v2025-01-11%29.zip/";;
*"/amiga500/Edu [Unofficial IPF]/"*) core="puae_libretro"; src="https://archive.org/download/tosec-main/Commodore/Amiga/Educational/%5BUnofficial%20IPF%5D/Commodore%20Amiga%20-%20Educational%20-%20%5BUnofficial%20IPF%5D%20%28TOSEC-v2025-01-11%29.zip/";;
*"/amiga500/Flop MAME/"*) core="mame_libretro a500 -flop"; src="https://archive.org/download/mame-sl/mame-sl/amiga_flop.zip/amiga_flop/";;
*"/amiga500/ECS Flop MAME/"*) core="mame_libretro a600 -flop"; src="https://archive.org/download/mame-sl/mame-sl/amigaecs_flop.zip/amigaecs_flop/";;
*"/amiga500/OCS Flop MAME/"*) core="mame_libretro a500 -flop"; src="https://archive.org/download/mame-sl/mame-sl/amigaocs_flop.zip/amigaocs_flop/";;
*"/amiga500/AGA Flop MAME/"*) core="mame_libretro a1200 -flop"; src="https://archive.org/download/mame-sl/mame-sl/amigaaga_flop.zip/amigaaga_flop/";;
*"/amiga500/Apps MAME/"*) core="mame_libretro a500 -flop"; src="https://archive.org/download/mame-sl/mame-sl/amiga_apps.zip/amiga_apps/";;
*"/amiga500/Demos MAME/"*) core="mame_libretro a500 -flop"; src="https://archive.org/download/mame-sl/mame-sl/amiga_demos.zip/amiga_demos/";;
*"/amiga500/Workbench MAME/"*) core="mame_libretro a500 -flop"; src="https://archive.org/download/mame-sl/mame-sl/amiga_workbench.zip/amiga_workbench/";;
*"/amiga500/Hardware MAME/"*) core="mame_libretro a500 -flop"; src="https://archive.org/download/mame-sl/mame-sl/amiga_hardware.zip/amiga_hardware/";;
*"/amiga1200/Redump/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/noaen-redump-commodore-amiga-cd/";;
*"/amiga1200/ISO/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-commodore/Amiga/CD/Games/%5BISO%5D/";;
*"/amiga1200/App/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-commodore/Amiga/CD/Applications/%5BISO%5D/";;
*"/amiga1200/Multimedia/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-commodore/Amiga/CD/Multimedia/%5BISO%5D/";;
*"/amigacd32/Redump/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/noaen-redump-commodore-amiga-cd32/";;
*"/amigacd32/ISO/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-commodore/Amiga%20CD32/Games/%5BISO%5D/";;
*"/amigacd32/App/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-commodore/Amiga%20CD32/Applications/";;
*"/amigacd32/Edu/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-commodore/Amiga%20CD32/Educational/%5BISO%5D/";;
*"/amigacd32/Multimedia/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-commodore/Amiga%20CD32/Multimedia/%5BISO%5D/";;
*"/amigacd32/CHD/"*) core="mame_libretro cd32 -cdrm"; src="https://archive.org/download/mame-software-list-chds-2/cd32/";;
*"/nes/NoIntro/"*) core="nestopia_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Nintendo%20Entertainment%20System%20%28Headered%29.zip/";;
*"/nes/Games NES/"*) core="nestopia_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Famicom%20%26%20Entertainment%20System/Games/%5BNES%5D/Nintendo%20Famicom%20%26%20Entertainment%20System%20-%20Games%20-%20%5BNES%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/nes/Games UNF/"*) core="nestopia_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Famicom%20%26%20Entertainment%20System/Games/%5BUNF%5D/Nintendo%20Famicom%20%26%20Entertainment%20System%20-%20Games%20-%20%5BUNF%5D%20%28TOSEC-v2011-02-22%29.zip/";;
*"/nes/Demo [NES]/"*) core="nestopia_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Famicom%20%26%20Entertainment%20System/Demos/%5BNES%5D/Nintendo%20Famicom%20%26%20Entertainment%20System%20-%20Demos%20-%20%5BNES%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/nes/Demo [UNF]/"*) core="nestopia_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Famicom%20%26%20Entertainment%20System/Demos/%5BUNF%5D/Nintendo%20Famicom%20%26%20Entertainment%20System%20-%20Demos%20-%20%5BUNF%5D%20%28TOSEC-v2011-02-22%29.zip/";;
*"/nes/Edu/"*) core="nestopia_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Famicom%20%26%20Entertainment%20System/Educational/Nintendo%20Famicom%20%26%20Entertainment%20System%20-%20Educational%20%28TOSEC-v2011-02-22%29.zip/";;
*"/nes/MAME/"*) core="mame_libretro nes -cart"; src="https://archive.org/download/mame-sl/mame-sl/nes.zip/nes/";;
*"/nes/ADE MAME/"*) core="mame_libretro nes -cart"; src="https://archive.org/download/mame-sl/mame-sl/nes_ade.zip/nes_ade/";;
*"/nes/NTB MAME/"*) core="mame_libretro nes -cart1 nes:nantbb -cart2"; src="https://archive.org/download/mame-sl/mame-sl/nes_ntbrom.zip/nes_ntbrom/";;
*"/famicom/Cass MAME/"*) core="mame_libretro famicom famibs30 -cass"; src="https://archive.org/download/mame-sl/mame-sl/famicom_cass.zip/famicom_cass/";;
*"/famicom/FamicomBox MAME/"*) core="mame_libretro famicom -gameflix_slname -cart"; src="https://archive.org/download/mame-sl/mame-sl/famibox.zip/famibox/";;
*"/fds/Disk System NoIntro/"*) core="nestopia_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Family%20Computer%20Disk%20System%20%28FDS%29.zip/";;
*"/fds/Disk System TOSEC/"*) core="nestopia_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Famicom%20Disk%20System/Games/%5BFDS%5D/Nintendo%20Famicom%20Disk%20System%20-%20Games%20-%20%5BFDS%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/fds/Demo/"*) core="nestopia_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Famicom%20Disk%20System/Demos/Nintendo%20Famicom%20Disk%20System%20-%20Demos%20%28TOSEC-v2018-03-08%29.zip/";;
*"/fds/Edu/"*) core="nestopia_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Famicom%20Disk%20System/Educational/Nintendo%20Famicom%20Disk%20System%20-%20Educational%20%28TOSEC-v2018-03-08%29.zip/";;
*"/fds/Disk System MAME/"*) core="mame_libretro fds -flop"; src="https://archive.org/download/mame-sl/mame-sl/famicom_flop.zip/famicom_flop/";;
*"/familybasic/Games WAV/"*) core="csp_libretro familybasic"; src="https://archive.org/download/tosec-main/Nintendo/Family%20BASIC/Games/%5BWAV%5D/Nintendo%20Family%20BASIC%20-%20Games%20-%20%5BWAV%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/studybox/NoIntro/"*) core="mesen2_libretro"; ext="study"; src="https://archive.org/download/ni-roms/roms/Fukutake%20Publishing%20-%20StudyBox.zip/";;
*"/snes/NoIntro/"*) core="snes9x_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Super%20Nintendo%20Entertainment%20System.zip/";;
*"/snes/TOSEC/"*) core="snes9x_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Super%20Famicom%20%26%20Super%20Entertainment%20System/Games/Nintendo%20Super%20Famicom%20%26%20Super%20Entertainment%20System%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/snes/Demo/"*) core="snes9x_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Super%20Famicom%20%26%20Super%20Entertainment%20System/Demos/Nintendo%20Super%20Famicom%20%26%20Super%20Entertainment%20System%20-%20Demos%20%28TOSEC-v2025-01-15%29.zip/";;
*"/snes/Edu/"*) core="snes9x_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Super%20Famicom%20%26%20Super%20Entertainment%20System/Educational/Nintendo%20Super%20Famicom%20%26%20Super%20Entertainment%20System%20-%20Educational%20%28TOSEC-v2011-08-13%29.zip/";;
*"/snes/MAME/"*) core="mame_libretro snes -cart"; src="https://archive.org/download/mame-sl/mame-sl/snes.zip/snes/";;
*"/snes/ST MAME/"*) core="mame_libretro snes -cart1 snes:sufami -cart2"; src="https://archive.org/download/mame-sl/mame-sl/snes_strom.zip/snes_strom/";;
*"/snes/BS-X MAME/"*) core="mame_libretro snes -cart"; src="https://archive.org/download/mame-sl/mame-sl/snes_bspack.zip/snes_bspack/";;
*"/snes-msu1/SNES MSU-1/"*) core="snes9x_libretro"; src="https://archive.org/download/snes-msu-1-games/";;
*"/satellaview/NoIntro/"*) core="snes9x_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Satellaview.zip/";;
*"/sufami/NoIntro/"*) core="snes9x_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Sufami%20Turbo.zip/";;
*"/sufami/TOSEC/"*) core="snes9x_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Sufami%20Turbo/Games/Nintendo%20Sufami%20Turbo%20-%20Games%20%28TOSEC-v2021-12-11%29.zip/";;
*"/sgb/NoIntro/"*) core="mesen-s_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Game%20Boy.zip/";;
*"/sgb/TOSEC/"*) core="mesen-s_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Game%20Boy/Games/Nintendo%20Game%20Boy%20-%20Games%20%28TOSEC-v2024-07-03%29.zip/";;
*"/sgb/Demo/"*) core="mesen-s_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Game%20Boy/Demos/Nintendo%20Game%20Boy%20-%20Demos%20%28TOSEC-v2025-01-15%29.zip/";;
*"/sgb/Edu/"*) core="mesen-s_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Game%20Boy/Educational/Nintendo%20Game%20Boy%20-%20Educational%20%28TOSEC-v2022-12-21%29.zip/";;
*"/sgb/MAME/"*) core="mame_libretro supergb -cart"; src="https://archive.org/download/mame-sl/mame-sl/gameboy.zip/gameboy/";;
*"/n64/NoIntro/"*) core="mupen64plus_next_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Nintendo%2064%20%28ByteSwapped%29.zip/";;
*"/n64/TOSEC/"*) core="mupen64plus_next_libretro"; src="https://archive.org/download/tosec-main/Nintendo/64/Games/Nintendo%2064%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/n64/Demo/"*) core="mupen64plus_next_libretro"; src="https://archive.org/download/tosec-main/Nintendo/64/Demos/Nintendo%2064%20-%20Demos%20%28TOSEC-v2025-01-15%29.zip/";;
*"/n64/Edu/"*) core="mupen64plus_next_libretro"; src="https://archive.org/download/tosec-main/Nintendo/64/Educational/Nintendo%2064%20-%20Educational%20%28TOSEC-v2011-08-13%29.zip/";;
*"/n64/MAME/"*) core="mame_libretro n64 -cart"; src="https://archive.org/download/mame-sl/mame-sl/n64.zip/n64/";;
*"/n64/NoIntro BigEndian/"*) core="mupen64plus_next_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Nintendo%2064%20%28BigEndian%29.zip/";;
*"/n64dd/MAME/"*) core="mame_libretro n64dd -hard"; src="https://archive.org/download/mame-sl/mame-sl/n64dd.zip/n64dd/";;
*"/n64dd/Games NDD/"*) core="mame_libretro n64dd -hard"; src="https://archive.org/download/tosec-main/Nintendo/64DD/Games/%5BNDD%5D/Nintendo%2064DD%20-%20Games%20-%20%5BNDD%5D%20%28TOSEC-v2021-07-25%29.zip/";;
*"/gamecube/ISO/"*) core="dolphin_libretro"; ext="iso"; src="https://archive.org/download/gamecubecollectionbyblopez/";;
*"/wii/Redump/"*) core="dolphin_libretro"; src="https://archive.org/download/redumpwiipalrvz/";;
*"/wiiu/Redump/"*) core="cemu_libretro"; ext="tmd"; src="https://archive.org/download/wii-u-retail-nus-usa/";;
*"/pokemini/NoIntro/"*) core="pokemini_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Pokemon%20Mini.zip/";;
*"/pokemini/TOSEC/"*) core="pokemini_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Pokemon%20Mini/Games/Nintendo%20Pokemon%20Mini%20-%20Games%20%28TOSEC-v2022-06-08%29.zip/";;
*"/pokemini/MAME/"*) core="mame_libretro pokemini -cart"; src="https://archive.org/download/mame-sl/mame-sl/pokemini.zip/pokemini/";;
*"/gb/NoIntro/"*) core="sameboy_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Game%20Boy.zip/";;
*"/gb/TOSEC/"*) core="sameboy_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Game%20Boy/Games/Nintendo%20Game%20Boy%20-%20Games%20%28TOSEC-v2024-07-03%29.zip/";;
*"/gb/Demo/"*) core="sameboy_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Game%20Boy/Demos/Nintendo%20Game%20Boy%20-%20Demos%20%28TOSEC-v2025-01-15%29.zip/";;
*"/gb/Edu/"*) core="sameboy_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Game%20Boy/Educational/Nintendo%20Game%20Boy%20-%20Educational%20%28TOSEC-v2022-12-21%29.zip/";;
*"/gb/MAME/"*) core="mame_libretro gameboy -cart"; src="https://archive.org/download/mame-sl/mame-sl/gameboy.zip/gameboy/";;
*"/gbc/NoIntro/"*) core="sameboy_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Game%20Boy%20Color.zip/";;
*"/gbc/Games GBC/"*) core="sameboy_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Game%20Boy%20Color/Games/%5BGBC%5D/Nintendo%20Game%20Boy%20Color%20-%20Games%20-%20%5BGBC%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/gbc/Games GBX/"*) core="sameboy_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Game%20Boy%20Color/Games/%5BGBX%5D/Nintendo%20Game%20Boy%20Color%20-%20Games%20-%20%5BGBX%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/gbc/Demo/"*) core="sameboy_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Game%20Boy%20Color/Demos/Nintendo%20Game%20Boy%20Color%20-%20Demos%20%28TOSEC-v2025-01-15%29.zip/";;
*"/gbc/MAME/"*) core="mame_libretro gbcolor -cart"; src="https://archive.org/download/mame-sl/mame-sl/gbcolor.zip/gbcolor/";;
*"/gba/NoIntro/"*) core="mgba_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Game%20Boy%20Advance.zip/";;
*"/gba/TOSEC/"*) core="mgba_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Game%20Boy%20Advance/Games/Nintendo%20Game%20Boy%20Advance%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/gba/Demo/"*) core="mgba_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Game%20Boy%20Advance/Demos/Nintendo%20Game%20Boy%20Advance%20-%20Demos%20%28TOSEC-v2025-01-15%29.zip/";;
*"/gba/MAME/"*) core="mame_libretro gba -cart"; src="https://archive.org/download/mame-sl/mame-sl/gba.zip/gba/";;
*"/gba/e-Reader MAME/"*) core="mame_libretro gba -cart"; src="https://archive.org/download/mame-sl/mame-sl/gba_ereader.zip/gba_ereader/";;
*"/gba/NoIntro Video/"*) core="mgba_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Game%20Boy%20Advance%20%28Video%29.zip/";;
*"/virtualboy/NoIntro/"*) core="mednafen_vb_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Virtual%20Boy.zip/";;
*"/virtualboy/TOSEC/"*) core="mednafen_vb_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Virtual%20Boy/Games/Nintendo%20Virtual%20Boy%20-%20Games%20%28TOSEC-v2022-06-08%29.zip/";;
*"/virtualboy/Demo/"*) core="mednafen_vb_libretro"; src="https://archive.org/download/tosec-main/Nintendo/Virtual%20Boy/Demos/Nintendo%20Virtual%20Boy%20-%20Demos%20%28TOSEC-v2012-04-13%29.zip/";;
*"/virtualboy/MAME/"*) core="mame_libretro vboy -cart"; src="https://archive.org/download/mame-sl/mame-sl/vboy.zip/vboy/";;
*"/nds/DS NoIntro/"*) core="melonds_libretro"; src="https://archive.org/download/ni-n-ds-dec_202401/";;
*"/nds/DS Download/"*) core="melonds_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Nintendo%20DS%20%28Download%20Play%29.zip/";;
*"/nds/DS TOSEC/"*) core="melonds_libretro"; src="https://archive.org/download/tosec-main/Nintendo/DS/Games/Nintendo%20DS%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/nds/Demo/"*) core="melonds_libretro"; src="https://archive.org/download/tosec-main/Nintendo/DS/Demos/Nintendo%20DS%20-%20Demos%20%28TOSEC-v2025-01-15%29.zip/";;
*"/nds/Edu/"*) core="melonds_libretro"; src="https://archive.org/download/tosec-main/Nintendo/DS/Educational/Nintendo%20DS%20-%20Educational%20%28TOSEC-v2021-07-22%29.zip/";;
*"/dsi/NoIntro/"*) core="melondsds_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Nintendo%20DSi%20%28Decrypted%29.zip/";;
*"/dsi/TOSEC/"*) core="melondsds_libretro"; src="https://archive.org/download/tosec-main/Nintendo/DSi/Games/Nintendo%20DSi%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/dsi/DSiWare/"*) core="melondsds_libretro"; src="https://archive.org/download/ni-roms/roms/Nintendo%20-%20Nintendo%20DSi%20%28Digital%29%20%28CDN%29%20%28Decrypted%29.zip/";;
*"/3ds/NoIntro/"*) core="citra_libretro"; ext="3ds"; src="https://archive.org/download/nintendo-nintendo-3ds-games-decrypted/Nintendo%20-%20Nintendo%203DS/";;
*"/sg1000/NoIntro/"*) core="gearsystem_libretro"; src="https://archive.org/download/ni-roms/roms/Sega%20-%20SG-1000.zip/";;
*"/sg1000/TOSEC/"*) core="gearsystem_libretro"; src="https://archive.org/download/tosec-main/Sega/Game%201000/Games/Sega%20Game%201000%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/sg1000/Demo [BIN]/"*) core="gearsystem_libretro"; src="https://archive.org/download/tosec-main/Sega/Game%201000/Demos/%5BBIN%5D/Sega%20Game%201000%20-%20Demos%20-%20%5BBIN%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/sg1000/MAME/"*) core="mame_libretro sg1000 -cart"; src="https://archive.org/download/mame-sl/mame-sl/sg1000.zip/sg1000/";;
*"/sc3000/App/"*) core="mame_libretro sc3000 -cart"; src="https://archive.org/download/tosec-main/Sega/Computer%203000/Applications/Sega%20Computer%203000%20-%20Applications%20%28TOSEC-v2011-11-01%29.zip/";;
*"/sc3000/Edu/"*) core="mame_libretro sc3000 -cart"; src="https://archive.org/download/tosec-main/Sega/Computer%203000/Educational/Sega%20Computer%203000%20-%20Educational%20%28TOSEC-v2011-11-01%29.zip/";;
*"/sc3000/WAV/"*) core="mame_libretro sc3000 -cart sc3000_cart:basic3 -autoboot_command 'LOAD\n' -autoboot_delay 5 -cass"; src="https://archive.org/download/tosec-main/Sega/Computer%203000/Games/%5BROM%5D/Sega%20Computer%203000%20-%20Games%20-%20%5BROM%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/sc3000/Cart MAME/"*) core="mame_libretro sc3000 -cart"; src="https://archive.org/download/mame-sl/mame-sl/sc3000_cart.zip/sc3000_cart/";;
*"/sc3000/Cass MAME/"*) core="mame_libretro sc3000 -cart sc3000_cart:basic3 -autoboot_command 'LOAD\n' -autoboot_delay 5 -cass"; src="https://archive.org/download/mame-sl/mame-sl/sc3000_cass.zip/sc3000_cass/";;
*"/sc3000/Flop MAME/"*) core="mame_libretro sf7000 -flop"; src="https://archive.org/download/mame-sl/mame-sl/sf7000.zip/sf7000/";;
*"/multivision/Othello Multivision/"*) core="gearsystem_libretro"; src="https://archive.org/download/tosec-main/Tsukuda%20Original/Othello%20Multivision/Games/Tsukuda%20Original%20Othello%20Multivision%20-%20Games%20%28TOSEC-v2021-02-12%29.zip/";;
*"/segaai/MAME/"*) core="mame_libretro segaai -card"; src="https://archive.org/download/mame-sl/mame-sl/segaai.zip/segaai/";;
*"/mastersystem/NoIntro/"*) core="gearsystem_libretro"; src="https://archive.org/download/ni-roms/roms/Sega%20-%20Master%20System%20-%20Mark%20III.zip/";;
*"/mastersystem/TOSEC/"*) core="gearsystem_libretro"; src="https://archive.org/download/tosec-main/Sega/Mark%20III%20%26%20Master%20System/Games/Sega%20Mark%20III%20%26%20Master%20System%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/mastersystem/Demo/"*) core="gearsystem_libretro"; src="https://archive.org/download/tosec-main/Sega/Mark%20III%20%26%20Master%20System/Demos/Sega%20Mark%20III%20%26%20Master%20System%20-%20Demos%20%28TOSEC-v2025-01-15%29.zip/";;
*"/mastersystem/Edu/"*) core="gearsystem_libretro"; src="https://archive.org/download/tosec-main/Sega/Mark%20III%20%26%20Master%20System/Educational/Sega%20Mark%20III%20%26%20Master%20System%20-%20Educational%20%28TOSEC-v2010-12-22%29.zip/";;
*"/mastersystem/MAME/"*) core="mame_libretro sms -cart"; src="https://archive.org/download/mame-sl/mame-sl/sms.zip/sms/";;
*"/megadrive/NoIntro/"*) core="genesis_plus_gx_libretro"; src="https://archive.org/download/ni-roms/roms/Sega%20-%20Mega%20Drive%20-%20Genesis.zip/";;
*"/megadrive/TOSEC/"*) core="genesis_plus_gx_libretro"; src="https://archive.org/download/tosec-main/Sega/Mega%20Drive%20%26%20Genesis/Games/%5BBIN%5D/Sega%20Mega%20Drive%20%26%20Genesis%20-%20Games%20-%20%5BBIN%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/megadrive/Demo/"*) core="genesis_plus_gx_libretro"; src="https://archive.org/download/tosec-main/Sega/Mega%20Drive%20%26%20Genesis/Demos/Sega%20Mega%20Drive%20%26%20Genesis%20-%20Demos%20%28TOSEC-v2024-07-03%29.zip/";;
*"/megadrive/Edu/"*) core="genesis_plus_gx_libretro"; src="https://archive.org/download/tosec-main/Sega/Mega%20Drive%20%26%20Genesis/Educational/Sega%20Mega%20Drive%20%26%20Genesis%20-%20Educational%20%28TOSEC-v2020-07-12%29.zip/";;
*"/megadrive/MAME/"*) core="mame_libretro megadriv -cart"; src="https://archive.org/download/mame-sl/mame-sl/megadriv.zip/megadriv/";;
*"/megadrive/Mega-Tech MAME/"*) core="mame_libretro megatech -cart"; src="https://archive.org/download/mame-sl/mame-sl/megatech.zip/megatech/";;
*"/megadrive-msu/Sega MSU-MD/"*) core="genesis_plus_gx_libretro"; ext="md"; src="https://archive.org/download/SegaMD-Enhanced-ROMs/ROMs/Sega%20-%20Mega%20Drive%20-%20MSU-MD/";;
*"/sega32x/NoIntro/"*) core="picodrive_libretro"; src="https://archive.org/download/ni-roms/roms/Sega%20-%2032X.zip/";;
*"/sega32x/TOSEC/"*) core="picodrive_libretro"; src="https://archive.org/download/tosec-main/Sega/32X/Games/Sega%2032X%20-%20Games%20%28TOSEC-v2024-07-03%29.zip/";;
*"/sega32x/Demo/"*) core="picodrive_libretro"; src="https://archive.org/download/tosec-main/Sega/32X/Demos/Sega%2032X%20-%20Demos%20%28TOSEC-v2022-06-08%29.zip/";;
*"/sega32x/MAME/"*) core="mame_libretro 32x -cart"; src="https://archive.org/download/mame-sl/mame-sl/32x.zip/32x/";;
*"/megacd/Redump/"*) core="picodrive_libretro"; ext="cue"; src="https://archive.org/download/sega-mega-cd-sega-cd-redump/";;
*"/megacd/NonRedump/"*) core="picodrive_libretro"; ext="cue"; src="https://archive.org/download/non-redump_sega-mega-cd_sega-cd/";;
*"/saturn/Redump/"*) core="yabasanshiro_libretro"; ext="cue"; src="https://archive.org/download/redump.sega_saturn/";;
*"/saturn/NonRedump/"*) core="yabasanshiro_libretro"; ext="cue"; src="https://archive.org/download/non-redump_sega-saturn/";;
*"/dreamcast/Redump/"*) core="flycast_libretro"; ext="cue"; src="https://archive.org/download/sega-dreamcast-redump/";;
*"/dreamcast/NonRedump/"*) core="flycast_libretro"; ext="gdi"; src="https://archive.org/download/non-redump_sega-dreamcast/";;
*"/dreamcast/US/"*) core="flycast_libretro"; ext="gdi"; src="https://archive.org/download/tosec-iso-sega/Dreamcast/Games/US/";;
*"/dreamcast/PAL/"*) core="flycast_libretro"; ext="gdi"; src="https://archive.org/download/tosec-iso-sega/Dreamcast/Games/PAL/";;
*"/dreamcast/JP/"*) core="flycast_libretro"; ext="gdi"; src="https://archive.org/download/tosec-iso-sega/Dreamcast/Games/JP/";;
*"/gamegear/NoIntro/"*) core="gearsystem_libretro"; src="https://archive.org/download/ni-roms/roms/Sega%20-%20Game%20Gear.zip/";;
*"/gamegear/TOSEC/"*) core="gearsystem_libretro"; src="https://archive.org/download/tosec-main/Sega/Game%20Gear/Games/Sega%20Game%20Gear%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/gamegear/Demo/"*) core="gearsystem_libretro"; src="https://archive.org/download/tosec-main/Sega/Game%20Gear/Demos/Sega%20Game%20Gear%20-%20Demos%20%28TOSEC-v2024-01-15%29.zip/";;
*"/gamegear/MAME/"*) core="mame_libretro gamegear -cart"; src="https://archive.org/download/mame-sl/mame-sl/gamegear.zip/gamegear/";;
*"/pico/NoIntro/"*) core="picodrive_libretro"; src="https://archive.org/download/ni-roms/roms/Sega%20-%20PICO.zip/";;
*"/pico/TOSEC/"*) core="picodrive_libretro"; src="https://archive.org/download/tosec-main/Sega/Pico/Educational/Sega%20Pico%20-%20Educational%20%28TOSEC-v2017-10-22%29.zip/";;
*"/pico/MAME/"*) core="mame_libretro pico -cart"; src="https://archive.org/download/mame-sl/mame-sl/pico.zip/pico/";;
*"/beena/NoIntro/"*) core="mame_libretro beena -cart"; src="https://archive.org/download/ni-roms/roms/Sega%20-%20Beena.zip/";;
*"/beena/TOSEC/"*) core="mame_libretro beena -cart"; src="https://archive.org/download/tosec-main/Sega/Advanced%20Pico%20Beena/Educational/Sega%20Advanced%20Pico%20Beena%20-%20Educational%20%28TOSEC-v2021-07-25%29.zip/";;
*"/beena/MAME/"*) core="mame_libretro beena -cart"; src="https://archive.org/download/mame-sl/mame-sl/sega_beena_cart.zip/sega_beena_cart/";;
*"/psx/CHD EUR/"*) core="pcsx_rearmed_libretro"; src="https://archive.org/download/PS1_EU_CHD_Arquivista/";;
*"/psx/CHD JAP/"*) core="pcsx_rearmed_libretro"; src="https://archive.org/download/PS1_JP_CHD_Arquivista/";;
*"/psx/CHD USA/"*) core="pcsx_rearmed_libretro"; src="https://archive.org/download/PS1_US_CHD_Arquivista/";;
*"/psx/NonRedump/"*) core="pcsx_rearmed_libretro"; ext="cue"; src="https://archive.org/download/non-redump_sony_playstation/";;
*"/ps2/CHD 1/"*) core="pcee2_libretro"; src="https://archive.org/download/PS2-part1-CHD-Arquivista/";;
*"/ps2/CHD 2/"*) core="pcee2_libretro"; src="https://archive.org/download/PS2-part2-CHD-Arquivista/";;
*"/ps2/CHD 3/"*) core="pcee2_libretro"; src="https://archive.org/download/PS2-part3-CHD-Arquivista/";;
*"/ps2/NonRedump A-G/"*) core="pcee2_libretro"; ext="iso"; src="https://archive.org/download/non-redump_sony_playstation2_part1/";;
*"/ps2/NonRedump H-Q/"*) core="pcee2_libretro"; ext="iso"; src="https://archive.org/download/non-redump_sony_playstation2_part2/";;
*"/ps2/NonRedump R-Z/"*) core="pcee2_libretro"; ext="iso"; src="https://archive.org/download/non-redump_sony_playstation2_part3/";;
*"/ps3/Redump #/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_numberssymbols/";;
*"/ps3/Redump A1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_a_part1/";;
*"/ps3/Redump A2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_a_part2/";;
*"/ps3/Redump A3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_a_part3/";;
*"/ps3/Redump B1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_b_part1/";;
*"/ps3/Redump B2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_b_part2/";;
*"/ps3/Redump B3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_b_part3/";;
*"/ps3/Redump C1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_c_part1/";;
*"/ps3/Redump C2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_c_part2/";;
*"/ps3/Redump C3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_c_part3/";;
*"/ps3/Redump D1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_d_part1/";;
*"/ps3/Redump D2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_d_part2/";;
*"/ps3/Redump D3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_d_part3/";;
*"/ps3/Redump D4/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_d_part4/";;
*"/ps3/Redump D5/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_d_part5/";;
*"/ps3/Redump E/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_e/";;
*"/ps3/Redump F1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_f_part1/";;
*"/ps3/Redump F2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_f_part2/";;
*"/ps3/Redump F3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_f_part3/";;
*"/ps3/Redump G1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_g_part1/";;
*"/ps3/Redump G2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_g_part2/";;
*"/ps3/Redump G3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_g_part3/";;
*"/ps3/Redump H1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_h_part1/";;
*"/ps3/Redump H2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_h_part2/";;
*"/ps3/Redump I/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_i/";;
*"/ps3/Redump J/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_j/";;
*"/ps3/Redump K/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_k/";;
*"/ps3/Redump L1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_l_part1/";;
*"/ps3/Redump L2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_l_part2/";;
*"/ps3/Redump L3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_l_part3/";;
*"/ps3/Redump M1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_m_part1/";;
*"/ps3/Redump M2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_m_part2/";;
*"/ps3/Redump M3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_m_part3/";;
*"/ps3/Redump M4/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_m_part4/";;
*"/ps3/Redump M5/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_m_part5/";;
*"/ps3/Redump N1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_n_part1/";;
*"/ps3/Redump N2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_n_part2/";;
*"/ps3/Redump N3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_n_part3/";;
*"/ps3/Redump O1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_o_part1/";;
*"/ps3/Redump O2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_o_part2/";;
*"/ps3/Redump O3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_o_part3/";;
*"/ps3/Redump P1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_p_part1/";;
*"/ps3/Redump P2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_p_part2/";;
*"/ps3/Redump Q/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_q/";;
*"/ps3/Redump R1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_r_part1/";;
*"/ps3/Redump R2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_r_part2/";;
*"/ps3/Redump R3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_r_part3/";;
*"/ps3/Redump R4/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_r_part4/";;
*"/ps3/Redump S1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_s_part1/";;
*"/ps3/Redump S2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_s_part2/";;
*"/ps3/Redump S3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_s_part3/";;
*"/ps3/Redump S4/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_s_part4/";;
*"/ps3/Redump S5/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_s_part5/";;
*"/ps3/Redump S6/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_s_part6/";;
*"/ps3/Redump T1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_t_part1/";;
*"/ps3/Redump T2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_t_part2/";;
*"/ps3/Redump T3/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_t_part3/";;
*"/ps3/Redump T4/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_t_part4/";;
*"/ps3/Redump U1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_u_part1/";;
*"/ps3/Redump U2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_u_part2/";;
*"/ps3/Redump V/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_v/";;
*"/ps3/Redump W1/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_w_part1/";;
*"/ps3/Redump W2/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_w_part2/";;
*"/ps3/Redump X/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_x/";;
*"/ps3/Redump Y/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_y/";;
*"/ps3/Redump Z/"*) core="rpcs3_libretro"; src="https://archive.org/download/sony_playstation3_z/";;
*"/psp/Redump/"*) core="ppsspp_libretro"; ext="iso"; src="https://archive.org/download/playstation-portable-redump/";;
*"/psp/NonRedump/"*) core="ppsspp_libretro"; ext="iso"; src="https://archive.org/download/non-redump_sony_playstation_portable/";;
*"/psp/TOSEC/"*) core="ppsspp_libretro"; ext="iso"; src="https://archive.org/download/tosec-iso-sony/PlayStation%20Portable/Games/%5BISO%5D/";;
*"/psvita/USA NoNpDRM/"*) core="vita3k_libretro"; src="https://archive.org/download/sony-playstation-vita-usa-full-set-nonpdrm-format/";;
*"/ibm5150/MAME/"*) core="mame_libretro ibm5150 -hard1 ibm5150_hdd:freedos13_8086"; src="https://archive.org/download/mame-sl/mame-sl/ibm5150.zip/ibm5150/";;
*"/ibm5170/MAME/"*) core="mame_libretro ibm5170 -hard1 ibm5170_hdd:freedos13"; src="https://archive.org/download/mame-sl/mame-sl/ibm5170.zip/ibm5170/";;
*"/ibm5170/CDROM CHD/"*) core="mame_libretro ibm5170 -cdrom"; src="https://archive.org/download/mame-software-list-chds-2/ibm5170_cdrom/";;
*"/ibm5170/CDROM MAME/"*) core="mame_libretro ibm5170 -cdrom"; src="https://archive.org/download/mame-sl/mame-sl/ibm5170_cdrom.zip/ibm5170_cdrom/";;
*"/ibm5170/HDD CHD/"*) core="mame_libretro ibm5170 -hard"; src="https://archive.org/download/mame-software-list-chds-2/ibm5170_hdd/";;
*"/ibmpcjr/Cart MAME/"*) core="mame_libretro ibmpcjr"; src="https://archive.org/download/mame-sl/mame-sl/ibmpcjr_cart.zip/ibmpcjr_cart/";;
*"/ibmpcjr/Flop MAME/"*) core="mame_libretro ibmpcjr -hard1 ibm5150_hdd:freedos13_8086"; src="https://archive.org/download/mame-sl/mame-sl/ibmpcjr_flop.zip/ibmpcjr_flop/";;
*"/msx1/NoIntro/"*) core="bluemsx_libretro"; src="https://archive.org/download/ni-roms/roms/Microsoft%20-%20MSX.zip/";;
*"/msx1/Games CAS/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX/Games/%5BCAS%5D/MSX%20MSX%20-%20Games%20-%20%5BCAS%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/msx1/Games DSK/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX/Games/%5BDSK%5D/MSX%20MSX%20-%20Games%20-%20%5BDSK%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/msx1/Games ROM/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX/Games/%5BROM%5D/MSX%20MSX%20-%20Games%20-%20%5BROM%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/msx1/Games WV/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX/Games/%5BWV%5D/MSX%20MSX%20-%20Games%20-%20%5BWV%5D%20%28TOSEC-v2022-12-21%29.zip/";;
*"/msx1/Demo [CAS]/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX/Demos/%5BCAS%5D/MSX%20MSX%20-%20Demos%20-%20%5BCAS%5D%20%28TOSEC-v2012-04-15%29.zip/";;
*"/msx1/Demo [DSK]/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX/Demos/%5BDSK%5D/MSX%20MSX%20-%20Demos%20-%20%5BDSK%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/msx1/Demo [ROM]/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX/Demos/%5BROM%5D/MSX%20MSX%20-%20Demos%20-%20%5BROM%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/msx1/Edu [CAS]/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX/Educational/%5BCAS%5D/MSX%20MSX%20-%20Educational%20-%20%5BCAS%5D%20%28TOSEC-v2012-04-15%29.zip/";;
*"/msx1/Edu [DSK]/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX/Educational/%5BDSK%5D/MSX%20MSX%20-%20Educational%20-%20%5BDSK%5D%20%28TOSEC-v2012-04-15%29.zip/";;
*"/msx1/Edu [ROM]/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX/Educational/%5BROM%5D/MSX%20MSX%20-%20Educational%20-%20%5BROM%5D%20%28TOSEC-v2012-04-15%29.zip/";;
*"/msx1/Cart MAME/"*) core="mame_libretro expert11 -cart1"; src="https://archive.org/download/mame-sl/mame-sl/msx1_cart.zip/msx1_cart/";;
*"/msx1/Cass MAME/"*) core="mame_libretro svi738 -gameflix_tape 'RUN\"CAS:\"\n||6||0.4||usage|\n\nBASIC\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n' -cass"; src="https://archive.org/download/mame-sl/mame-sl/msx1_cass.zip/msx1_cass/";;
*"/msx1/Flop MAME/"*) core="mame_libretro svi738 -flop"; src="https://archive.org/download/mame-sl/mame-sl/msx1_flop.zip/msx1_flop/";;
*"/msx1/Flop 5.25 MAME/"*) core="mame_libretro svi738 -flop"; src="https://archive.org/download/mame-sl/mame-sl/msx1_flop_525.zip/msx1_flop_525/";;
*"/msx2/NoIntro/"*) core="bluemsx_libretro"; src="https://archive.org/download/ni-roms/roms/Microsoft%20-%20MSX2.zip/";;
*"/msx2/Games/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX2/Games/%5BCAS%5D/MSX%20MSX2%20-%20Games%20-%20%5BCAS%5D%20%28TOSEC-v2012-04-15%29.zip/";;
*"/msx2/Demo [COM]/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX2/Demos/%5BCOM%5D/MSX%20MSX2%20-%20Demos%20-%20%5BCOM%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/msx2/Demo [DSK]/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX2/Demos/%5BDSK%5D/MSX%20MSX2%20-%20Demos%20-%20%5BDSK%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/msx2/Edu/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX2/Educational/MSX%20MSX2%20-%20Educational%20%28TOSEC-v2012-04-15%29.zip/";;
*"/msx2/Cart MAME/"*) core="mame_libretro hbf1xd -cart1"; src="https://archive.org/download/mame-sl/mame-sl/msx2_cart.zip/msx2_cart/";;
*"/msx2/Flop MAME/"*) core="mame_libretro hbf1xd -flop"; src="https://archive.org/download/mame-sl/mame-sl/msx2_flop.zip/msx2_flop/";;
*"/msx2/Cass MAME/"*) core="mame_libretro hbf1xd -autoboot_command 'RUN\"CAS:\"\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/msx2_cass.zip/msx2_cass/";;
*"/msx2+/TOSEC/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX2%2B/Games/MSX%20MSX2%2B%20-%20Games%20%28TOSEC-v2012-04-15%29.zip/";;
*"/msx2+/Demo/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/MSX2%2B/Demos/MSX%20MSX2%2B%20-%20Demos%20%28TOSEC-v2012-04-15%29.zip/";;
*"/msx2+/Cart MAME/"*) core="mame_libretro fsa1wsx -cart1"; src="https://archive.org/download/mame-sl/mame-sl/msx2p_cart.zip/msx2p_cart/";;
*"/msx2+/Flop MAME/"*) core="mame_libretro fsa1wsx -flop"; src="https://archive.org/download/mame-sl/mame-sl/msx2p_flop.zip/msx2p_flop/";;
*"/msxturbor/MSX TurboR/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/TurboR/Games/MSX%20TurboR%20-%20Games%20%28TOSEC-v2012-04-15%29.zip/";;
*"/msxturbor/Demo/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/MSX/TurboR/Demos/MSX%20TurboR%20-%20Demos%20%28TOSEC-v2012-04-15%29.zip/";;
*"/msxturbor/Flop MAME/"*) core="mame_libretro fsa1gt -flop1"; src="https://archive.org/download/mame-sl/mame-sl/msxr_flop.zip/msxr_flop/";;
*"/msxturbor/Cart MAME/"*) core="mame_libretro fsa1gt -cart1"; src="https://archive.org/download/mame-sl/mame-sl/msxr_cart.zip/msxr_cart/";;
*"/dos/eXoDOS/"*) core="dosbox_pure_libretro"; src="https://archive.org/download/exodos-full/eXoDOS/eXo/eXoDOS/";;
*"/dos/eXoDOS German/"*) core="dosbox_pure_libretro"; src="https://archive.org/download/exodos-full/eXoDOS/eXo/eXoDOS/%21german/";;
*"/dos/eXoDOS Spanish/"*) core="dosbox_pure_libretro"; src="https://archive.org/download/exodos-full/eXoDOS/eXo/eXoDOS/%21spanish/";;
*"/dos/eXoDOS Polish/"*) core="dosbox_pure_libretro"; src="https://archive.org/download/exodos-full/eXoDOS/eXo/eXoDOS/%21polish/";;
*"/dos/TOSEC/"*) core="dosbox_pure_libretro"; src="https://archive.org/download/tosec-main/IBM/PC%20Compatibles/Compilations/Games/%5BIMG%5D/IBM%20PC%20Compatibles%20-%20Compilations%20-%20Games%20-%20%5BIMG%5D%20%28TOSEC-v2024-04-20%29.zip/";;
*"/dos/App TOSEC/"*) core="dosbox_pure_libretro"; src="https://archive.org/download/tosec-main/IBM/PC%20Compatibles/Applications/Addons%20%26%20Patches/IBM%20PC%20Compatibles%20-%20Applications%20-%20Addons%20%26%20Patches%20%28TOSEC-v2023-11-07%29.zip/";;
*"/dos/Edu [IMG]/"*) core="dosbox_pure_libretro"; src="https://archive.org/download/tosec-main/IBM/PC%20Compatibles/Educational/%5BIMG%5D/IBM%20PC%20Compatibles%20-%20Educational%20-%20%5BIMG%5D%20%28TOSEC-v2024-04-20%29.zip/";;
*"/dos/Edu [RAW]/"*) core="dosbox_pure_libretro"; src="https://archive.org/download/tosec-main/IBM/PC%20Compatibles/Educational/%5BRAW%5D/IBM%20PC%20Compatibles%20-%20Educational%20-%20%5BRAW%5D%20%28TOSEC-v2022-12-21%29.zip/";;
*"/dos/Edu [SCP]/"*) core="dosbox_pure_libretro"; src="https://archive.org/download/tosec-main/IBM/PC%20Compatibles/Educational/%5BSCP%5D/IBM%20PC%20Compatibles%20-%20Educational%20-%20%5BSCP%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/dos/Edu [TD0]/"*) core="dosbox_pure_libretro"; src="https://archive.org/download/tosec-main/IBM/PC%20Compatibles/Educational/%5BTD0%5D/IBM%20PC%20Compatibles%20-%20Educational%20-%20%5BTD0%5D%20%28TOSEC-v2023-11-07%29.zip/";;
*"/dos/TOSEC-ISO/"*) core="dosbox_pure_libretro"; src="https://archive.org/download/tosec-iso-ibm/PC%20Compatibles/CD/Games/%5BISO%5D/";;
*"/win3x/eXoWin3x/"*) core="dosbox_libretro"; src="https://archive.org/download/exowin3x_202107/eXo/eXoWin3x/";;
*"/win9x/eXoWin9x 1994/"*) core="dosbox_libretro"; src="https://archive.org/download/exowin9x-full/eXoWin9x/eXo/eXoWin9x/1994/";;
*"/win9x/eXoWin9x 1995/"*) core="dosbox_libretro"; src="https://archive.org/download/exowin9x-full/eXoWin9x/eXo/eXoWin9x/1995/";;
*"/win9x/eXoWin9x 1996/"*) core="dosbox_libretro"; src="https://archive.org/download/exowin9x-full/eXoWin9x/eXo/eXoWin9x/1996/";;
*"/xbox/XISO 0-M/"*) core="xemu_libretro"; src="https://archive.org/download/metal-gear-solid-2-substance-usa/";;
*"/xbox/XISO M-Z/"*) core="xemu_libretro"; src="https://archive.org/download/microsoft-xbox-xemu.xisoready-software-collection-part-2/";;
*"/xbox/XISO Extra/"*) core="xemu_libretro"; src="https://archive.org/download/microsoft-xbox-xemu-ready-software-collection-part-3/";;
*"/xbox360/Redump/"*) core="xenia_edge_libretro"; ext="iso"; src="https://archive.org/download/redump-microsoft-xbox-360-games-myrient-unique-files/";;
*"/studio2/MAME/"*) core="mame_libretro studio2 -gameflix_lua studio2 -cart"; src="https://archive.org/download/mame-sl/mame-sl/studio2.zip/studio2/";;
*"/channelf/NoIntro/"*) core="freechaf_libretro"; src="https://archive.org/download/ni-roms/roms/Fairchild%20-%20Channel%20F.zip/";;
*"/channelf/Games/"*) core="freechaf_libretro"; src="https://archive.org/download/tosec-main/Fairchild/VES%20%26%20Channel%20F/Games/Fairchild%20VES%20%26%20Channel%20F%20-%20Games%20%28TOSEC-v2023-10-03%29.zip/";;
*"/channelf/Demo/"*) core="freechaf_libretro"; src="https://archive.org/download/tosec-main/Fairchild/VES%20%26%20Channel%20F/Demos/Fairchild%20VES%20%26%20Channel%20F%20-%20Demos%20%28TOSEC-v2023-10-03%29.zip/";;
*"/channelf/MAME/"*) core="mame_libretro channelf -cart"; src="https://archive.org/download/mame-sl/mame-sl/channelf.zip/channelf/";;
*"/vectrex/NoIntro/"*) core="vecx_libretro"; src="https://archive.org/download/ni-roms/roms/GCE%20-%20Vectrex.zip/";;
*"/vectrex/TOSEC/"*) core="vecx_libretro"; src="https://archive.org/download/tosec-main/GCE/Vectrex/Games/GCE%20Vectrex%20-%20Games%20%28TOSEC-v2023-10-03%29.zip/";;
*"/vectrex/Demo Music/"*) core="vecx_libretro"; src="https://archive.org/download/tosec-main/GCE/Vectrex/Demos/Music/GCE%20Vectrex%20-%20Demos%20-%20Music%20%28TOSEC-v2012-02-27%29.zip/";;
*"/vectrex/Demo Slideshows/"*) core="vecx_libretro"; src="https://archive.org/download/tosec-main/GCE/Vectrex/Demos/Slideshows/GCE%20Vectrex%20-%20Demos%20-%20Slideshows%20%28TOSEC-v2012-02-27%29.zip/";;
*"/vectrex/Demo Various/"*) core="vecx_libretro"; src="https://archive.org/download/tosec-main/GCE/Vectrex/Demos/Various/GCE%20Vectrex%20-%20Demos%20-%20Various%20%28TOSEC-v2025-01-15%29.zip/";;
*"/vectrex/MAME/"*) core="mame_libretro vectrex -cart"; src="https://archive.org/download/mame-sl/mame-sl/vectrex.zip/vectrex/";;
*"/odyssey2/NoIntro/"*) core="o2em_libretro"; src="https://archive.org/download/ni-roms/roms/Magnavox%20-%20Odyssey%202.zip/";;
*"/odyssey2/TOSEC/"*) core="o2em_libretro"; src="https://archive.org/download/tosec-main/Magnavox/Odyssey2/Games/Magnavox%20Odyssey2%20-%20Games%20%28TOSEC-v2021-07-25%29.zip/";;
*"/odyssey2/Edu/"*) core="o2em_libretro"; src="https://archive.org/download/tosec-main/Magnavox/Odyssey2/Educational/Magnavox%20Odyssey2%20-%20Educational%20%28TOSEC-v2011-02-22%29.zip/";;
*"/odyssey2/MAME/"*) core="mame_libretro videopac -cart"; src="https://archive.org/download/mame-sl/mame-sl/videopac.zip/videopac/";;
*"/videopacplus/NoIntro/"*) core="o2em_libretro"; src="https://archive.org/download/ni-roms/roms/Philips%20-%20Videopac%2B.zip/";;
*"/videopacplus/TOSEC/"*) core="o2em_libretro"; src="https://archive.org/download/tosec-main/Philips/Videopac%2B/Games/Philips%20Videopac%2B%20-%20Games%20%28TOSEC-v2021-12-11%29.zip/";;
*"/videopacplus/Demo/"*) core="o2em_libretro"; src="https://archive.org/download/tosec-main/Philips/Videopac%2B/Demos/Philips%20Videopac%2B%20-%20Demos%20%28TOSEC-v2023-08-29%29.zip/";;
*"/intellivision/NoIntro/"*) core="freeintv_libretro"; src="https://archive.org/download/ni-roms/roms/Mattel%20-%20Intellivision.zip/";;
*"/intellivision/TOSEC/"*) core="freeintv_libretro"; src="https://archive.org/download/tosec-main/Mattel/Intellivision/Games/%5BBIN%5D/Mattel%20Intellivision%20-%20Games%20-%20%5BBIN%5D%20%28TOSEC-v2023-10-03%29.zip/";;
*"/intellivision/Demo [BIN]/"*) core="freeintv_libretro"; src="https://archive.org/download/tosec-main/Mattel/Intellivision/Demos/%5BBIN%5D/Mattel%20Intellivision%20-%20Demos%20-%20%5BBIN%5D%20%28TOSEC-v2018-07-01%29.zip/";;
*"/intellivision/Demo [Multipart]/"*) core="freeintv_libretro"; src="https://archive.org/download/tosec-main/Mattel/Intellivision/Demos/%5BMultipart%5D/Mattel%20Intellivision%20-%20Demos%20-%20%5BMultipart%5D%20%28TOSEC-v2018-07-01%29.zip/";;
*"/intellivision/Edu/"*) core="freeintv_libretro"; src="https://archive.org/download/tosec-main/Mattel/Intellivision/Educational/Mattel%20Intellivision%20-%20Educational%20%28TOSEC-v2021-07-25%29.zip/";;
*"/intellivision/MAME/"*) core="mame_libretro intv -cart"; src="https://archive.org/download/mame-sl/mame-sl/intv.zip/intv/";;
*"/intellivision/ECS MAME/"*) core="mame_libretro intvecs -cart"; src="https://archive.org/download/mame-sl/mame-sl/intvecs.zip/intvecs/";;
*"/colecovision/NoIntro/"*) core="gearcoleco_libretro"; src="https://archive.org/download/ni-roms/roms/Coleco%20-%20ColecoVision.zip/";;
*"/colecovision/TOSEC/"*) core="gearcoleco_libretro"; src="https://archive.org/download/tosec-main/Coleco/ColecoVision/Games/Coleco%20ColecoVision%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/colecovision/Demo/"*) core="gearcoleco_libretro"; src="https://archive.org/download/tosec-main/Coleco/ColecoVision/Demos/Coleco%20ColecoVision%20-%20Demos%20%28TOSEC-v2015-05-07%29.zip/";;
*"/colecovision/Edu/"*) core="gearcoleco_libretro"; src="https://archive.org/download/tosec-main/Coleco/ColecoVision/Educational/Coleco%20ColecoVision%20-%20Educational%20%28TOSEC-v2015-05-07%29.zip/";;
*"/colecovision/MAME/"*) core="mame_libretro coleco -cart"; src="https://archive.org/download/mame-sl/mame-sl/coleco.zip/coleco/";;
*"/colecovision/Homebrew MAME/"*) core="mame_libretro coleco -cart"; src="https://archive.org/download/mame-sl/mame-sl/coleco_homebrew.zip/coleco_homebrew/";;
*"/ctvboy/MAME/"*) core="mame_libretro ctvboy -cart"; src="https://archive.org/download/mame-sl/mame-sl/ctvboy.zip/ctvboy/";;
*"/astrocade/NoIntro/"*) core="mame_libretro astrocde -cart"; src="https://archive.org/download/ni-roms/roms/Bally%20-%20Astrocade.zip/";;
*"/astrocade/TOSEC/"*) core="mame_libretro astrocde -cart"; src="https://archive.org/download/tosec-main/Bally/Professional%20Arcade%20%26%20Astrocade/Compilations/Games/%5BBIN%5D/Bally%20Professional%20Arcade%20%26%20Astrocade%20-%20Compilations%20-%20Games%20-%20%5BBIN%5D%20%28TOSEC-v2017-09-03%29.zip/";;
*"/astrocade/Demo [BIN]/"*) core="mame_libretro astrocde -cart"; src="https://archive.org/download/tosec-main/Bally/Professional%20Arcade%20%26%20Astrocade/Demos/%5BBIN%5D/Bally%20Professional%20Arcade%20%26%20Astrocade%20-%20Demos%20-%20%5BBIN%5D%20%28TOSEC-v2017-09-03%29.zip/";;
*"/astrocade/Demo [PRG]/"*) core="mame_libretro astrocde -cart"; src="https://archive.org/download/tosec-main/Bally/Professional%20Arcade%20%26%20Astrocade/Demos/%5BPRG%5D/Bally%20Professional%20Arcade%20%26%20Astrocade%20-%20Demos%20-%20%5BPRG%5D%20%28TOSEC-v2017-09-03%29.zip/";;
*"/astrocade/Demo [WAV]/"*) core="mame_libretro astrocde -cart"; src="https://archive.org/download/tosec-main/Bally/Professional%20Arcade%20%26%20Astrocade/Demos/%5BWAV%5D/Bally%20Professional%20Arcade%20%26%20Astrocade%20-%20Demos%20-%20%5BWAV%5D%20%28TOSEC-v2017-09-03%29.zip/";;
*"/astrocade/Edu [BIN]/"*) core="mame_libretro astrocde -cart"; src="https://archive.org/download/tosec-main/Bally/Professional%20Arcade%20%26%20Astrocade/Educational/%5BBIN%5D/Bally%20Professional%20Arcade%20%26%20Astrocade%20-%20Educational%20-%20%5BBIN%5D%20%28TOSEC-v2013-12-13%29.zip/";;
*"/astrocade/Edu [PRG]/"*) core="mame_libretro astrocde -cart"; src="https://archive.org/download/tosec-main/Bally/Professional%20Arcade%20%26%20Astrocade/Educational/%5BPRG%5D/Bally%20Professional%20Arcade%20%26%20Astrocade%20-%20Educational%20-%20%5BPRG%5D%20%28TOSEC-v2017-07-25%29.zip/";;
*"/astrocade/Edu [WAV]/"*) core="mame_libretro astrocde -cart"; src="https://archive.org/download/tosec-main/Bally/Professional%20Arcade%20%26%20Astrocade/Educational/%5BWAV%5D/Bally%20Professional%20Arcade%20%26%20Astrocade%20-%20Educational%20-%20%5BWAV%5D%20%28TOSEC-v2017-09-03%29.zip/";;
*"/astrocade/MAME/"*) core="mame_libretro astrocde -cart"; src="https://archive.org/download/mame-sl/mame-sl/astrocde.zip/astrocde/";;
*"/apfm1000/NoIntro/"*) core="mame_libretro apfm1000 -cart"; src="https://archive.org/download/ni-roms/roms/APF%20-%20MP-1000.zip/";;
*"/apfm1000/TOSEC/"*) core="mame_libretro apfm1000 -cart"; src="https://archive.org/download/tosec-main/APF/M-1000/Compilations/Games/APF%20M-1000%20-%20Compilations%20-%20Games%20%28TOSEC-v2018-03-08%29.zip/";;
*"/apfm1000/Demo/"*) core="mame_libretro apfm1000 -cart"; src="https://archive.org/download/tosec-main/APF/M-1000/Demos/APF%20M-1000%20-%20Demos%20%28TOSEC-v2018-03-08%29.zip/";;
*"/apfm1000/MAME/"*) core="mame_libretro apfm1000 -cart"; src="https://archive.org/download/mame-sl/mame-sl/apfm1000.zip/apfm1000/";;
*"/apfm1000/Cass MAME/"*) core="mame_libretro apfimag -cart basic -gameflix_tape '\n\nCLOAD\n|RUN\n|8||0.2' -cass"; src="https://archive.org/download/mame-sl/mame-sl/apfimag_cass.zip/apfimag_cass/";;
*"/crvision/NoIntro/"*) core="mame_libretro crvision -cart"; src="https://archive.org/download/ni-roms/roms/VTech%20-%20CreatiVision.zip/";;
*"/crvision/TOSEC/"*) core="mame_libretro crvision -cart"; src="https://archive.org/download/tosec-main/VTech/Laser%202001%20%26%20CreatiVision/Games/VTech%20Laser%202001%20%26%20CreatiVision%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/crvision/MAME/"*) core="mame_libretro crvision -cart"; src="https://archive.org/download/mame-sl/mame-sl/crvision.zip/crvision/";;
*"/arcadia/NoIntro/"*) core="mame_libretro arcadia -cart"; src="https://archive.org/download/ni-roms/roms/Emerson%20-%20Arcadia%202001.zip/";;
*"/arcadia/TOSEC/"*) core="mame_libretro arcadia -cart"; src="https://archive.org/download/tosec-main/Emerson/Arcadia%202001/Games/Emerson%20Arcadia%202001%20-%20Games%20%28TOSEC-v2011-02-22%29.zip/";;
*"/arcadia/MAME/"*) core="mame_libretro arcadia -cart"; src="https://archive.org/download/mame-sl/mame-sl/arcadia.zip/arcadia/";;
*"/vc4000/NoIntro/"*) core="mame_libretro vc4000 -cart"; src="https://archive.org/download/ni-roms/roms/Interton%20-%20VC%204000.zip/";;
*"/vc4000/MAME/"*) core="mame_libretro vc4000 -cart"; src="https://archive.org/download/mame-sl/mame-sl/vc4000.zip/vc4000/";;
*"/database/MAME/"*) core="mame_libretro database -cart"; src="https://archive.org/download/mame-sl/mame-sl/database.zip/database/";;
*"/cx3000tc/MAME/"*) core="mame_libretro cx3000tc -cart"; src="https://archive.org/download/mame-sl/mame-sl/cx3000tc.zip/cx3000tc/";;
*"/unichamp/MAME/"*) core="mame_libretro unichamp -cart"; src="https://archive.org/download/mame-sl/mame-sl/unichamp.zip/unichamp/";;
*"/pdp1/MAME/"*) core="mame_libretro pdp1 -ptap1"; src="https://archive.org/download/mame-sl/mame-sl/pdp1_ptp.zip/pdp1_ptp/";;
*"/sol20/MAME/"*) core="mame_libretro sol20 -gameflix_tape '||5||||usage' -cass1"; src="https://archive.org/download/mame-sl/mame-sl/sol20_cass.zip/sol20_cass/";;
*"/trs80/Model III/"*) core="mame_libretro trs80m3 -gameflix_lua trsbas -gameflix_nomedia"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%20III/Games/%5BBAS%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%20III%20-%20Games%20-%20%5BBAS%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/trs80/Model 4/"*) core="mame_libretro trs80m3 -quik"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%204/Games/%5BAPP%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%204%20-%20Games%20-%20%5BAPP%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/trs80/Demo [BAS] M4/"*) core="mame_libretro trs80m3 -quik"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%204/Demos/%5BBAS%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%204%20-%20Demos%20-%20%5BBAS%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/trs80/Demo [CMD] M4/"*) core="mame_libretro trs80m3 -quik"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%204/Demos/%5BCMD%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%204%20-%20Demos%20-%20%5BCMD%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/trs80/Demo [DSK]/"*) core="mame_libretro trs80m3 -flop1"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%204/Demos/%5BDSK%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%204%20-%20Demos%20-%20%5BDSK%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/trs80/Demo [GRA]/"*) core="mame_libretro trs80m3 -quik"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%204/Demos/%5BGRA%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%204%20-%20Demos%20-%20%5BGRA%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/trs80/Edu [BAS] M4/"*) core="mame_libretro trs80m3 -quik"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%204/Educational/%5BBAS%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%204%20-%20Educational%20-%20%5BBAS%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/trs80/Edu [CMD] M4/"*) core="mame_libretro trs80m3 -quik"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%204/Educational/%5BCMD%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%204%20-%20Educational%20-%20%5BCMD%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/trs80/Edu [DSK] M4/"*) core="mame_libretro trs80m3 -flop1"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%204/Educational/%5BDSK%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%204%20-%20Educational%20-%20%5BDSK%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/trs80/Edu [JCL]/"*) core="mame_libretro trs80m3 -quik"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%204/Educational/%5BJCL%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%204%20-%20Educational%20-%20%5BJCL%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/trs80/Edu [LST]/"*) core="mame_libretro trs80m3 -quik"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%204/Educational/%5BLST%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%204%20-%20Educational%20-%20%5BLST%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/trs80/Demo [BAS] M3/"*) core="mame_libretro trs80m3 -gameflix_lua trsbas -gameflix_nomedia"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%20III/Demos/%5BBAS%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%20III%20-%20Demos%20-%20%5BBAS%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/trs80/Demo [CMD] M3/"*) core="mame_libretro trs80m3 -quik"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%20III/Demos/%5BCMD%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%20III%20-%20Demos%20-%20%5BCMD%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/trs80/Edu [BAS] M3/"*) core="mame_libretro trs80m3 -gameflix_lua trsbas -gameflix_nomedia"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%20III/Educational/%5BBAS%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%20III%20-%20Educational%20-%20%5BBAS%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/trs80/Edu [CMD] M3/"*) core="mame_libretro trs80m3 -quik"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%20III/Educational/%5BCMD%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%20III%20-%20Educational%20-%20%5BCMD%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/trs80/Edu [DMK]/"*) core="mame_libretro trs80m3 -flop1"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%20III/Educational/%5BDMK%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%20III%20-%20Educational%20-%20%5BDMK%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/trs80/Edu [DSK] M3/"*) core="mame_libretro trs80m3 -flop1"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Model%20III/Educational/%5BDSK%5D/Tandy%20Radio%20Shack%20TRS-80%20Model%20III%20-%20Educational%20-%20%5BDSK%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/trs80/MAME/"*) core="mame_libretro trs80m3 -gameflix_tape '\r||3|1' -quik"; src="https://archive.org/download/mame-sl/mame-sl/trs80_quik.zip/trs80_quik/";;
*"/trs80/Cass MAME/"*) core="mame_libretro trs80m3 -gameflix_tape '\r\r\r\r\r\r\r\rCLOAD\r|RUN\r|3|60|0.3' -cass"; src="https://archive.org/download/mame-sl/mame-sl/trs80_cass.zip/trs80_cass/";;
*"/trs80/Flop MAME/"*) core="mame_libretro trs80m3 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/trs80_flop.zip/trs80_flop/";;
*"/trs80/Model II MAME/"*) core="mame_libretro trs80m2 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/trs80m2.zip/trs80m2/";;
*"/sorcerer/Cart MAME/"*) core="mame_libretro sorcerer -cart"; src="https://archive.org/download/mame-sl/mame-sl/sorcerer_cart.zip/sorcerer_cart/";;
*"/sorcerer/Cass MAME/"*) core="mame_libretro sorcerer -gameflix_tape 'LOG\n||4||0.1' -cass1"; src="https://archive.org/download/mame-sl/mame-sl/sorcerer_cass.zip/sorcerer_cass/";;
*"/sorcerer/Flop MAME/"*) core="mame_libretro sorcererd -flop1"; src="https://archive.org/download/mame-sl/mame-sl/sorcerer_flop.zip/sorcerer_flop/";;
*"/z80ne/Cass MAME/"*) core="mame_libretro z80net -cass1"; src="https://archive.org/download/mame-sl/mame-sl/z80ne_cass.zip/z80ne_cass/";;
*"/z80ne/Flop MAME/"*) core="mame_libretro z80netf -flop1"; src="https://archive.org/download/mame-sl/mame-sl/z80ne_flop.zip/z80ne_flop/";;
*"/osborne1/MAME/"*) core="mame_libretro osborne1 -gameflix_tape '\r||15|1' -flop1"; src="https://archive.org/download/mame-sl/mame-sl/osborne1.zip/osborne1/";;
*"/nascom/Snap MAME/"*) core="mame_libretro nascom2 -gameflix_tape 'E1000\n||3|1' -dump1"; src="https://archive.org/download/mame-sl/mame-sl/nascom_snap.zip/nascom_snap/";;
*"/nascom/Flop MAME/"*) core="mame_libretro nascom2 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/nascom_flop.zip/nascom_flop/";;
*"/nascom/ROM MAME/"*) core="mame_libretro nascom2 -rom1"; src="https://archive.org/download/mame-sl/mame-sl/nascom_socket.zip/nascom_socket/";;
*"/abc80/Flop MAME/"*) core="mame_libretro abc80 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/abc80_flop.zip/abc80_flop/";;
*"/abc80/Cass MAME/"*) core="mame_libretro abc80 -cass"; src="https://archive.org/download/mame-sl/mame-sl/abc80_cass.zip/abc80_cass/";;
*"/abc80/ROM MAME/"*) core="mame_libretro abc80 -cart"; src="https://archive.org/download/mame-sl/mame-sl/abc80_rom.zip/abc80_rom/";;
*"/kaypro/MAME/"*) core="mame_libretro kaypro2x -flop1"; src="https://archive.org/download/mame-sl/mame-sl/kaypro.zip/kaypro/";;
*"/galaxy/MAME/"*) core="mame_libretro galaxy -gameflix_tape 'OLD\n|RUN\n|4' -cass"; src="https://archive.org/download/mame-sl/mame-sl/galaxy.zip/galaxy/";;
*"/special/MAME/"*) core="mame_libretro special -gameflix_lua rksrun -gameflix_nomedia"; src="https://archive.org/download/mame-sl/mame-sl/special_cass.zip/special_cass/";;
*"/special/Flop MAME/"*) core="mame_libretro specimx -flop1"; src="https://archive.org/download/mame-sl/mame-sl/special_flop.zip/special_flop/";;
*"/apogee/MAME/"*) core="mame_libretro apogee -autoboot_command 'I\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/apogee.zip/apogee/";;
*"/radio86/MAME/"*) core="mame_libretro radio86 -gameflix_rk be -cass"; src="https://archive.org/download/mame-sl/mame-sl/radio86_cass.zip/radio86_cass/";;
*"/mikrosha/MAME/"*) core="mame_libretro mikrosha -gameflix_rk be -cass"; src="https://archive.org/download/mame-sl/mame-sl/mikrosha_cass.zip/mikrosha_cass/";;
*"/mikrosha/Cart MAME/"*) core="mame_libretro mikrosha -cart"; src="https://archive.org/download/mame-sl/mame-sl/mikrosha_cart.zip/mikrosha_cart/";;
*"/partner/Cass MAME/"*) core="mame_libretro partner -gameflix_rk le -cass"; src="https://archive.org/download/mame-sl/mame-sl/partner_cass.zip/partner_cass/";;
*"/partner/Flop MAME/"*) core="mame_libretro partner -flop1"; src="https://archive.org/download/mame-sl/mame-sl/partner_flop.zip/partner_flop/";;
*"/korvet/MAME/"*) core="mame_libretro korvet -flop1"; src="https://archive.org/download/mame-sl/mame-sl/korvet_flop.zip/korvet_flop/";;
*"/microtan/MAME/"*) core="mame_libretro mt65 -snapshot"; src="https://archive.org/download/mame-sl/mame-sl/mt65_snap.zip/mt65_snap/";;
*"/atom/TOSEC/"*) core="mame_libretro atom -cass"; src="https://archive.org/download/tosec-main/Acorn/Atom/Compilations/Games/Acorn%20Atom%20-%20Compilations%20-%20Games%20%28TOSEC-v2018-03-08%29.zip/";;
*"/atom/MAME/"*) core="mame_libretro atom -flop1"; src="https://archive.org/download/mame-sl/mame-sl/atom_flop.zip/atom_flop/";;
*"/atom/ROM MAME/"*) core="mame_libretro atom -cart"; src="https://archive.org/download/mame-sl/mame-sl/atom_rom.zip/atom_rom/";;
*"/atom/Cass MAME/"*) core="mame_libretro atom -cass"; src="https://archive.org/download/mame-sl/mame-sl/atom_cass.zip/atom_cass/";;
*"/interact/MAME/"*) core="mame_libretro interact -gameflix_lua interact -cass"; src="https://archive.org/download/mame-sl/mame-sl/interact.zip/interact/";;
*"/spc1000/MAME/"*) core="mame_libretro spc1000 -gameflix_tape 'LOAD\n|RUN\n|6|||B|usage' -cass"; src="https://archive.org/download/mame-sl/mame-sl/spc1000_cass.zip/spc1000_cass/";;
*"/cgenie/TOSEC/"*) core="mame_libretro cgenie -autoboot_command 'CLOAD\nRUN\n' -autoboot_delay 2 -cass"; src="https://archive.org/download/tosec-main/EACA/EG2000%20Colour%20Genie/Compilations/Games/%5BCGD%5D/EACA%20EG2000%20Colour%20Genie%20-%20Compilations%20-%20Games%20-%20%5BCGD%5D%20%28TOSEC-v2020-10-26%29.zip/";;
*"/cgenie/Demo/"*) core="mame_libretro cgenie -ramsize 32k -gameflix_lua cgrun -gameflix_nomedia"; src="https://archive.org/download/tosec-main/EACA/EG2000%20Colour%20Genie/Demos/EACA%20EG2000%20Colour%20Genie%20-%20Demos%20%28TOSEC-v2021-02-12%29.zip/";;
*"/cgenie/Edu/"*) core="mame_libretro cgenie -ramsize 32k -gameflix_lua cgrun -gameflix_nomedia"; src="https://archive.org/download/tosec-main/EACA/EG2000%20Colour%20Genie/Educational/EACA%20EG2000%20Colour%20Genie%20-%20Educational%20%28TOSEC-v2021-02-12%29.zip/";;
*"/cgenie/Cass MAME/"*) core="mame_libretro cgenie -ramsize 32k -gameflix_tape 'CLOAD\n|RUN\n|8|||\n|usage' -cass"; src="https://archive.org/download/mame-sl/mame-sl/cgenie_cass.zip/cgenie_cass/";;
*"/dragon64/TOSEC/"*) core="mame_libretro dragon64 -gameflix_tape 'CLOAD\n|RUN\n|6|60|||ml' -cass"; src="https://archive.org/download/tosec-main/Dragon%20Data/Dragon/Games/%5BBIN%5D/Dragon%20Data%20Dragon%20-%20Games%20-%20%5BBIN%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/dragon64/Demo/"*) core="mame_libretro dragon64 -gameflix_tape 'CLOAD\n|RUN\n|6|60|||ml' -cass"; src="https://archive.org/download/tosec-main/Dragon%20Data/Dragon/Demos/Dragon%20Data%20Dragon%20-%20Demos%20%28TOSEC-v2014-01-23%29.zip/";;
*"/dragon64/Edu/"*) core="mame_libretro dragon64 -gameflix_tape 'CLOAD\n|RUN\n|6|60|||ml' -cass"; src="https://archive.org/download/tosec-main/Dragon%20Data/Dragon/Educational/Dragon%20Data%20Dragon%20-%20Educational%20%28TOSEC-v2014-01-23%29.zip/";;
*"/dragon64/MAME/"*) core="mame_libretro dragon64 -gameflix_tape 'CLOADM\n|EXEC\n|6|60' -cass"; src="https://archive.org/download/mame-sl/mame-sl/dragon_cass.zip/dragon_cass/";;
*"/dragon64/Flop MAME/"*) core="mame_libretro dragon64 -gameflix_tape 'BOOT\n||4||||usage+dragon' -flop1"; src="https://archive.org/download/mame-sl/mame-sl/dragon_flop.zip/dragon_flop/";;
*"/dragon64/Cart MAME/"*) core="mame_libretro dragon64 -cart"; src="https://archive.org/download/mame-sl/mame-sl/dragon_cart.zip/dragon_cart/";;
*"/dragon64/OS-9 MAME/"*) core="mame_libretro dragon64 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/dragon_os9.zip/dragon_os9/";;
*"/dragon64/Flex MAME/"*) core="mame_libretro dragon64 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/dragon_flex.zip/dragon_flex/";;
*"/dragon64/Alpha Flop MAME/"*) core="mame_libretro dragon64 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/dgnalpha_flop.zip/dgnalpha_flop/";;
*"/oric1/Games [TAP]/"*) core="oricutron_libretro oric1"; src="https://archive.org/download/tosec-main/Tangerine/Oric-1%20%26%20Oric%20Atmos/Games/%5BTAP%5D/Tangerine%20Oric-1%20%26%20Oric%20Atmos%20-%20Games%20-%20%5BTAP%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/oric1/Edu [TAP]/"*) core="oricutron_libretro oric1"; src="https://archive.org/download/tosec-main/Tangerine/Oric-1%20%26%20Oric%20Atmos/Educational/%5BTAP%5D/Tangerine%20Oric-1%20%26%20Oric%20Atmos%20-%20Educational%20-%20%5BTAP%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/oricatmos/TAP/"*) core="mame_libretro orica -gameflix_lua oric -cass"; src="https://archive.org/download/tosec-main/Tangerine/Oric-1%20%26%20Oric%20Atmos/Compilations/Games/%5BDSK%5D/Tangerine%20Oric-1%20%26%20Oric%20Atmos%20-%20Compilations%20-%20Games%20-%20%5BDSK%5D%20%28TOSEC-v2021-12-11%29.zip/";;
*"/oricatmos/Demo [DSK]/"*) core="mame_libretro orica -autoboot_command 'CLOAD\"\"\n' -autoboot_delay 4 -cass"; src="https://archive.org/download/tosec-main/Tangerine/Oric-1%20%26%20Oric%20Atmos/Demos/%5BDSK%5D/Tangerine%20Oric-1%20%26%20Oric%20Atmos%20-%20Demos%20-%20%5BDSK%5D%20%28TOSEC-v2021-12-11%29.zip/";;
*"/oricatmos/Demo [TAP]/"*) core="mame_libretro orica -gameflix_lua oric -cass"; src="https://archive.org/download/tosec-main/Tangerine/Oric-1%20%26%20Oric%20Atmos/Demos/%5BTAP%5D/Tangerine%20Oric-1%20%26%20Oric%20Atmos%20-%20Demos%20-%20%5BTAP%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/oricatmos/Edu [DSK]/"*) core="mame_libretro orica -autoboot_command 'CLOAD\"\"\n' -autoboot_delay 4 -cass"; src="https://archive.org/download/tosec-main/Tangerine/Oric-1%20%26%20Oric%20Atmos/Educational/%5BDSK%5D/Tangerine%20Oric-1%20%26%20Oric%20Atmos%20-%20Educational%20-%20%5BDSK%5D%20%28TOSEC-v2021-12-11%29.zip/";;
*"/oricatmos/Edu [TAP]/"*) core="mame_libretro orica -gameflix_lua oric -cass"; src="https://archive.org/download/tosec-main/Tangerine/Oric-1%20%26%20Oric%20Atmos/Educational/%5BTAP%5D/Tangerine%20Oric-1%20%26%20Oric%20Atmos%20-%20Educational%20-%20%5BTAP%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/oricatmos/MAME/"*) core="mame_libretro orica -gameflix_lua oric -cass"; src="https://archive.org/download/mame-sl/mame-sl/oric1_cass.zip/oric1_cass/";;
*"/telestrat/Games/"*) core="oricutron_libretro telestrat"; src="https://archive.org/download/tosec-main/Tangerine/Oric%20Telestrat/Games/%5BDSK%5D/Tangerine%20Oric%20Telestrat%20-%20Games%20-%20%5BDSK%5D%20%28TOSEC-v2021-12-11%29.zip/";;
*"/telestrat/Demos/"*) core="oricutron_libretro telestrat"; src="https://archive.org/download/tosec-main/Tangerine/Oric%20Telestrat/Demos/%5BDSK%5D/Tangerine%20Oric%20Telestrat%20-%20Demos%20-%20%5BDSK%5D%20%28TOSEC-v2021-12-11%29.zip/";;
*"/telestrat/Applications/"*) core="oricutron_libretro telestrat"; src="https://archive.org/download/tosec-main/Tangerine/Oric%20Telestrat/Applications/%5BDSK%5D/Tangerine%20Oric%20Telestrat%20-%20Applications%20-%20%5BDSK%5D%20%28TOSEC-v2021-12-11%29.zip/";;
*"/telestrat/OS/"*) core="oricutron_libretro telestrat"; src="https://archive.org/download/tosec-main/Tangerine/Oric%20Telestrat/Operating%20Systems/%5BDSK%5D/Tangerine%20Oric%20Telestrat%20-%20Operating%20Systems%20-%20%5BDSK%5D%20%28TOSEC-v2021-12-11%29.zip/";;
*"/camplynx/MAME/"*) core="mame_libretro lynx48k -gameflix_tape 'LOAD \"\"\n||5||||usage' -cass"; src="https://archive.org/download/mame-sl/mame-sl/camplynx_cass.zip/camplynx_cass/";;
*"/camplynx/Flop MAME/"*) core="mame_libretro lynx128k -flop1"; src="https://archive.org/download/mame-sl/mame-sl/camplynx_flop.zip/camplynx_flop/";;
*"/orao/MAME/"*) core="mame_libretro orao103 -gameflix_lua oraot -cass"; src="https://archive.org/download/mame-sl/mame-sl/orao.zip/orao/";;
*"/vg5k/MAME/"*) core="mame_libretro vg5k -gameflix_tape 'CLOAD\n|RUN\n|5' -cass"; src="https://archive.org/download/mame-sl/mame-sl/vg5k.zip/vg5k/";;
*"/pegasus/MAME/"*) core="mame_libretro pegasus -rom1"; src="https://archive.org/download/mame-sl/mame-sl/pegasus_cart.zip/pegasus_cart/";;
*"/juku/MAME/"*) core="mame_libretro juku -flop1"; src="https://archive.org/download/mame-sl/mame-sl/juku.zip/juku/";;
*"/alice/A32 MAME/"*) core="mame_libretro alice32 -autoboot_command 'CLOAD\nRUN\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/alice32.zip/alice32/";;
*"/alice/A90 MAME/"*) core="mame_libretro alice90 -autoboot_command 'CLOAD\nRUN\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/alice90.zip/alice90/";;
*"/mc10/TOSEC/"*) core="mame_libretro mc10 -ramsize 20K -gameflix_tape 'CLOAD\n|RUN\n|5||||ml' -cass"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20MC-10/Various/Tandy%20Radio%20Shack%20TRS-80%20MC-10%20-%20Various%20%28TOSEC-v2014-05-29%29.zip/";;
*"/mc10/MAME/"*) core="mame_libretro mc10 -ramsize 20K -gameflix_tape 'CLOAD\n|RUN\n|5||||ml' -cass"; src="https://archive.org/download/mame-sl/mame-sl/mc10.zip/mc10/";;
*"/laser310/200 VZ/"*) core="mame_libretro laser310 -mem laser_64k -autoboot_command 'RUN\n' -autoboot_delay 3 -dump"; src="https://archive.org/download/tosec-main/VTech/Laser%20200/Games/%5BVZ%5D/VTech%20Laser%20200%20-%20Games%20-%20%5BVZ%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/laser310/200 App/"*) core="mame_libretro laser310 -mem laser_64k -autoboot_command 'RUN\n' -autoboot_delay 3 -dump"; src="https://archive.org/download/tosec-main/VTech/Laser%20200/Applications/VTech%20Laser%20200%20-%20Applications%20%28TOSEC-v2014-07-30%29.zip/";;
*"/laser310/310 App/"*) core="mame_libretro laser310 -mem laser_64k -autoboot_command 'RUN\n' -autoboot_delay 3 -dump"; src="https://archive.org/download/tosec-main/VTech/Laser%20310/Applications/VTech%20Laser%20310%20-%20Applications%20%28TOSEC-v2014-01-21%29.zip/";;
*"/laser310/Demo [CVZ]/"*) core="mame_libretro laser310 -mem laser_64k -autoboot_command 'RUN\n' -autoboot_delay 3 -dump"; src="https://archive.org/download/tosec-main/VTech/Laser%20200/Demos/%5BCVZ%5D/VTech%20Laser%20200%20-%20Demos%20-%20%5BCVZ%5D%20%28TOSEC-v2014-07-30%29.zip/";;
*"/laser310/Demo [VZ]/"*) core="mame_libretro laser310 -mem laser_64k -autoboot_command 'RUN\n' -autoboot_delay 3 -dump"; src="https://archive.org/download/tosec-main/VTech/Laser%20200/Demos/%5BVZ%5D/VTech%20Laser%20200%20-%20Demos%20-%20%5BVZ%5D%20%28TOSEC-v2014-07-30%29.zip/";;
*"/laser310/MAME/"*) core="mame_libretro laser310 -mem laser_64k -autoboot_command 'RUN\n' -autoboot_delay 3 -dump"; src="https://archive.org/download/mame-sl/mame-sl/vz_snap.zip/vz_snap/";;
*"/laser310/Cass MAME/"*) core="mame_libretro laser310 -mem laser_64k -autoboot_command 'CLOAD\nRUN\n' -autoboot_delay 2 -cass"; src="https://archive.org/download/mame-sl/mame-sl/vz_cass.zip/vz_cass/";;
*"/laser310/350/500/700 Cass MAME/"*) core="mame_libretro laser500 -gameflix_tape 'CLOAD\n|RUN\n|8' -cass"; src="https://archive.org/download/mame-sl/mame-sl/vtech2_cass.zip/vtech2_cass/";;
*"/bk/TOSEC/"*) core="bk_libretro"; src="https://archive.org/download/tosec-main/Elektronika/BK-0011-411/Games/Elektronika%20BK-0011-411%20-%20Games%20%28TOSEC-v2014-01-23%29.zip/";;
*"/bk/App/"*) core="bk_libretro"; src="https://archive.org/download/tosec-main/Elektronika/BK-0010-0011M/Applications/Elektronika%20BK-0010-0011M%20-%20Applications%20%28TOSEC-v2014-01-23%29.zip/";;
*"/bk/Demo [BIN]/"*) core="bk_libretro"; src="https://archive.org/download/tosec-main/Elektronika/BK-0010-0011M/Demos/%5BBIN%5D/Elektronika%20BK-0010-0011M%20-%20Demos%20-%20%5BBIN%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/bk/Demo [IMG]/"*) core="bk_libretro"; src="https://archive.org/download/tosec-main/Elektronika/BK-0010-0011M/Demos/%5BIMG%5D/Elektronika%20BK-0010-0011M%20-%20Demos%20-%20%5BIMG%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/bk/Demo [Multipart]/"*) core="bk_libretro"; src="https://archive.org/download/tosec-main/Elektronika/BK-0010-0011M/Demos/%5BMultipart%5D/Elektronika%20BK-0010-0011M%20-%20Demos%20-%20%5BMultipart%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/bk/Demo [V0]/"*) core="bk_libretro"; src="https://archive.org/download/tosec-main/Elektronika/BK-0010-0011M/Demos/%5BV0%5D/Elektronika%20BK-0010-0011M%20-%20Demos%20-%20%5BV0%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/bk/Demo [WAV]/"*) core="bk_libretro"; src="https://archive.org/download/tosec-main/Elektronika/BK-0010-0011M/Demos/%5BWAV%5D/Elektronika%20BK-0010-0011M%20-%20Demos%20-%20%5BWAV%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/bk/MAME/"*) core="mame_libretro bk0010 -gameflix_tape '||5||||usage' -cass"; src="https://archive.org/download/mame-sl/mame-sl/bk0010.zip/bk0010/";;
*"/pmd85/MAME/"*) core="mame_libretro pmd852a -gameflix_lua pmd85 -cass"; src="https://archive.org/download/mame-sl/mame-sl/pmd85_cass.zip/pmd85_cass/";;
*"/lviv/MAME/"*) core="mame_libretro lviv -gameflix_tape 'CLOAD\"\"\n|RUN\n|10||||usage' -cass"; src="https://archive.org/download/mame-sl/mame-sl/lviv.zip/lviv/";;
*"/mc1000/MAME/"*) core="mame_libretro mc1000 -gameflix_tape 'TLOAD\n|RUN\n|5||||usage' -cass"; src="https://archive.org/download/mame-sl/mame-sl/mc1000_cass.zip/mc1000_cass/";;
*"/pecom64/MAME/"*) core="mame_libretro pecom64 -gameflix_lua pecom64 -cass"; src="https://archive.org/download/mame-sl/mame-sl/pecom_cass.zip/pecom_cass/";;
*"/spc1500/MAME/"*) core="mame_libretro spc1500 -gameflix_lua spc1500 -cass"; src="https://archive.org/download/mame-sl/mame-sl/spc1500_cass.zip/spc1500_cass/";;
*"/orion128/MAME/"*) core="mame_libretro orion128 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/orion_flop.zip/orion_flop/";;
*"/orion128/Cass MAME/"*) core="mame_libretro orion128 -cart romdisk -gameflix_lua orion -cass"; src="https://archive.org/download/mame-sl/mame-sl/orion_cass.zip/orion_cass/";;
*"/orion128/Cart MAME/"*) core="mame_libretro orion128 -cart"; src="https://archive.org/download/mame-sl/mame-sl/orion_cart.zip/orion_cart/";;
*"/mbc55x/MAME/"*) core="mame_libretro mbc55x -autoboot_command '\n\nDIR\n' -autoboot_delay 20 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/mbc55x.zip/mbc55x/";;
*"/videobrain/MAME/"*) core="mame_libretro vidbrain -cart"; src="https://archive.org/download/mame-sl/mame-sl/vidbrain.zip/vidbrain/";;
*"/super80/Cass MAME/"*) core="mame_libretro super80m -gameflix_compat 'M=super80m,V=super80v,R=super80r,D=super80d,DEF=super80d,E=super80e' -gameflix_lua s80run -cass"; src="https://archive.org/download/mame-sl/mame-sl/super80_cass.zip/super80_cass/";;
*"/super80/Flop MAME/"*) core="mame_libretro super80r -flop1"; src="https://archive.org/download/mame-sl/mame-sl/super80_flop.zip/super80_flop/";;
*"/bbcmicro/TOSEC/"*) core="mame_libretro bbcb -gameflix_lua bbcboot -flop1"; src="https://archive.org/download/tosec-main/Acorn/BBC/Games/%5BADL%5D/Acorn%20BBC%20-%20Games%20-%20%5BADL%5D%20%28TOSEC-v2013-10-22%29.zip/";;
*"/bbcmicro/Demo [BIN]/"*) core="mame_libretro bbcb -flop1"; src="https://archive.org/download/tosec-main/Acorn/BBC/Demos/%5BBIN%5D/Acorn%20BBC%20-%20Demos%20-%20%5BBIN%5D%20%28TOSEC-v2013-10-22%29.zip/";;
*"/bbcmicro/Demo [SSD]/"*) core="mame_libretro bbcb -gameflix_lua bbcboot -flop1"; src="https://archive.org/download/tosec-main/Acorn/BBC/Demos/%5BSSD%5D/Acorn%20BBC%20-%20Demos%20-%20%5BSSD%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/bbcmicro/Edu [ADL]/"*) core="mame_libretro bbcb -flop1"; src="https://archive.org/download/tosec-main/Acorn/BBC/Educational/%5BADL%5D/Acorn%20BBC%20-%20Educational%20-%20%5BADL%5D%20%28TOSEC-v2013-10-22%29.zip/";;
*"/bbcmicro/Edu [DSD]/"*) core="mame_libretro bbcb -gameflix_lua bbcboot -flop1"; src="https://archive.org/download/tosec-main/Acorn/BBC/Educational/%5BDSD%5D/Acorn%20BBC%20-%20Educational%20-%20%5BDSD%5D%20%28TOSEC-v2013-10-22%29.zip/";;
*"/bbcmicro/Edu [SSD]/"*) core="mame_libretro bbcb -gameflix_lua bbcboot -flop1"; src="https://archive.org/download/tosec-main/Acorn/BBC/Educational/%5BSSD%5D/Acorn%20BBC%20-%20Educational%20-%20%5BSSD%5D%20%28TOSEC-v2013-10-22%29.zip/";;
*"/bbcmicro/Edu [UEF]/"*) core="mame_libretro bbcb -gameflix_tape '*TAPE\nPAGE=&E00\nCHAIN\"\"\n||4' -cass"; src="https://archive.org/download/tosec-main/Acorn/BBC/Educational/%5BUEF%5D/Acorn%20BBC%20-%20Educational%20-%20%5BUEF%5D%20%28TOSEC-v2013-10-22%29.zip/";;
*"/bbcmicro/Flop MAME/"*) core="mame_libretro bbcb -gameflix_lua bbcboot -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbcb_flop.zip/bbcb_flop/";;
*"/bbcmicro/Orig MAME/"*) core="mame_libretro bbcb -gameflix_lua bbcboot -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbcb_flop_orig.zip/bbcb_flop_orig/";;
*"/bbcmicro/Micro Cass MAME/"*) core="mame_libretro bbcb -gameflix_tape '*TAPE\nPAGE=&E00\nCHAIN\"\"\n||4' -cass"; src="https://archive.org/download/mame-sl/mame-sl/bbc_cass.zip/bbc_cass/";;
*"/bbcmicro/Micro ROM MAME/"*) core="mame_libretro bbcb -rom1"; src="https://archive.org/download/mame-sl/mame-sl/bbc_rom.zip/bbc_rom/";;
*"/bbcmicro/Master Cart MAME/"*) core="mame_libretro bbcm -cart1"; src="https://archive.org/download/mame-sl/mame-sl/bbcm_cart.zip/bbcm_cart/";;
*"/bbcmicro/Master Flop MAME/"*) core="mame_libretro bbcm -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbcm_flop.zip/bbcm_flop/";;
*"/bbcmicro/Master Compact Flop MAME/"*) core="mame_libretro bbcmc -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbcmc_flop.zip/bbcmc_flop/";;
*"/bbcmicro/US Flop MAME/"*) core="mame_libretro bbcb -gameflix_lua bbcboot -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbcb_flop_us.zip/bbcb_flop_us/";;
*"/bbcmicro/ARM Flop MAME/"*) core="mame_libretro bbcb -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbc_flop_arm.zip/bbc_flop_arm/";;
*"/bbcmicro/Hybrid Flop MAME/"*) core="mame_libretro bbcb -gameflix_lua bbcboot -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbc_flop_hybrid.zip/bbc_flop_hybrid/";;
*"/bbcmicro/Torch Flop MAME/"*) core="mame_libretro bbcb -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbc_flop_torch.zip/bbc_flop_torch/";;
*"/bbcmicro/Z80 Flop MAME/"*) core="mame_libretro bbcb -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbc_flop_z80.zip/bbc_flop_z80/";;
*"/bbcmicro/32016 Flop MAME/"*) core="mame_libretro bbcb -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbc_flop_32016.zip/bbc_flop_32016/";;
*"/bbcmicro/6502 Flop MAME/"*) core="mame_libretro bbcb -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbc_flop_6502.zip/bbc_flop_6502/";;
*"/bbcmicro/68000 Flop MAME/"*) core="mame_libretro bbcb -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbc_flop_68000.zip/bbc_flop_68000/";;
*"/bbcmicro/80186 Flop MAME/"*) core="mame_libretro bbcb -flop1"; src="https://archive.org/download/mame-sl/mame-sl/bbc_flop_80186.zip/bbc_flop_80186/";;
*"/ti99/MAME/"*) core="mame_libretro ti99_4a"; src="https://archive.org/download/mame-sl/mame-sl/ti99_cart.zip/ti99_cart/";;
*"/mbee/Cart MAME/"*) core="mame_libretro mbee -rom2"; src="https://archive.org/download/mame-sl/mame-sl/mbee_cart.zip/mbee_cart/";;
*"/mbee/Quik MAME/"*) core="mame_libretro mbee -quik"; src="https://archive.org/download/mame-sl/mame-sl/mbee_quik.zip/mbee_quik/";;
*"/mbee/Flop MAME/"*) core="mame_libretro mbeepp -flop1"; src="https://archive.org/download/mame-sl/mame-sl/mbee_flop.zip/mbee_flop/";;
*"/aquarius/Cart MAME/"*) core="mame_libretro aquarius -cart1"; src="https://archive.org/download/mame-sl/mame-sl/aquarius_cart.zip/aquarius_cart/";;
*"/aquarius/Cass MAME/"*) core="mame_libretro aquarius -autoboot_command 'CLOAD\nRUN\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/aquarius_cass.zip/aquarius_cass/";;
*"/adam/TOSEC/"*) core="mame_libretro adam -cass1"; src="https://archive.org/download/tosec-main/Coleco/ColecoVision%20ADAM/Compilations/Games/%5BDDP%5D/Coleco%20ColecoVision%20ADAM%20-%20Compilations%20-%20Games%20-%20%5BDDP%5D%20%28TOSEC-v2023-08-29%29.zip/";;
*"/adam/App/"*) core="mame_libretro adam -flop1"; src="https://archive.org/download/tosec-main/Coleco/ColecoVision%20ADAM/Applications/%5BBAS%5D/Coleco%20ColecoVision%20ADAM%20-%20Applications%20-%20%5BBAS%5D%20%28TOSEC-v2011-08-31%29.zip/";;
*"/adam/Edu [DDP]/"*) core="mame_libretro adam -cass1"; src="https://archive.org/download/tosec-main/Coleco/ColecoVision%20ADAM/Educational/%5BDDP%5D/Coleco%20ColecoVision%20ADAM%20-%20Educational%20-%20%5BDDP%5D%20%28TOSEC-v2023-08-29%29.zip/";;
*"/adam/MAME/"*) core="mame_libretro adam -gameflix_lua adamrun -flop1"; src="https://archive.org/download/mame-sl/mame-sl/adam_flop.zip/adam_flop/";;
*"/adam/Cass MAME/"*) core="mame_libretro adam -cass1"; src="https://archive.org/download/mame-sl/mame-sl/adam_cass.zip/adam_cass/";;
*"/adam/Cart MAME/"*) core="mame_libretro adam -cart1"; src="https://archive.org/download/mame-sl/mame-sl/adam_cart.zip/adam_cart/";;
*"/spectravideo/Games/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/Spectravideo/SVI-318%20%26%20SVI-328/Games/%5BBIN%5D/Spectravideo%20SVI-318%20%26%20SVI-328%20-%20Games%20-%20%5BBIN%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/spectravideo/Various/"*) core="bluemsx_libretro"; src="https://archive.org/download/tosec-main/Spectravideo/SVI-318%20%26%20SVI-328/Various/%5BBIN%5D/Spectravideo%20SVI-318%20%26%20SVI-328%20-%20Various%20-%20%5BBIN%5D%20%28TOSEC-v2014-05-29%29.zip/";;
*"/spectravideo/MAME/"*) core="mame_libretro svi318 -autoboot_command 'CLOAD\nRUN\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/svi318_cass.zip/svi318_cass/";;
*"/spectravideo/Cart MAME/"*) core="mame_libretro svi318 -cart"; src="https://archive.org/download/mame-sl/mame-sl/svi318_cart.zip/svi318_cart/";;
*"/mtx/Cart MAME/"*) core="mame_libretro mtx512 -cart1"; src="https://archive.org/download/mame-sl/mame-sl/mtx_cart.zip/mtx_cart/";;
*"/mtx/Cass MAME/"*) core="mame_libretro mtx512 -gameflix_tape 'LOAD \"\"\n||5||||usage' -cass"; src="https://archive.org/download/mame-sl/mame-sl/mtx_cass.zip/mtx_cass/";;
*"/mtx/Flop MAME/"*) core="mame_libretro mtx512 -exp_ext sdxbas -flop1"; src="https://archive.org/download/mame-sl/mame-sl/mtx_flop.zip/mtx_flop/";;
*"/mtx/ROM MAME/"*) core="mame_libretro mtx512 -rom"; src="https://archive.org/download/mame-sl/mame-sl/mtx_rom.zip/mtx_rom/";;
*"/pencil2/MAME/"*) core="mame_libretro pencil2 -cart"; src="https://archive.org/download/mame-sl/mame-sl/pencil2.zip/pencil2/";;
*"/electron/TOSEC/"*) core="mame_libretro electron64 -gameflix_tape '*TAPE\nPAGE=&E00\nCHAIN\"\"\n||4' -cass"; src="https://archive.org/download/tosec-main/Acorn/Electron/Games/%5BBIN%5D/Acorn%20Electron%20-%20Games%20-%20%5BBIN%5D%20%28TOSEC-v2018-07-01%29.zip/";;
*"/electron/App/"*) core="mame_libretro electron64 -gameflix_tape '*TAPE\nPAGE=&E00\nCHAIN\"\"\n||4' -cass"; src="https://archive.org/download/tosec-main/Acorn/Electron/Applications/%5BBIN%5D/Acorn%20Electron%20-%20Applications%20-%20%5BBIN%5D%20%28TOSEC-v2013-10-22%29.zip/";;
*"/electron/Edu/"*) core="mame_libretro electron64 -gameflix_tape '*TAPE\nPAGE=&E00\nCHAIN\"\"\n||4' -cass"; src="https://archive.org/download/tosec-main/Acorn/Electron/Educational/%5BBIN%5D/Acorn%20Electron%20-%20Educational%20-%20%5BBIN%5D%20%28TOSEC-v2018-07-01%29.zip/";;
*"/electron/Demo [UEF]/"*) core="mame_libretro electron64 -gameflix_tape '*TAPE\nPAGE=&E00\nCHAIN\"\"\n||4' -cass"; src="https://archive.org/download/tosec-main/Acorn/Electron/Demos/%5BUEF%5D/Acorn%20Electron%20-%20Demos%20-%20%5BUEF%5D%20%28TOSEC-v2018-07-01%29.zip/";;
*"/electron/Edu [UEF]/"*) core="mame_libretro electron64 -gameflix_tape '*TAPE\nPAGE=&E00\nCHAIN\"\"\n||4' -cass"; src="https://archive.org/download/tosec-main/Acorn/Electron/Educational/%5BUEF%5D/Acorn%20Electron%20-%20Educational%20-%20%5BUEF%5D%20%28TOSEC-v2018-07-01%29.zip/";;
*"/electron/MAME/"*) core="mame_libretro electron64 -gameflix_tape '*TAPE\nPAGE=&E00\nCHAIN\"\"\n||4' -cass"; src="https://archive.org/download/mame-sl/mame-sl/electron_cass.zip/electron_cass/";;
*"/electron/Flop MAME/"*) core="mame_libretro electron -exp plus3 -gameflix_lua bbcboot -flop1"; src="https://archive.org/download/mame-sl/mame-sl/electron_flop.zip/electron_flop/";;
*"/electron/Cart MAME/"*) core="mame_libretro electron64 -exp plus1 -cart1"; src="https://archive.org/download/mame-sl/mame-sl/electron_cart.zip/electron_cart/";;
*"/electron/ROM MAME/"*) core="mame_libretro electron64 -exp rombox -rom1"; src="https://archive.org/download/mame-sl/mame-sl/electron_rom.zip/electron_rom/";;
*"/exl100/MAME/"*) core="mame_libretro exl100 -cart"; src="https://archive.org/download/mame-sl/mame-sl/exl100.zip/exl100/";;
*"/compclr2/MAME/"*) core="mame_libretro compclr2 -gameflix_lua cc2auto -flop1"; src="https://archive.org/download/mame-sl/mame-sl/compclr2_flop.zip/compclr2_flop/";;
*"/einstein/MAME/"*) core="mame_libretro einstein -flop1"; src="https://archive.org/download/mame-sl/mame-sl/einstein.zip/einstein/";;
*"/einstein/ROM MAME/"*) core="mame_libretro einstein -rom"; src="https://archive.org/download/mame-sl/mame-sl/einstein_rom.zip/einstein_rom/";;
*"/kc85/Cass MAME/"*) core="mame_libretro kc85_4 -gameflix_tape 'BASIC\n\n\n\n\n\n\nCLOAD\"\"\n|RUN\n|8||0.5' -cass"; src="https://archive.org/download/mame-sl/mame-sl/kc_cass.zip/kc_cass/";;
*"/kc85/Cart MAME/"*) core="mame_libretro kc85_4 -cart"; src="https://archive.org/download/mame-sl/mame-sl/kc_cart.zip/kc_cart/";;
*"/kc85/Flop MAME/"*) core="mame_libretro kc85_4 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/kc_flop.zip/kc_flop/";;
*"/tvc/TC Computer CAS/"*) core="ep128emu_core_libretro"; src="https://archive.org/download/tosec-main/Videoton/TV-Computer/Games/%5BCAS%5D/Videoton%20TV-Computer%20-%20Games%20-%20%5BCAS%5D%20%28TOSEC-v2021-07-25%29.zip/";;
*"/tvc/TC Computer Flop MAME/"*) core="mame_libretro tvc64 -exp1 hbf -gameflix_tape '\rload\"*\"\r|run\r|8|25' -flop1"; src="https://archive.org/download/mame-sl/mame-sl/tvc_flop.zip/tvc_flop/";;
*"/tvc/TVC Cass MAME/"*) core="mame_libretro tvc64 -gameflix_tape '\rload\r|run\r|8' -cass"; src="https://archive.org/download/mame-sl/mame-sl/tvc_cass.zip/tvc_cass/";;
*"/tvc/TVC Cart MAME/"*) core="mame_libretro tvc64p -cart"; src="https://archive.org/download/mame-sl/mame-sl/tvc_cart.zip/tvc_cart/";;
*"/dai/MAME/"*) core="mame_libretro dai -gameflix_tape '\nLOAD\n|RUN\n|4' -cass"; src="https://archive.org/download/mame-sl/mame-sl/dai_cass.zip/dai_cass/";;
*"/t1000/MAME/"*) core="mame_libretro t1000 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/t1000.zip/t1000/";;
*"/coco/TOSEC/"*) core="mame_libretro coco3 -cart"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Color%20Computer/Games/%5BBIN%5D/Tandy%20Radio%20Shack%20TRS-80%20Color%20Computer%20-%20Games%20-%20%5BBIN%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/coco/App/"*) core="mame_libretro coco3 -cart"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Color%20Computer/Applications/%5BBIN%5D/Tandy%20Radio%20Shack%20TRS-80%20Color%20Computer%20-%20Applications%20-%20%5BBIN%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/coco/Demo [BIN]/"*) core="mame_libretro coco3 -cart"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Color%20Computer/Demos/%5BBIN%5D/Tandy%20Radio%20Shack%20TRS-80%20Color%20Computer%20-%20Demos%20-%20%5BBIN%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/coco/Edu [DSK]/"*) core="mame_libretro coco3 -flop1"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Color%20Computer/Educational/%5BDSK%5D/Tandy%20Radio%20Shack%20TRS-80%20Color%20Computer%20-%20Educational%20-%20%5BDSK%5D%20%28TOSEC-v2011-01-01%29.zip/";;
*"/coco/Edu [ROM]/"*) core="mame_libretro coco3 -cart"; src="https://archive.org/download/tosec-main/Tandy%20Radio%20Shack/TRS-80%20Color%20Computer/Educational/%5BROM%5D/Tandy%20Radio%20Shack%20TRS-80%20Color%20Computer%20-%20Educational%20-%20%5BROM%5D%20%28TOSEC-v2011-01-01%29.zip/";;
*"/coco/MAME/"*) core="mame_libretro coco3 -cart"; src="https://archive.org/download/mame-sl/mame-sl/coco_cart.zip/coco_cart/";;
*"/coco/Flop MAME/"*) core="mame_libretro coco3 -gameflix_tape 'DOS\n||4||||usage+coco' -flop1"; src="https://archive.org/download/mame-sl/mame-sl/coco_flop.zip/coco_flop/";;
*"/samcoupe/DSK/"*) core="mame_libretro samcoupe -gameflix_lua samboot -flop1"; src="https://archive.org/download/tosec-main/MGT/Sam%20Coupe/Compilations/Games/MGT%20Sam%20Coupe%20-%20Compilations%20-%20Games%20%28TOSEC-v2023-08-29%29.zip/";;
*"/samcoupe/Demo [DSK]/"*) core="mame_libretro samcoupe -gameflix_lua samboot -flop1"; src="https://archive.org/download/tosec-main/MGT/Sam%20Coupe/Demos/%5BDSK%5D/MGT%20Sam%20Coupe%20-%20Demos%20-%20%5BDSK%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/samcoupe/Demo [MGT]/"*) core="mame_libretro samcoupe -gameflix_lua samboot -flop1"; src="https://archive.org/download/tosec-main/MGT/Sam%20Coupe/Demos/%5BMGT%5D/MGT%20Sam%20Coupe%20-%20Demos%20-%20%5BMGT%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/samcoupe/Demo [SAD]/"*) core="mame_libretro samcoupe -gameflix_lua samboot -flop1"; src="https://archive.org/download/tosec-main/MGT/Sam%20Coupe/Demos/%5BSAD%5D/MGT%20Sam%20Coupe%20-%20Demos%20-%20%5BSAD%5D%20%28TOSEC-v2014-04-11%29.zip/";;
*"/samcoupe/Demo [TD0]/"*) core="mame_libretro samcoupe -gameflix_lua samboot -flop1"; src="https://archive.org/download/tosec-main/MGT/Sam%20Coupe/Demos/%5BTD0%5D/MGT%20Sam%20Coupe%20-%20Demos%20-%20%5BTD0%5D%20%28TOSEC-v2014-04-11%29.zip/";;
*"/samcoupe/MAME/"*) core="mame_libretro samcoupe -gameflix_lua samboot -flop1"; src="https://archive.org/download/mame-sl/mame-sl/samcoupe_flop.zip/samcoupe_flop/";;
*"/samcoupe/Cass MAME/"*) core="mame_libretro samcoupe -autoboot_command 'LOAD \"\"\n' -autoboot_delay 5 -cass"; src="https://archive.org/download/mame-sl/mame-sl/samcoupe_cass.zip/samcoupe_cass/";;
*"/enterprise/Games/"*) core="ep128emu_core_libretro"; src="https://archive.org/download/tosec-main/Enterprise/64%20%26%20128/Games/%5BAPP%5D/Enterprise%2064%20%26%20128%20-%20Games%20-%20%5BAPP%5D%20%28TOSEC-v2021-07-25%29.zip/";;
*"/enterprise/Demo Various/"*) core="ep128emu_core_libretro"; src="https://archive.org/download/tosec-main/Enterprise/64%20%26%20128/Demos/Various/Enterprise%2064%20%26%20128%20-%20Demos%20-%20Various%20%28TOSEC-v2025-02-24%29.zip/";;
*"/enterprise/Demo [COM-PRG]/"*) core="ep128emu_core_libretro"; src="https://archive.org/download/tosec-main/Enterprise/64%20%26%20128/Demos/%5BCOM-PRG%5D/Enterprise%2064%20%26%20128%20-%20Demos%20-%20%5BCOM-PRG%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/enterprise/Demo [COM]/"*) core="ep128emu_core_libretro"; src="https://archive.org/download/tosec-main/Enterprise/64%20%26%20128/Demos/%5BCOM%5D/Enterprise%2064%20%26%20128%20-%20Demos%20-%20%5BCOM%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/enterprise/64 & 128 Flop MAME/"*) core="mame_libretro ep64 -exp exdos -gameflix_tape ' ||3' -flop1"; src="https://archive.org/download/mame-sl/mame-sl/ep64_flop.zip/ep64_flop/";;
*"/enterprise/Cart MAME/"*) core="mame_libretro ep128 -cart"; src="https://archive.org/download/mame-sl/mame-sl/ep64_cart.zip/ep64_cart/";;
*"/enterprise/Cass MAME/"*) core="mame_libretro ep128 -autoboot_command 'LOAD\n' -autoboot_delay 3 -cass1"; src="https://archive.org/download/mame-sl/mame-sl/ep64_cass.zip/ep64_cass/";;
*"/vector06/MAME/"*) core="mame_libretro vector06 -gameflix_lua vec06t -flop1"; src="https://archive.org/download/mame-sl/mame-sl/vector06_flop.zip/vector06_flop/";;
*"/vector06/Cart MAME/"*) core="mame_libretro vector06 -cart"; src="https://archive.org/download/mame-sl/mame-sl/vector06_cart.zip/vector06_cart/";;
*"/socrates/VTech Socrates/"*) core="mame_libretro socrates -cart"; src="https://archive.org/download/mame-sl/mame-sl/socrates.zip/socrates/";;
*"/thomson/MO5 K7/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/MO5/Compilations/Games/Thomson%20MO5%20-%20Compilations%20-%20Games%20%28TOSEC-v2012-08-27%29.zip/";;
*"/thomson/MO6 K7/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/MO6/Games/Thomson%20MO6%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/thomson/TO7 K7/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/TO7/Games/%5BK7%5D/Thomson%20TO7%20-%20Games%20-%20%5BK7%5D%20%28TOSEC-v2012-08-27%29.zip/";;
*"/thomson/TO7 SAP/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/TO7/Games/%5BSAP%5D/Thomson%20TO7%20-%20Games%20-%20%5BSAP%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/thomson/Demo Educational/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/MO5/Compilations/Educational/Thomson%20MO5%20-%20Compilations%20-%20Educational%20%28TOSEC-v2021-02-12%29.zip/";;
*"/thomson/Edu [FD]/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/MO5/Educational/%5BFD%5D/Thomson%20MO5%20-%20Educational%20-%20%5BFD%5D%20%28TOSEC-v2012-08-27%29.zip/";;
*"/thomson/Edu [K7] MO5/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/MO5/Educational/%5BK7%5D/Thomson%20MO5%20-%20Educational%20-%20%5BK7%5D%20%28TOSEC-v2012-08-27%29.zip/";;
*"/thomson/Edu [M5]/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/MO5/Educational/%5BM5%5D/Thomson%20MO5%20-%20Educational%20-%20%5BM5%5D%20%28TOSEC-v2011-08-23%29.zip/";;
*"/thomson/Edu [WAV]/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/MO5/Educational/%5BWAV%5D/Thomson%20MO5%20-%20Educational%20-%20%5BWAV%5D%20%28TOSEC-v2012-08-27%29.zip/";;
*"/thomson/Demo/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/TO7/Demos/Thomson%20TO7%20-%20Demos%20%28TOSEC-v2012-08-27%29.zip/";;
*"/thomson/Edu [K7] TO7/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/TO7/Educational/%5BK7%5D/Thomson%20TO7%20-%20Educational%20-%20%5BK7%5D%20%28TOSEC-v2012-08-27%29.zip/";;
*"/thomson/TO8 FD/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/TO8%2C%20TO8D%2C%20TO9%2C%20TO9%2B/Games/%5BFD%5D/Thomson%20TO8%2C%20TO8D%2C%20TO9%2C%20TO9%2B%20-%20Games%20-%20%5BFD%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/thomson/TO8 K7/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/TO8%2C%20TO8D%2C%20TO9%2C%20TO9%2B/Games/%5BK7%5D/Thomson%20TO8%2C%20TO8D%2C%20TO9%2C%20TO9%2B%20-%20Games%20-%20%5BK7%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/thomson/TO8 SAP/"*) core="theodore_libretro"; src="https://archive.org/download/tosec-main/Thomson/TO8%2C%20TO8D%2C%20TO9%2C%20TO9%2B/Games/%5BSAP%5D/Thomson%20TO8%2C%20TO8D%2C%20TO9%2C%20TO9%2B%20-%20Games%20-%20%5BSAP%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/thomson/MO5 Cart MAME/"*) core="mame_libretro mo5 -cart"; src="https://archive.org/download/mame-sl/mame-sl/mo5_cart.zip/mo5_cart/";;
*"/thomson/MO5 Cass MAME/"*) core="mame_libretro mo5 -gameflix_tape 'RUN\"\"\n||5||||usage+mo5' -cass"; src="https://archive.org/download/mame-sl/mame-sl/mo5_cass.zip/mo5_cass/";;
*"/thomson/MO5 Flop MAME/"*) core="mame_libretro mo5 -extension cd90_640 -flop"; src="https://archive.org/download/mame-sl/mame-sl/mo5_flop.zip/mo5_flop/";;
*"/thomson/MO6 Cass MAME/"*) core="mame_libretro mo6 -autoboot_command '2\nRUN\"\"\n' -autoboot_delay 5 -cass"; src="https://archive.org/download/mame-sl/mame-sl/mo6_cass.zip/mo6_cass/";;
*"/thomson/MO6 Flop MAME/"*) core="mame_libretro mo6 -extension cd90_640 -flop"; src="https://archive.org/download/mame-sl/mame-sl/mo6_flop.zip/mo6_flop/";;
*"/thomson/TO Flop MAME/"*) core="mame_libretro to8 -gameflix_tape 'B||3' -flop"; src="https://archive.org/download/mame-sl/mame-sl/to_flop.zip/to_flop/";;
*"/thomson/TO7 Cart MAME/"*) core="mame_libretro to7 -cart"; src="https://archive.org/download/mame-sl/mame-sl/to7_cart.zip/to7_cart/";;
*"/thomson/TO7 Cass MAME/"*) core="mame_libretro to7 -cart basic -gameflix_tape '2||5' -cass"; src="https://archive.org/download/mame-sl/mame-sl/to7_cass.zip/to7_cass/";;
*"/thomson/TO8 Cass MAME/"*) core="mame_libretro to8 -autoboot_command '2\nRUN\"\"\n' -autoboot_delay 5 -cass"; src="https://archive.org/download/mame-sl/mame-sl/to8_cass.zip/to8_cass/";;
*"/thomson/MO5 QD MAME/"*) core="mame_libretro mo5 -flop"; src="https://archive.org/download/mame-sl/mame-sl/mo5_qd.zip/mo5_qd/";;
*"/thomson/TO7 QD MAME/"*) core="mame_libretro to7 -flop"; src="https://archive.org/download/mame-sl/mame-sl/to7_qd.zip/to7_qd/";;
*"/thomson/TO8 QD MAME/"*) core="mame_libretro to8 -flop"; src="https://archive.org/download/mame-sl/mame-sl/to8_qd.zip/to8_qd/";;
*"/rainbow/Games/"*) core="mame_libretro rainbow -gameflix_pad 409600 -gameflix_lua rainbow -flop1 cpm8021 -flop2"; src="https://archive.org/download/tosec-main/DEC/Rainbow%20100/Games/DEC%20Rainbow%20100%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/rainbow/Applications/"*) core="mame_libretro rainbow -ramsize 512K -gameflix_lua rainbowboot -flop3 cpm8021 -flop4 msdos211 -flop1"; src="https://archive.org/download/tosec-main/DEC/Rainbow%20100/Applications/DEC%20Rainbow%20100%20-%20Applications%20%28TOSEC-v2018-07-01%29.zip/";;
*"/rainbow/OS/"*) core="mame_libretro rainbow -ramsize 512K -gameflix_lua rainbowboot -flop3 cpm8021 -flop4 msdos211 -flop1"; src="https://archive.org/download/tosec-main/DEC/Rainbow%20100/Operating%20Systems/DEC%20Rainbow%20100%20-%20Operating%20Systems%20%28TOSEC-v2018-07-01%29.zip/";;
*"/rainbow/MAME/"*) core="mame_libretro rainbow -ramsize 512K -gameflix_lua rainbowboot -flop3 cpm8021 -flop4 msdos211 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/rainbow.zip/rainbow/";;
*"/tiki100/MAME/"*) core="mame_libretro tiki100 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/tiki100.zip/tiki100/";;
*"/pro128/Cass MAME/"*) core="mame_libretro pro128 -gameflix_tape 'RUN\"\"\n||10|||1|usage' -cass"; src="https://archive.org/download/mame-sl/mame-sl/pro128_cass.zip/pro128_cass/";;
*"/pro128/Cart MAME/"*) core="mame_libretro pro128 -cart"; src="https://archive.org/download/mame-sl/mame-sl/pro128_cart.zip/pro128_cart/";;
*"/pro128/Flop MAME/"*) core="mame_libretro pro128 -extension cd90_640 -flop"; src="https://archive.org/download/mame-sl/mame-sl/pro128_flop.zip/pro128_flop/";;
*"/pro128s/MAME/"*) core="mame_libretro pro128s -flop1"; src="https://archive.org/download/mame-sl/mame-sl/pro128s_flop.zip/pro128s_flop/";;
*"/archimedes/TOSEC/"*) core="mame_libretro aa4401 -flop"; src="https://archive.org/download/tosec-main/Acorn/Archimedes/Compilations/Games/%5BADF%5D/Acorn%20Archimedes%20-%20Compilations%20-%20Games%20-%20%5BADF%5D%20%28TOSEC-v2021-12-11%29.zip/";;
*"/archimedes/App/"*) core="mame_libretro aa4401 -flop"; src="https://archive.org/download/tosec-main/Acorn/Archimedes/Applications/%5BADF%5D/Acorn%20Archimedes%20-%20Applications%20-%20%5BADF%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/archimedes/Demo [ADF]/"*) core="mame_libretro aa4401 -flop"; src="https://archive.org/download/tosec-main/Acorn/Archimedes/Demos/%5BADF%5D/Acorn%20Archimedes%20-%20Demos%20-%20%5BADF%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/archimedes/Edu/"*) core="mame_libretro aa4401 -flop"; src="https://archive.org/download/tosec-main/Acorn/Archimedes/Educational/Acorn%20Archimedes%20-%20Educational%20%28TOSEC-v2021-12-11%29.zip/";;
*"/archimedes/MAME/"*) core="mame_libretro aa4401 -gameflix_lua arcrun -flop"; src="https://archive.org/download/mame-sl/mame-sl/archimedes.zip/archimedes/";;
*"/pc60/MAME/"*) core="mame_libretro pc6001 -cart1"; src="https://archive.org/download/mame-sl/mame-sl/pc6001_cart.zip/pc6001_cart/";;
*"/pc80/PC-8001 N-BASIC Flop MAME/"*) core="mame_libretro pc8001mk2sr -gameflix_lua pc80run -flop1"; src="https://archive.org/download/mame-sl/mame-sl/pc8001_flop.zip/pc8001_flop/";;
*"/pc80/PC-8001mkII N80 Flop MAME/"*) core="mame_libretro pc8001mk2sr -gameflix_lua pc80run -flop1"; src="https://archive.org/download/mame-sl/mame-sl/pc8001mk2_flop.zip/pc8001mk2_flop/";;
*"/pc80/PC-8001mkIISR N80SR Flop MAME/"*) core="mame_libretro pc8001mk2sr -gameflix_lua pc80run -flop1"; src="https://archive.org/download/mame-sl/mame-sl/pc8001mk2sr_flop.zip/pc8001mk2sr_flop/";;
*"/pc8201/Games/"*) core="csp_libretro pc8201"; src="https://archive.org/download/tosec-main/NEC/PC-8201/Games/NEC%20PC-8201%20-%20Games%20%28TOSEC-v2024-07-03%29.zip/";;
*"/pc88/TOSEC/"*) core="quasi88_libretro"; src="https://archive.org/download/tosec-main/NEC/PC-8801/Games/%5BCAS%5D/NEC%20PC-8801%20-%20Games%20-%20%5BCAS%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/pc88/Demo/"*) core="quasi88_libretro"; src="https://archive.org/download/tosec-main/NEC/PC-8801/Demos/NEC%20PC-8801%20-%20Demos%20%28TOSEC-v2014-04-23%29.zip/";;
*"/pc88/Flop MAME/"*) core="mame_libretro pc8801 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/pc8801_flop.zip/pc8801_flop/";;
*"/pc88/Cass MAME/"*) core="mame_libretro pc8801 -cass"; src="https://archive.org/download/mame-sl/mame-sl/pc8801_cass.zip/pc8801_cass/";;
*"/pc98/TOSEC/"*) core="np2kai_libretro"; src="https://archive.org/download/tosec-main/NEC/PC-9801/Games/%5BD88%5D/NEC%20PC-9801%20-%20Games%20-%20%5BD88%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/pc98/MAME/"*) core="mame_libretro pc9801 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/pc98.zip/pc98/";;
*"/pc98/CHD/"*) core="mame_libretro pc9821 -cdrm"; src="https://archive.org/download/mame-software-list-chds-2/pc98_cd/";;
*"/pc98/CD MAME/"*) core="mame_libretro pc9821 -cdrm"; src="https://archive.org/download/mame-sl/mame-sl/pc98_cd.zip/pc98_cd/";;
*"/pc98/PC-9821 TOSEC/"*) core="np2kai_libretro"; src="https://archive.org/download/tosec-main/NEC/PC-9821/Games/%5BFDD%5D/NEC%20PC-9821%20-%20Games%20-%20%5BFDD%5D%20%28TOSEC-v2023-06-14%29.zip/";;
*"/fm7/NoIntro/"*) core="mame_libretro fm7 -flop1"; src="https://archive.org/download/ni-roms/roms/Fujitsu%20-%20FM-7%20%28Sector%29.zip/";;
*"/fm7/Games T77/"*) core="mame_libretro fm7 -gameflix_tape '\n\n\nRUN\"\"\n||6||0.3' -cass"; src="https://archive.org/download/tosec-main/Fujitsu/FM-7/Games/%5BT77%5D/Fujitsu%20FM-7%20-%20Games%20-%20%5BT77%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/fm7/Games D77/"*) core="mame_libretro fm7 -flop1"; src="https://archive.org/download/tosec-main/Fujitsu/FM-7/Games/%5BD77%5D/Fujitsu%20FM-7%20-%20Games%20-%20%5BD77%5D%20%28TOSEC-v2011-02-07%29.zip/";;
*"/fm7/MAME/"*) core="mame_libretro fm7 -gameflix_tape '\n\n\n||4|1|0.5' -flop1"; src="https://archive.org/download/mame-sl/mame-sl/fm7_disk.zip/fm7_disk/";;
*"/fm7/FM-7 Cass MAME/"*) core="mame_libretro fm7 -gameflix_tape 'RUN\"\"\n||6||0.3||usage|\n\n\n' -cass"; src="https://archive.org/download/mame-sl/mame-sl/fm7_cass.zip/fm7_cass/";;
*"/fm7/FM-8 Cass MAME/"*) core="mame_libretro fm8 -autoboot_command 'RUN\"\"\n' -autoboot_delay 5 -cass"; src="https://archive.org/download/mame-sl/mame-sl/fm8_cass.zip/fm8_cass/";;
*"/fm7/FM-77AV Flop MAME/"*) core="mame_libretro fm77av -flop1"; src="https://archive.org/download/mame-sl/mame-sl/fm77av.zip/fm77av/";;
*"/fm7/FM-77AV TOSEC/"*) core="mame_libretro fm77av -flop1"; src="https://archive.org/download/tosec-main/Fujitsu/FM77-AV/Games/%5BD77%5D/Fujitsu%20FM77-AV%20-%20Games%20-%20%5BD77%5D%20%28TOSEC-v2018-07-01%29.zip/";;
*"/fm7/Demo [D77]/"*) core="mame_libretro fm7 -flop1"; src="https://archive.org/download/tosec-main/Fujitsu/FM-7/Demos/%5BD77%5D/Fujitsu%20FM-7%20-%20Demos%20-%20%5BD77%5D%20%28TOSEC-v2011-02-07%29.zip/";;
*"/fm7/Demo [T77]/"*) core="mame_libretro fm7 -gameflix_tape '\n\n\nRUN\"\"\n||6||0.3' -cass"; src="https://archive.org/download/tosec-main/Fujitsu/FM-7/Demos/%5BT77%5D/Fujitsu%20FM-7%20-%20Demos%20-%20%5BT77%5D%20%28TOSEC-v2011-02-07%29.zip/";;
*"/fm7/Demo/"*) core="mame_libretro fm7 -flop1"; src="https://archive.org/download/tosec-main/Fujitsu/FM77-AV/Demos/Fujitsu%20FM77-AV%20-%20Demos%20%28TOSEC-v2018-07-01%29.zip/";;
*"/fmtowns/Redump/"*) core="mame_libretro fmtmarty -cdrm"; src="https://archive.org/download/noaen-redump-fujitsu-fm-towns/";;
*"/fmtowns/MAME/"*) core="mame_libretro fmtmarty -cdrm"; src="https://archive.org/download/mame-sl/mame-sl/fmtowns_cd.zip/fmtowns_cd/";;
*"/fmtowns/CHD/"*) core="mame_libretro fmtmarty -cdrm"; src="https://archive.org/download/mame-software-list-chds-2/fmtowns_cd/";;
*"/fmtowns/Flop Orig MAME/"*) core="mame_libretro fmtowns -flop1"; src="https://archive.org/download/mame-sl/mame-sl/fmtowns_flop_orig.zip/fmtowns_flop_orig/";;
*"/fmtowns/Flop Misc MAME/"*) core="mame_libretro fmtowns -flop1"; src="https://archive.org/download/mame-sl/mame-sl/fmtowns_flop_misc.zip/fmtowns_flop_misc/";;
*"/fmtowns/Games/"*) core="mame_libretro fmtmarty -cdrm"; src="https://archive.org/download/tosec-main/Fujitsu/FM%20Towns/Games/%5BBIN%5D/Fujitsu%20FM%20Towns%20-%20Games%20-%20%5BBIN%5D%20%28TOSEC-v2020-07-12%29.zip/";;
*"/fmtowns/Cracked MAME/"*) core="mame_libretro fmtowns -flop1"; src="https://archive.org/download/mame-sl/mame-sl/fmtowns_flop_cracked.zip/fmtowns_flop_cracked/";;
*"/x1/Games/"*) core="x1_libretro"; src="https://archive.org/download/tosec-main/Sharp/X1/Games/%5B2D%5D/Sharp%20X1%20-%20Games%20-%20%5B2D%5D%20%28TOSEC-v2021-07-25%29.zip/";;
*"/x1/Cass MAME/"*) core="mame_libretro x1 -autoboot_command 'LOAD\n' -autoboot_delay 3 -cass"; src="https://archive.org/download/mame-sl/mame-sl/x1_cass.zip/x1_cass/";;
*"/x1/Flop MAME/"*) core="mame_libretro x1 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/x1_flop.zip/x1_flop/";;
*"/x68000/DIM/"*) core="px68k_libretro"; src="https://archive.org/download/tosec-main/Sharp/X68000/Games/%5BDIM%5D/Sharp%20X68000%20-%20Games%20-%20%5BDIM%5D%20%28TOSEC-v2014-05-13%29.zip/";;
*"/x68000/App/"*) core="px68k_libretro"; src="https://archive.org/download/tosec-main/Sharp/X68000/Applications/Sharp%20X68000%20-%20Applications%20%28TOSEC-v2014-05-13%29.zip/";;
*"/x68000/Demo/"*) core="px68k_libretro"; src="https://archive.org/download/tosec-main/Sharp/X68000/Demos/Sharp%20X68000%20-%20Demos%20%28TOSEC-v2024-01-15%29.zip/";;
*"/x68000/MAME/"*) core="mame_libretro x68000 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/x68k_flop.zip/x68k_flop/";;
*"/mz80b/Games MZT/"*) core="csp_libretro mz80b"; src="https://archive.org/download/tosec-main/Sharp/MZ-80B/Games/%5BMZT%5D/Sharp%20MZ-80B%20-%20Games%20-%20%5BMZT%5D%20%28TOSEC-v2022-06-08%29.zip/";;
*"/mz700/Games/"*) core="mame_libretro mz700 -gameflix_lua mzrun -cass"; src="https://archive.org/download/tosec-main/Sharp/MZ-700/Games/%5BMZF%5D/Sharp%20MZ-700%20-%20Games%20-%20%5BMZF%5D%20%28TOSEC-v2025-01-15%29.zip/";;
*"/mz700/MAME/"*) core="mame_libretro mz700 -gameflix_lua mzrun -cass"; src="https://archive.org/download/mame-sl/mame-sl/mz700_cass.zip/mz700_cass/";;
*"/mz800/Games/"*) core="mame_libretro mz800 -gameflix_lua mz800 -cass"; src="https://archive.org/download/tosec-main/Sharp/MZ-800%20%26%20MZ-1500/Games/%5BMZF%5D/Sharp%20MZ-800%20%26%20MZ-1500%20-%20Games%20-%20%5BMZF%5D%20%28TOSEC-v2022-06-08%29.zip/";;
*"/mz800/MAME/"*) core="mame_libretro mz800 -gameflix_lua mz800 -cass"; src="https://archive.org/download/mame-sl/mame-sl/mz800_cass.zip/mz800_cass/";;
*"/mz2000/MZT/"*) core="mame_libretro mz2000 -autoboot_command 'C' -autoboot_delay 5 -cass"; src="https://archive.org/download/tosec-main/Sharp/MZ-2000%20%26%20MZ-2200/Games/%5BMTW%5D/Sharp%20MZ-2000%20%26%20MZ-2200%20-%20Games%20-%20%5BMTW%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/mz2000/MAME/"*) core="mame_libretro mz2000 -autoboot_command 'C' -autoboot_delay 5 -cass"; src="https://archive.org/download/mame-sl/mame-sl/mz2000_cass.zip/mz2000_cass/";;
*"/mz2000/Flop MAME/"*) core="mame_libretro mz2000 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/mz2000_flop.zip/mz2000_flop/";;
*"/mz2500/MAME/"*) core="mame_libretro mz2500 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/mz2500.zip/mz2500/";;
*"/fp1100/Games D88/"*) core="csp_libretro fp1100"; src="https://archive.org/download/tosec-main/Casio/FP-1000%20%26%20FP-1100/Games/%5BD88%5D/Casio%20FP-1000%20%26%20FP-1100%20-%20Games%20-%20%5BD88%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/fp1100/Games WAV/"*) core="csp_libretro fp1100"; src="https://archive.org/download/tosec-main/Casio/FP-1000%20%26%20FP-1100/Games/%5BWAV%5D/Casio%20FP-1000%20%26%20FP-1100%20-%20Games%20-%20%5BWAV%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/pasopia/Games WAV/"*) core="csp_libretro pasopia"; src="https://archive.org/download/tosec-main/Toshiba/Pasopia/Games/%5BWAV%5D/Toshiba%20Pasopia%20-%20Games%20-%20%5BWAV%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/pasopia/Comp WAV/"*) core="csp_libretro pasopia"; src="https://archive.org/download/tosec-main/Toshiba/Pasopia/Compilations/Games/%5BWAV%5D/Toshiba%20Pasopia%20-%20Compilations%20-%20Games%20-%20%5BWAV%5D%20%28TOSEC-v2019-12-18%29.zip/";;
*"/pasopia7/Games DSK/"*) core="csp_libretro pasopia7"; src="https://archive.org/download/tosec-main/Toshiba/Pasopia%207/Games/%5BDSK%5D/Toshiba%20Pasopia%207%20-%20Games%20-%20%5BDSK%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/pasopia7/Games WAV/"*) core="csp_libretro pasopia7"; src="https://archive.org/download/tosec-main/Toshiba/Pasopia%207/Games/%5BWAV%5D/Toshiba%20Pasopia%207%20-%20Games%20-%20%5BWAV%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/multi8/Games CAS/"*) core="csp_libretro multi8"; src="https://archive.org/download/tosec-main/Mitsubishi/Multi%208/Games/%5BCAS%5D/Mitsubishi%20Multi%208%20-%20Games%20-%20%5BCAS%5D%20%28TOSEC-v2024-07-03%29.zip/";;
*"/phc25/MAME/"*) core="mame_libretro phc25 -gameflix_tape 'CLOAD\n|RUN\n|5||||usage|1\n' -cass"; src="https://archive.org/download/mame-sl/mame-sl/phc25_cass.zip/phc25_cass/";;
*"/x07/MAME/"*) core="mame_libretro x07 -gameflix_tape 'CLOAD\n|RUN\n|5|90' -cass"; src="https://archive.org/download/mame-sl/mame-sl/x07_cass.zip/x07_cass/";;
*"/x07/Card MAME/"*) core="mame_libretro x07 -cart"; src="https://archive.org/download/mame-sl/mame-sl/x07_card.zip/x07_card/";;
*"/m5/Cart MAME/"*) core="mame_libretro m5 -cart1"; src="https://archive.org/download/mame-sl/mame-sl/m5_cart.zip/m5_cart/";;
*"/m5/Cass MAME/"*) core="mame_libretro m5 -cart1 m5_cart:basici -autoboot_command 'CHAIN\n' -autoboot_delay 5 -cass"; src="https://archive.org/download/mame-sl/mame-sl/m5_cass.zip/m5_cass/";;
*"/tutor/TOSEC/"*) core="mame_libretro tutor -cart"; src="https://archive.org/download/tosec-main/Tomy/Tutor%20%26%20Pyuuta/Games/Tomy%20Tutor%20%26%20Pyuuta%20-%20Games%20%28TOSEC-v2022-06-08%29.zip/";;
*"/tutor/MAME/"*) core="mame_libretro tutor -cart"; src="https://archive.org/download/mame-sl/mame-sl/tutor.zip/tutor/";;
*"/smc777/MAME/"*) core="mame_libretro smc777 -flop1"; src="https://archive.org/download/mame-sl/mame-sl/smc777.zip/smc777/";;
*"/rx78/NoIntro/"*) core="mame_libretro rx78 -cart"; src="https://archive.org/download/ni-roms/roms/Bandai%20-%20Gundam%20RX-78.zip/";;
*"/rx78/TOSEC/"*) core="mame_libretro rx78 -cart"; src="https://archive.org/download/tosec-main/Bandai/Gundam%20RX-78/Games/%5BBIN%5D/Bandai%20Gundam%20RX-78%20-%20Games%20-%20%5BBIN%5D%20%28TOSEC-v2024-01-15%29.zip/";;
*"/rx78/Cart MAME/"*) core="mame_libretro rx78 -cart"; src="https://archive.org/download/mame-sl/mame-sl/rx78_cart.zip/rx78_cart/";;
*"/rx78/Cass MAME/"*) core="mame_libretro rx78 basic -cass"; src="https://archive.org/download/mame-sl/mame-sl/rx78_cass.zip/rx78_cass/";;
*"/pcengine/NoIntro/"*) core="mednafen_pce_fast_libretro"; src="https://archive.org/download/ni-roms/roms/NEC%20-%20PC%20Engine%20-%20TurboGrafx-16.zip/";;
*"/pcengine/TOSEC/"*) core="mednafen_pce_fast_libretro"; src="https://archive.org/download/tosec-main/NEC/PC-Engine%20%26%20TurboGrafx-16/Games/NEC%20PC-Engine%20%26%20TurboGrafx-16%20-%20Games%20%28TOSEC-v2024-07-03%29.zip/";;
*"/pcengine/Demo/"*) core="mednafen_pce_fast_libretro"; src="https://archive.org/download/tosec-main/NEC/PC-Engine%20%26%20TurboGrafx-16/Demos/NEC%20PC-Engine%20%26%20TurboGrafx-16%20-%20Demos%20%28TOSEC-v2022-06-08%29.zip/";;
*"/pcengine/MAME/"*) core="mame_libretro pce -cart"; src="https://archive.org/download/mame-sl/mame-sl/pce.zip/pce/";;
*"/pcengine/TurboGrafx MAME/"*) core="mame_libretro tg16 -cart"; src="https://archive.org/download/mame-sl/mame-sl/tg16.zip/tg16/";;
*"/pcengine/PCE TourVision MAME/"*) core="mame_libretro tourvis -cart"; src="https://archive.org/download/mame-sl/mame-sl/pce_tourvision.zip/pce_tourvision/";;
*"/supergrafx/NoIntro/"*) core="mednafen_supergrafx_libretro"; src="https://archive.org/download/ni-roms/roms/NEC%20-%20PC%20Engine%20SuperGrafx.zip/";;
*"/supergrafx/TOSEC/"*) core="mednafen_supergrafx_libretro"; src="https://archive.org/download/tosec-main/NEC/SuperGrafx/Games/NEC%20SuperGrafx%20-%20Games%20%28TOSEC-v2021-12-11%29.zip/";;
*"/supergrafx/MAME/"*) core="mame_libretro sgx -cart"; src="https://archive.org/download/mame-sl/mame-sl/sgx.zip/sgx/";;
*"/pcenginecd/Redump/"*) core="mednafen_pce_fast_libretro"; ext="cue"; src="https://archive.org/download/nec-pc-engine-cd-turbografx-cd-redump/";;
*"/pcenginecd/ISO/"*) core="mednafen_pce_fast_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-nec/PC-Engine%20CD%20%26%20TurboGrafx-16%20CD/Games/%5BIMG%5D/";;
*"/pcenginecd/NonRedump/"*) core="mednafen_pce_fast_libretro"; ext="cue"; src="https://archive.org/download/non-redump_nec-pc-engine-cd-turbografx-cd/";;
*"/pcenginecd/CHD/"*) core="mame_libretro pce -cart scdsys -cdrm"; src="https://archive.org/download/mame-software-list-chds-2/pcecd/";;
*"/pcfx/Redump/"*) core="mednafen_pcfx_libretro"; ext="cue"; src="https://archive.org/download/nec-pc-fx-pc-fxga-redump/";;
*"/pcfx/ISO/"*) core="mednafen_pcfx_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-nec/PC-FX/Games/";;
*"/pv1000/NoIntro/"*) core="mame_libretro pv1000 -cart"; src="https://archive.org/download/ni-roms/roms/Casio%20-%20PV-1000.zip/";;
*"/pv1000/TOSEC/"*) core="mame_libretro pv1000 -cart"; src="https://archive.org/download/tosec-main/Casio/PV-1000/Games/Casio%20PV-1000%20-%20Games%20%28TOSEC-v2023-10-03%29.zip/";;
*"/pv1000/MAME/"*) core="mame_libretro pv1000 -cart"; src="https://archive.org/download/mame-sl/mame-sl/pv1000.zip/pv1000/";;
*"/pv2000/TOSEC/"*) core="mame_libretro pv2000 -cart"; src="https://archive.org/download/tosec-main/Casio/PV-2000/Games/Casio%20PV-2000%20-%20Games%20%28TOSEC-v2022-06-08%29.zip/";;
*"/pv2000/MAME/"*) core="mame_libretro pv2000 -cart"; src="https://archive.org/download/mame-sl/mame-sl/pv2000.zip/pv2000/";;
*"/loopy/NoIntro/"*) core="mame_libretro casloopy -cart"; src="https://archive.org/download/ni-roms/roms/Casio%20-%20Loopy%20%28LittleEndian%29.zip/";;
*"/loopy/TOSEC/"*) core="mame_libretro casloopy -cart"; src="https://archive.org/download/tosec-main/Casio/Loopy/Games/Multipart/Casio%20Loopy%20-%20Games%20-%20Multipart%20%28TOSEC-v2018-03-08%29.zip/";;
*"/loopy/MAME/"*) core="mame_libretro casloopy -cart"; src="https://archive.org/download/mame-sl/mame-sl/casloopy.zip/casloopy/";;
*"/cassettevision/PD777/"*) core="pd777_libretro"; src="https://archive.org/download/epoch-cassette-vision-pd777/";;
*"/scv/NoIntro/"*) core="emuscv_libretro"; src="https://archive.org/download/ni-roms/roms/Epoch%20-%20Super%20Cassette%20Vision.zip/";;
*"/scv/TOSEC/"*) core="emuscv_libretro"; src="https://archive.org/download/tosec-main/Epoch/Super%20Cassette%20Vision/Games/Epoch%20Super%20Cassette%20Vision%20-%20Games%20%28TOSEC-v2022-06-08%29.zip/";;
*"/scv/MAME/"*) core="mame_libretro scv -cart"; src="https://archive.org/download/mame-sl/mame-sl/scv.zip/scv/";;
*"/sv8000/MAME/"*) core="mame_libretro sv8000 -cart"; src="https://archive.org/download/mame-sl/mame-sl/sv8000.zip/sv8000/";;
*"/playdia/Redump/"*) core="playdiaemu_libretro"; src="https://archive.org/download/bandai_playdia_quick_interactive_system/";;
*"/pippin/CHD/"*) core="livadix_libretro"; src="https://archive.org/download/mame-software-list-chds-2/pippin/";;
*"/pippin/Redump/"*) core="livadix_libretro"; ext="cue"; src="https://archive.org/download/REDUMP_Apple_-_Pippin/";;
*"/pippin/NonRedump/"*) core="livadix_libretro"; ext="cue"; src="https://archive.org/download/non-redump_apple-bandai_pippin/";;
*"/myvision/MAME/"*) core="mame_libretro myvision -cart"; src="https://archive.org/download/mame-sl/mame-sl/myvision.zip/myvision/";;
*"/amigacdtv/Redump/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/commodore-amiga-cdtv-redump/";;
*"/amigacdtv/ISO/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-commodore/Amiga%20CDTV/Games/%5BISO%5D/";;
*"/amigacdtv/App/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-commodore/Amiga%20CDTV/Applications/%5BISO%5D/";;
*"/amigacdtv/Edu/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-commodore/Amiga%20CDTV/Educational/%5BISO%5D/";;
*"/amigacdtv/Multimedia/"*) core="puae_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-commodore/Amiga%20CDTV/Multimedia/%5BISO%5D/";;
*"/amigacdtv/CHD/"*) core="mame_libretro cdtv -cdrm"; src="https://archive.org/download/mame-software-list-chds-2/cdtv/";;
*"/cdi/Redump/"*) core="same_cdi_libretro"; ext="cue"; src="https://archive.org/download/ef_Philips_cd-i_redump_2300/";;
*"/cdi/NonRedump/"*) core="same_cdi_libretro"; ext="cue"; src="https://archive.org/download/non-redump_philips-cdi/";;
*"/cdi/TOSEC/"*) core="same_cdi_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-philips/CD-i/Games/";;
*"/cdi/App/"*) core="same_cdi_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-philips/CD-i/Applications/";;
*"/cdi/Edu/"*) core="same_cdi_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-philips/CD-i/Educational/";;
*"/cdi/Multimedia/"*) core="same_cdi_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-philips/CD-i/Multimedia/";;
*"/cdi/CHD/"*) core="mame_libretro cdimono1 -cdrm"; src="https://archive.org/download/mame-software-list-chds-2/cdi/";;
*"/3do/Redump/"*) core="opera_libretro"; ext="cue"; src="https://archive.org/download/ef_panasonic_3do_redump_set_661/";;
*"/3do/NonRedump/"*) core="opera_libretro"; ext="cue"; src="https://archive.org/download/non-redump_panasonic_3do/";;
*"/3do/TOSEC/"*) core="opera_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-3do/3DO%20Interactive%20Multiplayer/Games/";;
*"/3do/App/"*) core="opera_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-3do/3DO%20Interactive%20Multiplayer/Applications/%5BISO%5D/";;
*"/3do/Edu/"*) core="opera_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-3do/3DO%20Interactive%20Multiplayer/Educational/%5BISO%5D/";;
*"/3do/Multimedia/"*) core="opera_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-3do/3DO%20Interactive%20Multiplayer/Multimedia/";;
*"/nuon/Redump/"*) core="nuance_libretro"; ext="iso"; src="https://archive.org/download/vm_labs_nuon/";;
*"/vis/Edu/"*) core="mame_libretro vis -cdrm"; ext="cue"; src="https://archive.org/download/tosec-iso-memorex/Video%20Information%20System/Educational/";;
*"/vis/Games/"*) core="mame_libretro vis -cdrm"; ext="cue"; src="https://archive.org/download/tosec-iso-memorex/Video%20Information%20System/Games/";;
*"/vis/Multimedia/"*) core="mame_libretro vis -cdrm"; ext="cue"; src="https://archive.org/download/tosec-iso-memorex/Video%20Information%20System/Multimedia/";;
*"/vsmile/NoIntro/"*) core="mame_libretro vsmile -cart"; src="https://archive.org/download/ni-roms/roms/VTech%20-%20V.Smile.zip/";;
*"/vsmile/TOSEC/"*) core="mame_libretro vsmile -cart"; src="https://archive.org/download/tosec-main/VTech/V.Smile%20Motion/Games/%5BBIN%5D/VTech%20V.Smile%20Motion%20-%20Games%20-%20%5BBIN%5D%20%28TOSEC-v2023-05-16%29.zip/";;
*"/vsmile/MAME/"*) core="mame_libretro vsmile -cart"; src="https://archive.org/download/mame-sl/mame-sl/vsmile_cart.zip/vsmile_cart/";;
*"/vsmile/Cart MAME/"*) core="mame_libretro vsmilem -cart"; src="https://archive.org/download/mame-sl/mame-sl/vsmilem_cart.zip/vsmilem_cart/";;
*"/vsmileb/MAME/"*) core="mame_libretro vsmileb -cart"; src="https://archive.org/download/mame-sl/mame-sl/vsmileb_cart.zip/vsmileb_cart/";;
*"/vflash/Redump/"*) core="flashem_libretro"; ext="cue"; src="https://archive.org/download/v-flash-v-smile-pro-redump/";;
*"/hyperscan/MAME/"*) core="mame_libretro hyprscan -cdrom"; src="https://archive.org/download/mame-software-list-chds-2/hyperscan/";;
*"/supracan/NoIntro/"*) core="mame_libretro supracan -cart"; src="https://archive.org/download/ni-roms/roms/Funtech%20-%20Super%20Acan.zip/";;
*"/supracan/TOSEC/"*) core="mame_libretro supracan -cart"; src="https://archive.org/download/tosec-main/Funtech/Super%20A%27can/Games/Funtech%20Super%20A%27can%20-%20Games%20%28TOSEC-v2021-07-25%29.zip/";;
*"/supracan/MAME/"*) core="mame_libretro supracan -cart"; src="https://archive.org/download/mame-sl/mame-sl/supracan.zip/supracan/";;
*"/vii/MAME/"*) core="mame_libretro vii -cart"; src="https://archive.org/download/mame-sl/mame-sl/vii.zip/vii/";;
*"/ekara/MAME/"*) core="mame_libretro ekara -cart"; src="https://archive.org/download/mame-sl/mame-sl/ekara_cart.zip/ekara_cart/";;
*"/hikara/MAME/"*) core="mame_libretro hikara -cart"; src="https://archive.org/download/mame-sl/mame-sl/hikara.zip/hikara/";;
*"/videoart/MAME/"*) core="mame_libretro videoart -cart"; src="https://archive.org/download/mame-sl/mame-sl/videoart.zip/videoart/";;
*"/snspell/MAME/"*) core="mame_libretro snspell -cart"; src="https://archive.org/download/mame-sl/mame-sl/snspell.zip/snspell/";;
*"/snread/MAME/"*) core="mame_libretro snread -cart"; src="https://archive.org/download/mame-sl/mame-sl/snread.zip/snread/";;
*"/lantrans/MAME/"*) core="mame_libretro lantrans -cart"; src="https://archive.org/download/mame-sl/mame-sl/lantrans.zip/lantrans/";;
*"/icanpian/MAME/"*) core="mame_libretro icanpian -cart"; src="https://archive.org/download/mame-sl/mame-sl/icanpian.zip/icanpian/";;
*"/copera/NoIntro/"*) core="picodrive_libretro"; src="https://archive.org/download/ni-roms/roms/Yamaha%20-%20Copera.zip/";;
*"/mame/Merged/"*) core="mame_libretro"; src="https://archive.org/download/mame-roms-merged_/MAME%20ROMs%20%28merged%29/";;
*"/mame/Non-Merged/"*) core="mame_libretro"; src="https://archive.org/download/mame-0.264-roms-non-merged/MAME%200.264%20ROMs%20%28non-merged%29/";;
*"/mame/Split/"*) core="mame_libretro"; src="https://archive.org/download/mame-0.260-roms-split_202310/MAME%200.260%20ROMs%20%28split%29/MAME%200.260%20ROMs%20%28split%29/";;
*"/mame/2000/"*) core="mame2000_libretro"; src="https://archive.org/download/MAME0.37b5_MAME2000_Reference_Set_Update_2_ROMs_Samples/roms/";;
*"/mame/2003/"*) core="mame2003_libretro"; src="https://archive.org/download/MAME2003_Reference_Set_MAME0.78_ROMs_CHDs_Samples/roms/";;
*"/mame/2006/"*) core="mame_libretro"; src="https://archive.org/download/MAME0.106-Reference-Set-ROMs-CHDs-Samples/MAME0.106Non-Merged.zip/";;
*"/mame/2010/"*) core="mame2010_libretro"; src="https://archive.org/download/MAME_2010_full_nonmerged_romsets/roms.zip/roms/";;
*"/mame/2015/"*) core="mame2015_libretro"; src="https://archive.org/download/MAME_2015_arcade_romsets/roms.zip/roms/";;
*"/mame/2016/"*) core="mame2016_libretro"; src="https://archive.org/download/MAME_2016_Arcade_Romsets/roms.zip/roms/";;
*"/vgmplay/MAME/"*) core="mame_libretro vgmplay -quik"; src="https://archive.org/download/mame-sl/mame-sl/vgmplay.zip/vgmplay/";;
*"/fbneo/FinalBurn Neo/"*) core="fbneo_libretro"; src="https://archive.org/download/FBNEOPACK/";;
*"/namco2x6/System 246-256/"*) core="pcee2_libretro"; src="https://archive.org/download/pcsx2x6-collection/PCSX2x6%20Arcade%20Collection/roms/";;
*"/atomiswave/Atomiswave/"*) core="flycast_libretro"; src="https://archive.org/download/atomiswave_202607/";;
*"/gaelco/MAME 0.264/"*) core="odin_libretro"; src="https://archive.org/download/mame-0.264-roms-non-merged/MAME%200.264%20ROMs%20%28non-merged%29/";;
*"/triforce/Triforce/"*) core="dolphin_libretro"; src="https://archive.org/download/triforce_namco-sega-nintendo/";;
*"/neogeo/MAME/"*) core="mame_libretro aes -cart"; src="https://archive.org/download/mame-sl/mame-sl/neogeo.zip/neogeo/";;
*"/neogeocd/Redump/"*) core="neocd_libretro"; ext="cue"; src="https://archive.org/download/snk-neo-geo-cd-redump/";;
*"/neogeocd/ISO/"*) core="neocd_libretro"; ext="cue"; src="https://archive.org/download/tosec-iso-snk/Neo-Geo%20CD/Games/%5BISO%5D/";;
*"/ngp/NoIntro/"*) core="mednafen_ngp_libretro"; src="https://archive.org/download/ni-roms/roms/SNK%20-%20NeoGeo%20Pocket.zip/";;
*"/ngp/TOSEC/"*) core="mednafen_ngp_libretro"; src="https://archive.org/download/tosec-main/SNK/Neo-Geo%20Pocket/Games/SNK%20Neo-Geo%20Pocket%20-%20Games%20%28TOSEC-v2022-06-08%29.zip/";;
*"/ngp/MAME/"*) core="mame_libretro ngp -cart"; src="https://archive.org/download/mame-sl/mame-sl/ngp.zip/ngp/";;
*"/ngpc/NoIntro/"*) core="mednafen_ngp_libretro"; src="https://archive.org/download/ni-roms/roms/SNK%20-%20NeoGeo%20Pocket%20Color.zip/";;
*"/ngpc/TOSEC/"*) core="mednafen_ngp_libretro"; src="https://archive.org/download/tosec-main/SNK/Neo-Geo%20Pocket%20Color/Games/SNK%20Neo-Geo%20Pocket%20Color%20-%20Games%20%28TOSEC-v2023-11-07%29.zip/";;
*"/ngpc/Demo/"*) core="mednafen_ngp_libretro"; src="https://archive.org/download/tosec-main/SNK/Neo-Geo%20Pocket%20Color/Demos/SNK%20Neo-Geo%20Pocket%20Color%20-%20Demos%20%28TOSEC-v2014-07-01%29.zip/";;
*"/ngpc/MAME/"*) core="mame_libretro ngpc -cart"; src="https://archive.org/download/mame-sl/mame-sl/ngpc.zip/ngpc/";;
*"/stv/MAME/"*) core="mame_libretro stvbios"; src="https://archive.org/download/mame-sl/mame-sl/stv.zip/stv/";;
*"/model1/Sega Model 1/"*) core="mame_libretro"; src="https://archive.org/download/Ages_Sega_Model_1/Model1/";;
*"/model2/Sega Model 2/"*) core="mame_libretro"; src="https://archive.org/download/m2emu1.1a/Sega%20Model%202%20Emu%201.1a%20and%20Full%20Romset/Model%202%20Romset%20%28Merged%29/";;
*"/model3/Sega Model 3/"*) core="mame_libretro"; src="https://archive.org/download/segamodel3/ROMs/";;
*"/naomi/MAME 0.255/"*) core="flycast_libretro"; src="https://archive.org/download/sega-naomi-naomi2/Sega%20Naomi/";;
*"/naomi2/Naomi 2/"*) core="flycast_libretro"; src="https://archive.org/download/naomi-2/";;
*"/hikaru/Hikaru/"*) core="odin_libretro"; src="https://archive.org/download/hikaru_202607/";;
*"/chihiro/Netboot/"*) core="xemu_libretro"; src="https://archive.org/download/ChihiroNetboot/";;
*"/lindbergh/Clean Data/"*) core="linuxloader_libretro"; src="https://archive.org/download/SegaLindbergh/";;
*"/gamepock/NoIntro/"*) core="mame_libretro gamepock -cart"; src="https://archive.org/download/ni-roms/roms/Epoch%20-%20Game%20Pocket%20Computer.zip/";;
*"/gamepock/MAME/"*) core="mame_libretro gamepock -cart"; src="https://archive.org/download/mame-sl/mame-sl/gamepock.zip/gamepock/";;
*"/supervision/NoIntro/"*) core="potator_libretro"; src="https://archive.org/download/ni-roms/roms/Watara%20-%20Supervision.zip/";;
*"/supervision/TOSEC/"*) core="potator_libretro"; src="https://archive.org/download/tosec-main/Watara/Supervision/Games/Watara%20Supervision%20-%20Games%20%28TOSEC-v2024-01-15%29.zip/";;
*"/supervision/MAME/"*) core="mame_libretro svision -cart"; src="https://archive.org/download/mame-sl/mame-sl/svision.zip/svision/";;
*"/wswan/NoIntro/"*) core="mednafen_wswan_libretro"; src="https://archive.org/download/ni-roms/roms/Bandai%20-%20WonderSwan.zip/";;
*"/wswan/TOSEC/"*) core="mednafen_wswan_libretro"; src="https://archive.org/download/tosec-main/Bandai/WonderSwan/Games/Bandai%20WonderSwan%20-%20Games%20%28TOSEC-v2023-11-07%29.zip/";;
*"/wswan/Demo/"*) core="mednafen_wswan_libretro"; src="https://archive.org/download/tosec-main/Bandai/WonderSwan/Demos/Bandai%20WonderSwan%20-%20Demos%20%28TOSEC-v2023-10-03%29.zip/";;
*"/wswan/MAME/"*) core="mame_libretro wswan -cart"; src="https://archive.org/download/mame-sl/mame-sl/wswan.zip/wswan/";;
*"/wswanc/NoIntro/"*) core="mednafen_wswan_libretro"; src="https://archive.org/download/ni-roms/roms/Bandai%20-%20WonderSwan%20Color.zip/";;
*"/wswanc/TOSEC/"*) core="mednafen_wswan_libretro"; src="https://archive.org/download/tosec-main/Bandai/WonderSwan%20Color/Games/Bandai%20WonderSwan%20Color%20-%20Games%20%28TOSEC-v2024-07-03%29.zip/";;
*"/wswanc/Demo/"*) core="mednafen_wswan_libretro"; src="https://archive.org/download/tosec-main/Bandai/WonderSwan%20Color/Demos/Bandai%20WonderSwan%20Color%20-%20Demos%20%28TOSEC-v2024-07-03%29.zip/";;
*"/wswanc/MAME/"*) core="mame_libretro wscolor -cart"; src="https://archive.org/download/mame-sl/mame-sl/wscolor.zip/wscolor/";;
*"/pcv2/NoIntro/"*) core="mednafen_wswan_libretro"; src="https://archive.org/download/ni-roms/roms/Benesse%20-%20Pocket%20Challenge%20V2.zip/";;
*"/megaduck/NoIntro/"*) core="mame_libretro megaduck -cart"; src="https://archive.org/download/ni-roms/roms/Welback%20-%20Mega%20Duck.zip/";;
*"/megaduck/MAME/"*) core="mame_libretro megaduck -cart"; src="https://archive.org/download/mame-sl/mame-sl/megaduck.zip/megaduck/";;
*"/microvision/MAME/"*) core="mame_libretro microvsn -cart"; src="https://archive.org/download/mame-sl/mame-sl/microvision.zip/microvision/";;
*"/gamate/NoIntro/"*) core="mame_libretro gamate -cart"; src="https://archive.org/download/ni-roms/roms/Bit%20Corporation%20-%20Gamate.zip/";;
*"/gamate/Games/"*) core="mame_libretro gamate -cart"; src="https://archive.org/download/tosec-main/Bit%20Corporation/Gamate/Games/Bit%20Corporation%20Gamate%20-%20Games%20%28TOSEC-v2025-01-15%29.zip/";;
*"/gamate/MAME/"*) core="mame_libretro gamate -cart"; src="https://archive.org/download/mame-sl/mame-sl/gamate.zip/gamate/";;
*"/juicebox/MAME/"*) core="mame_libretro juicebox"; src="https://archive.org/download/mame-sl/mame-sl/juicebox.zip/juicebox/";;
*"/gmaster/NoIntro/"*) core="mame_libretro gmaster -cart"; src="https://archive.org/download/ni-roms/roms/Hartung%20-%20Game%20Master.zip/";;
*"/gmaster/TOSEC/"*) core="mame_libretro gmaster -cart"; src="https://archive.org/download/tosec-main/Hartung/Game%20Master/Games/Hartung%20Game%20Master%20-%20Games%20%28TOSEC-v2021-07-25%29.zip/";;
*"/gmaster/MAME/"*) core="mame_libretro gmaster -cart"; src="https://archive.org/download/mame-sl/mame-sl/gmaster.zip/gmaster/";;
*"/gamecom/NoIntro/"*) core="mame_libretro gamecom -cart1"; src="https://archive.org/download/ni-roms/roms/Tiger%20-%20Game.com.zip/";;
*"/gamecom/TOSEC/"*) core="mame_libretro gamecom -cart1"; src="https://archive.org/download/tosec-main/Tiger%20Electronics/Game.com/Games/Tiger%20Electronics%20Game.com%20-%20Games%20%28TOSEC-v2014-06-06%29.zip/";;
*"/gamecom/MAME/"*) core="mame_libretro gamecom -cart1"; src="https://archive.org/download/mame-sl/mame-sl/gamecom.zip/gamecom/";;
*"/advision/NoIntro/"*) core="mame_libretro advision -cart"; src="https://archive.org/download/ni-roms/roms/Entex%20-%20Adventure%20Vision.zip/";;
*"/advision/TOSEC/"*) core="mame_libretro advision -cart"; src="https://archive.org/download/tosec-main/Entex/Adventure%20Vision/Games/Entex%20Adventure%20Vision%20-%20Games%20%28TOSEC-v2014-01-23%29.zip/";;
*"/advision/MAME/"*) core="mame_libretro advision -cart"; src="https://archive.org/download/mame-sl/mame-sl/advision.zip/advision/";;
*"/entexsag/MAME/"*) core="mame_libretro sag -cart"; src="https://archive.org/download/mame-sl/mame-sl/entex_sag.zip/entex_sag/";;
*"/mononcolor/MAME/"*) core="mame_libretro mononcol -cart"; src="https://archive.org/download/mame-sl/mame-sl/monon_color.zip/monon_color/";;
*"/gameking/MAME/"*) core="mame_libretro gameking -cart"; src="https://archive.org/download/mame-sl/mame-sl/gameking.zip/gameking/";;
*"/gameking3/MAME/"*) core="mame_libretro gamekin3 -cart"; src="https://archive.org/download/mame-sl/mame-sl/gameking3.zip/gameking3/";;
*"/svmu/TOSEC/"*) core="mame_libretro svmu -gameflix_lua svmu -quik"; src="https://archive.org/download/tosec-main/Sega/Visual%20Memory%20System/Games/Sega%20Visual%20Memory%20System%20-%20Games%20%28TOSEC-v2023-08-29%29.zip/";;
*"/svmu/Demo/"*) core="mame_libretro svmu -gameflix_lua svmu -quik"; src="https://archive.org/download/tosec-main/Sega/Visual%20Memory%20System/Demos/Sega%20Visual%20Memory%20System%20-%20Demos%20%28TOSEC-v2023-08-29%29.zip/";;
*"/svmu/MAME/"*) core="mame_libretro svmu -gameflix_lua svmu -quik"; src="https://archive.org/download/mame-sl/mame-sl/svmu.zip/svmu/";;
*"/pockstat/TOSEC/"*) core="mame_libretro pockstat -cart"; src="https://archive.org/download/tosec-main/Sony/PocketStation/Various/Sony%20PocketStation%20-%20Various%20%28TOSEC-v2014-05-29%29.zip/";;
*"/ngage/NoIntro/"*) core="eka2l1_libretro"; src="https://archive.org/download/NokiaN-Gage201808/ROMS.zip/";;
*"/symbian/Symbian^3/"*) core="eka2l1_libretro"; src="https://archive.org/download/symbian-games/";;
*"/j2me/NoIntro/"*) core="squirreljme_libretro"; ext="jar"; src="https://archive.org/download/ni-roms/roms/Mobile%20-%20J2ME.zip/";;
*"/palm/NoIntro/"*) core="mu_libretro"; ext="prc"; src="https://archive.org/download/ni-roms/roms/Mobile%20-%20Palm%20OS%20%28Digital%29.zip/";;
*"/webos/Catalog/"*) core="portux_libretro"; src="https://archive.org/download/webosappcatalog/";;
*"/maemo/Ovi Store/"*) core="portux_libretro"; src="https://archive.org/download/maemo-fremantle-ovi/maemo-fremantle-ovi.tar/maemo-fremantle-ovi/mirror/downloads.maemo.nokia.com/";;
*"/gp32/NoIntro/"*) core="mame_libretro gp32 -memc"; src="https://archive.org/download/ni-roms/roms/GamePark%20-%20GP32.zip/";;
*"/gp32/TOSEC/"*) core="mame_libretro gp32 -memc"; src="https://archive.org/download/tosec-main/Game%20Park/GP32/Games/%5BFPK%5D/Game%20Park%20GP32%20-%20Games%20-%20%5BFPK%5D%20%28TOSEC-v2012-08-27%29.zip/";;
*"/gp32/MAME/"*) core="mame_libretro gp32 -memc"; src="https://archive.org/download/mame-sl/mame-sl/gp32.zip/gp32/";;
*"/gp2x/Freeware/"*) core="portux_libretro"; src="https://archive.org/download/openhandhelds032019/openhandhelds.zip/openhandhelds/";;
*"/wiz/Freeware/"*) core="portux_libretro"; src="https://archive.org/download/openhandhelds032019/openhandhelds.zip/openhandhelds/";;
*"/caanoo/Freeware/"*) core="portux_libretro"; src="https://archive.org/download/openhandhelds032019/openhandhelds.zip/openhandhelds/";;
*"/dingoo/Freeware/"*) core="portux_libretro"; src="https://archive.org/download/openhandhelds032019/openhandhelds.zip/openhandhelds/";;
*"/gcw0/OPK/"*) core="portux_libretro"; src="https://archive.org/download/RG350/";;
*"/rs90/Homing Fever/"*) core="portux_libretro"; src="https://github.com/zear/HomingFever/releases/download/v0.1.1/";;
*"/rs90/Snek/"*) core="portux_libretro"; src="https://github.com/whatwareweb/rs90-snek/releases/download/v0.1/";;
*"/retrofw/Repack/"*) core="portux_libretro"; src="https://github.com/retrofw/retrofw.github.io/releases/download/repack/";;
*"/funkey/Wiki/"*) core="portux_libretro"; src="https://wiki.funkey-project.com/wiki/Special:Redirect/file/";;
*"/miyoo/Ports/"*) core="portux_libretro"; src="https://archive.org/download/miyoo-cfw-collection/Miyoo.CFW.Archive.Collection.zip/";;
*"/pandora/TOSEC/"*) core="portux_libretro"; src="https://archive.org/download/tosec-main/OpenPandora/Pandora/Games/OpenPandora%20Pandora%20-%20Games%20%28TOSEC-v2022-06-08%29.zip/";;
*"/pandora/openhandhelds/"*) core="portux_libretro"; src="https://archive.org/download/openhandhelds032019/openhandhelds.zip/openhandhelds/";;
*"/didj/Romset/"*) core="portux_libretro"; src="https://archive.org/download/leapfrog-didj-.lfp-worldwide-romset/Leapfrog%20Didj%20.lfp%20Worldwide%20Romset.zip/Leapfrog%20Didj%20.lfp%20Worldwide%20Romset/";;
*"/lexplorer/Games/"*) core="portux_libretro"; src="https://archive.org/download/leapster-explorer-roms/";;
*"/lexplorer/Cartridges/"*) core="portux_libretro"; src="https://archive.org/download/leapster-explorer-cartridges/";;
*"/lpad/Games/"*) core="portux_libretro"; src="https://archive.org/download/leapster-explorer-roms/";;
*"/lpad/Cartridges/"*) core="portux_libretro"; src="https://archive.org/download/leapster-explorer-cartridges/";;
*"/lpad2/Cartridges/"*) core="portux_libretro"; src="https://archive.org/download/leapster-explorer-cartridges/";;
esac

# RetroArch's system directory, where every core looks for its firmware.
radir="$HOME/.config/retroarch"
[[ -d "$HOME/.var/app/org.libretro.RetroArch/config/retroarch/system" ]] && radir="$HOME/.var/app/org.libretro.RetroArch/config/retroarch"
sysdir="$radir/system"
cfgsys=$(sed -n 's/^[[:space:]]*system_directory[[:space:]]*=[[:space:]]*"\{0,1\}\([^"]*\).*/\1/p' "$radir/retroarch.cfg" 2>/dev/null | head -n 1) || cfgsys=""
case "$cfgsys" in "~/"*) cfgsys="$HOME/${cfgsys#"~/"}" ;; esac
if [[ "$cfgsys" == /* && -d "$cfgsys" ]]; then sysdir="${cfgsys%/}"; fi

# A desktop notification while something downloads (the launcher runs without a terminal): notify-send, else kdialog
gameflix_note() {
  [[ -n "$DISPLAY$WAYLAND_DISPLAY" ]] || return 0
  if command -v notify-send >/dev/null 2>&1; then
    local id
    if id=$(notify-send -a gameflix -i applications-games -p ${note_id:+-r "$note_id"} -t "${2:-0}" gameflix "$1" 2>/dev/null) && [[ "$id" =~ ^[0-9]+$ ]]; then note_id=$id
    elif [[ -z "$note_id" ]]; then notify-send -a gameflix -t 8000 gameflix "$1" 2>/dev/null; note_id=x; fi
  elif command -v kdialog >/dev/null 2>&1 && [[ -z "$note_id" ]]; then
    kdialog --title gameflix --passivepopup "$1" 8 >/dev/null 2>&1 & note_id=x
  fi
}
gameflix_note_close() {
  [[ "$note_id" =~ ^[0-9]+$ ]] && { gdbus call --session --dest org.freedesktop.Notifications --object-path /org/freedesktop/Notifications --method org.freedesktop.Notifications.CloseNotification "$note_id" >/dev/null 2>&1 || notify-send -a gameflix -r "$note_id" -t 1500 gameflix "$1" 2>/dev/null; }
  note_id=""
}
gameflix_mb() { awk -v b="$1" 'BEGIN { printf (b < 10485760 ? "%.1f" : "%.0f"), b / 1048576 }'; }
# Every download to a file (curl -o) shows its name, size and percent once it has taken a second
curl() {
  local a prev="" out="" url="" hdr=() pid t=0 total="" hf name have line note_id=""
  for a in "$@"; do
    [[ "$prev" == -o ]] && out="$a"
    [[ "$prev" == -H ]] && hdr+=(-H "$a")
    [[ "$a" == http*://* ]] && url="$a"
    prev="$a"
  done
  [[ -n "$out" && "$out" != - && -n "$url" && -n "$DISPLAY$WAYLAND_DISPLAY" ]] || { command curl "$@"; return; }
  command curl "$@" & pid=$!
  name="${url%%\?*}"; name="${name##*/}"; name=$(printf '%b' "${name//%/\\x}")
  hf=$(mktemp 2>/dev/null) || hf=""
  while kill -0 "$pid" 2>/dev/null; do
    sleep 1; ((t++))
    (( t == 1 )) && [[ -n "$hf" ]] && { command curl -sIL --max-time 20 "${hdr[@]}" "$url" > "$hf" 2>/dev/null & }
    [[ -z "$total" && -s "$hf" ]] && total=$(tr -d '\r' < "$hf" | awk 'tolower($1)=="content-length:" { n = $2 } END { if (n > 0) print n }')
    have=$(stat -c %s "$out" 2>/dev/null || echo 0)
    if (( have == 0 )); then line="Connecting ..."
    elif [[ -n "$total" ]] && (( total > 0 )); then line="$(gameflix_mb "$have") of $(gameflix_mb "$total") MB ($(( have * 100 / total )) %)"
    else line="$(gameflix_mb "$have") MB"; fi
    kill -0 "$pid" 2>/dev/null && gameflix_note "Downloading $name"$'\n'"$line"
  done
  wait "$pid"; a=$?
  [[ -n "$hf" ]] && rm -f "$hf"
  gameflix_note_close "Downloaded $name"
  return $a
}

# Firmware. A core that needs a BIOS says which files in its .info, and a missing one is not an error message
#
# The list comes from the core's own .info (firmwareN_path, relative to the system directory)
bios_pack_url="https://archive.org/download/retroarch_bios_pack/extract_to_sytem_folder.zip"
mame_rom_url="https://archive.org/download/mame-merged/mame-merged"
# The merged set above is MAME 0.268; the core is newer
mame_sys_base="https://archive.org/download/mame-roms-non-merged/MAME%20ROMs%20%28non-merged%29"
gameflix_mame_sys_url() {
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix" t upd
  t="$cache/mame_latest.tsv"
  if [[ ! -s "$t" ]] || [[ -n "$(find "$t" -mtime +30 2>/dev/null)" ]]; then
    mkdir -p "$cache"
    curl -sfL --max-time 60 -o "$t.tmp" "https://wizzardsk.github.io/mame_latest.tsv" && mv "$t.tmp" "$t"
    rm -f "$t.tmp"
  fi
  upd=$(awk -F'\t' -v s="${1%.zip}" '$1 == s { print $2; exit }' "$t" 2>/dev/null)
  if [[ -n "$upd" ]]; then
    upd="${upd// /%20}"; upd="${upd//(/%28}"; upd="${upd//)/%29}"
    echo "$mame_sys_base%20$upd/${1%.zip}.zip"
  else
    echo "$mame_sys_base/${1%.zip}.zip"
  fi
}
system_zip_url="https://buildbot.libretro.com/assets/system"

# An Internet Archive S3 session, when rclone has one configured: restricted items - the merged MAME set among them - answer 401 without it.
gameflix_ia_auth() {
  ia_auth=""
  [[ -f ~/.config/rclone/rclone.conf ]] || return 0
  local k s2
  k=$(awk '/^\[archive\]/{f=1;next} /^\[/{f=0} f && /access_key_id/{print $3;exit}' ~/.config/rclone/rclone.conf)
  s2=$(awk '/^\[archive\]/{f=1;next} /^\[/{f=0} f && /secret_access_key/{print $3;exit}' ~/.config/rclone/rclone.conf)
  [[ -n "$k" && -n "$s2" ]] && ia_auth="LOW ${k}:${s2}"
  return 0
}

gameflix_bios_index() {
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix"
  bios_index="$cache/bios_pack.index"
  # A month is arbitrary but the pack does not change; this is only so a listing that was fetched half-written does not stay wrong forever.
  if [[ -s "$bios_index" ]] && [[ -z "$(find "$bios_index" -mtime +30 2>/dev/null)" ]]; then
    return 0
  fi
  mkdir -p "$cache"
  local html
  html=$(curl -sfL --max-time 60 "$bios_pack_url/") || return 1
  : > "$bios_index"
  # Each row links one file inside the zip; the href is already percent-encoded (directories as %2F)
  printf '%s' "$html" | grep -o 'extract_to_sytem_folder\.zip/[^"]*"' | sed 's|.*extract_to_sytem_folder\.zip/||; s|"$||' | while IFS= read -r href; do
    [[ -z "$href" ]] && continue
    local decoded
    decoded=$(printf '%b' "${href//%/\\x}")
    printf '%s\t%s\n' "${decoded,,}" "$href" >> "$bios_index"
  done
  [[ -s "$bios_index" ]]
}

gameflix_fetch_firmware() {
  local corebin="$1" infofile="" line path key href missing=0
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix"

  # The .info usually sits next to the core; RetroArch also keeps a copy in its info directory.
  for d in "${coredirs[@]}" "$HOME/.config/retroarch/info" "$HOME/.var/app/org.libretro.RetroArch/config/retroarch/info" "$cache/info"; do
    [[ -f "$d/$corebin.info" ]] && { infofile="$d/$corebin.info"; break; }
  done
  if [[ -z "$infofile" ]]; then
    local tmpz="$cache/info.zip"
    mkdir -p "$cache/info"
    if curl -sfL --max-time 120 -o "$tmpz" "https://buildbot.libretro.com/assets/frontend/info.zip" &&
       unzip -oq "$tmpz" "$corebin.info" -d "$cache/info" 2>/dev/null; then
      infofile="$cache/info/$corebin.info"
    fi
    rm -f "$tmpz"
  fi
  [[ -f "$infofile" ]] || return 0

  # Collect what is required and not already there.
  local -a wanted=()
  while IFS= read -r line; do
    line="${line%$'\r'}"   # a .info with CRLF line ends (flashem's)
    path="${line#*= \"}"; path="${path%\"}"
    [[ -z "$path" || "$path" == "$line" ]] && continue
    [[ -e "$sysdir/$path" ]] && continue
    # The same ROM as MAME's four chip dumps, which gameflix_pippin_rom fetched
    [[ "$path" == livadix/pippin.rom && -s "$sysdir/livadix/341s0254.u4" ]] && continue
    wanted+=("$path")
  done < <(grep -E '^firmware[0-9]+_path[[:space:]]*=' "$infofile")
  [[ ${#wanted[@]} -eq 0 ]] && return 0

  # One first-party zip can cover the whole list, so it goes first and the list is taken again afterwards rather than fetched over.
  if gameflix_system_zip "$corebin"; then
    local -a left=()
    for path in "${wanted[@]}"; do [[ -e "$sysdir/$path" ]] || left+=("$path"); done
    wanted=("${left[@]}")
    [[ ${#wanted[@]} -eq 0 ]] && return 0
  fi

  gameflix_bios_index || { echo "Firmware missing for $corebin and the BIOS pack listing could not be fetched: ${wanted[*]}" >&2; return 0; }

  for path in "${wanted[@]}"; do
    key="${path,,}"
    href=$(awk -F'\t' -v k="$key" '$1==k{print $2; exit}' "$bios_index")
    # The pack lays some files out flat that a core wants in a subdirectory (dc/dc_boot.bin), so fall back to the file name alone when it is unambiguous.
    if [[ -z "$href" ]]; then
      local base="${key##*/}" hits
      hits=$(awk -F'\t' -v b="$base" '$1==b || substr($1, length($1)-length(b)) == "/" b {print $2}' "$bios_index")
      [[ $(printf '%s\n' "$hits" | grep -c .) -eq 1 ]] && href="$hits"
    fi
    local url=""
    if [[ -n "$href" ]]; then
      url="$bios_pack_url/$href"
    elif [[ "$path" == *.zip ]]; then
      # A .zip in a firmware list is a MAME system ROM set, not a file the BIOS pack would carry - flycast's Naomi and Atomiswave boards, for one.
      url="$mame_rom_url/${path##*/}"
    fi
    if [[ -z "$url" ]]; then
      # Last try before giving up: the machine's own MAME set, which keeps its ROMs under the names they had (5200.rom, exec.bin, iplrom.dat).
      if gameflix_from_mame_set "$corebin" "${path##*/}" "$sysdir/$path"; then
        echo "Fetched firmware $path from the MAME set" >&2
        continue
      fi
      echo "Firmware $path is not in the BIOS pack - put it in $sysdir/$path yourself" >&2
      missing=1
      continue
    fi
    echo "Fetching firmware $path ..." >&2
    mkdir -p "$(dirname "$sysdir/$path")"
    # a MAME set: the recent set first, as for the system ROMs
    if [[ "$url" == "$mame_rom_url/"* ]] && curl -sfL --retry 3 --max-time 300 -o "$sysdir/$path" "$(gameflix_mame_sys_url "${path##*/}")"; then
      continue
    fi
    gameflix_ia_auth
    if ! curl -sfL --location-trusted --max-time 300 ${ia_auth:+-H "Authorization: $ia_auth"} -o "$sysdir/$path" "$url"; then
      rm -f "$sysdir/$path"
      echo "Firmware not found: $path - put it in $sysdir/$path yourself" >&2
      missing=1
    fi
  done
  return $missing
}

# Commander X16 (x16emu_libretro): the KERNAL ROM
x16_rom_release="r49"
gameflix_x16_rom() {
  local dest="$sysdir/x16/rom.bin" tmpz
  [[ -s "$dest" ]] && return 0
  tmpz=$(mktemp)
  echo "Fetching the Commander X16 KERNAL ROM ($x16_rom_release) ..." >&2
  mkdir -p "$sysdir/x16"
  if curl -sfL --max-time 300 -o "$tmpz" \
       "https://github.com/X16Community/x16-emulator/releases/download/$x16_rom_release/x16emu_linux-x86_64-$x16_rom_release.zip" &&
     unzip -ojq "$tmpz" rom.bin -d "$sysdir/x16" && [[ -s "$dest" ]]; then
    rm -f "$tmpz"
    return 0
  fi
  rm -f "$tmpz" "$dest"
  echo "Could not fetch rom.bin - put it in $dest yourself" >&2
  return 1
}

# GP2X, Wiz, Caanoo, OpenPandora and the LeapFrog Didj / Leapster Explorer (portux_libretro): dynamically linked games run on the device's firmware libraries.
gameflix_gph_firmware() {
  [[ -d "$sysdir/magiceyes" && ! -e "$sysdir/portux" ]] && mv "$sysdir/magiceyes" "$sysdir/portux"   # the core's former name
  if [[ -d "$radir/config/magiceyes" && ! -e "$radir/config/Portux" ]]; then
    mv "$radir/config/magiceyes" "$radir/config/Portux"; sed -i 's/^magiceyes_/portux_/' "$radir/config/Portux/"*.opt 2>/dev/null
  fi
  local base="$sysdir/portux" dir="$sysdir/portux/firmware" f have path name url eabi="$base/rootfs-eabi/lib/ld-linux.so.3"
  case "$1" in
    */pandora/*) name="OpenPandora SuperZaxxon 1.76"; f="SuperZaxxon176.zip"; have="$dir/fw/pandora/usr/lib"
                 url="https://archive.org/download/openpandora-superzaxxon-firmware/$f"
                 eabi="$base/rootfs-eabi/pandora/libSDL-1.2.so.0" ;;
    */webos/*) name="webOS 3.0.5 (HP TouchPad Doctor)"; f="webosdoctorp305hstnhwifi.jar"; have="$dir/fw/webos/lib/ld-linux.so.3"
               url="https://archive.org/download/webOSDoctors/$f"
               eabi="$base/rootfs-eabi/pandora/libpdl.so" ;;
    */wiz/*) name="Wiz 1.1.0"; f="Wiz_1.1.0_090617.zip"; have="$dir/fw/wiz/lib"
             path="wiz%2Fuploads%2FHome%2FWIZ%20-%20Firmwares%2F$f" ;;
    */caanoo/*) name="Caanoo 1.6.1"; f="v1.6.1_rev167_caanoo.zip"; have="$dir/fw/caanoo/lib"
                path="caanoo%2Fuploads%2FHome%2FCaanoo%20-%20Firmwares%2F$f" ;;
    */gcw0/*) name="GCW Zero (OpenDingux rescue CD)"; f="opendingux-rescue-cd-v0.3.iso"; have="$dir/fw/gcw0/lib/ld-uClibc.so.0"
              url="https://archive.org/download/opendingux-rescue-cd-v0.3/$f" ;;
    */retrofw/*) name="RetroFW 2.3"; f="retrofw-2.3-rootfs.squashfs"; have="$dir/fw/retrofw/lib/ld-uClibc.so.0"
                 url="https://github.com/retrofw/retrofw.github.io/releases/download/v2.3/rootfs.squashfs" ;;
    */rs90/*) name="OpenDingux 2022 (RS-90)"; f="rs90-update-2022-09-21.opk"; have="$dir/fw/rs90/run/udev/data/c13:64"
              url="https://github.com/OpenDingux/buildroot/releases/download/od-2022.09.22/$f" ;;
    */funkey/*) name="FunKey-OS 2.3.0 SDK"; f="FunKey-sdk-2.3.0.tar.gz"; have="$dir/fw/funkey/lib/ld-musl-armhf.so.1"
                url="https://github.com/FunKey-Project/FunKey-OS/releases/download/FunKey-OS-2.3.0/$f" ;;
    */miyoo/*) name="MiyooCFW"; f="miyoocfw-rootfs.tar.xz"; have="$dir/fw/miyoo/lib/ld-uClibc.so.0"
               url="https://raw.githubusercontent.com/MiyooCFW/sdcard/fb3b56c071e432e99381b9369e7c35d264bc4390/rootfs.tar.xz" ;;
    */dingoo/*) name="Dingux"; f="Dingux Filesystem and GMENU2X setup pack.zip"; have="$dir/fw/dingux/lib/ld-uClibc.so.0"
                path="dingoo%2Fuploads%2FHome%2FDingoo%20-%20Applications%2FSystem%20Apps%2FDingux%20Filesystem%20and%20GMENU2X%20setup%20pack.zip" ;;
    *) name="GP2X F100 4.0.0"; f="F100_4.0.0_080307.zip"; have="$base/rootfs/lib/ld-linux.so.2"
       path="gp2x%2Fuploads%2FHome%2Fgp2x%20-%20Firmwares%2F$f" ;;
  esac
  mkdir -p "$dir"
  # LeapFrog Didj: the system packages of its 1.32 update, which the core installs into fw/didj
  if [[ "$1" == */didj/* ]]; then
    local p
    eabi="$base/rootfs-eabi/didj/libopengles_lite.so"; have="$dir/fw/didj/Didj/Base/bin/RealAppManager"
    [[ -e "$have" ]] || for p in 0003-000001 0004-000001 0005-000003 0006-000005 0007-000006 0008-000007 0009-000008 000A-000001 000B-000004 000C-000002; do
      f="DIDJ-0x000E$p.lfp"; [[ -s "$dir/$f" ]] && continue
      echo "Fetching the Didj firmware ($f) ..." >&2
      if curl -sfL --retry 3 --max-time 600 -o "$dir/$f.part" "https://archive.org/download/didjfirmware132/$f" && unzip -l "$dir/$f.part" >/dev/null 2>&1; then mv "$dir/$f.part" "$dir/$f"
      else rm -f "$dir/$f.part"; echo "Could not fetch $f - Didj games need it in $dir" >&2; fi
    done
    name="LeapFrog Didj"
  fi
  # Leapster Explorer: Firmware Base.lfp and the two language packs, which the core installs into fw/lexplorer
  if [[ "$1" == */lexplorer/* ]]; then
    local u; have="$dir/fw/lexplorer/LF/Bulk/LanguagePack_en/meta.inf"; name="Leapster Explorer"; eabi="$base/rootfs-eabi/didj/libopengles_lite.so"
    [[ -e "$have" ]] || for f in "Firmware Base.lfp" "Language Pack.lf2" "Language Pack EN.lf2"; do
      [[ -s "$dir/$f" ]] && continue
      echo "Fetching the Leapster Explorer firmware ($f) ..." >&2; u="${f// /%20}"
      if curl -sfL --retry 3 --max-time 900 -o "$dir/$f.part" "https://archive.org/download/didj-leapsterexplorer-leappadexplorer/EnglishLeapsterExplorer/$u" &&
         { unzip -l "$dir/$f.part" >/dev/null 2>&1 || [[ "$(head -c 3 "$dir/$f.part")" == BZh ]]; }; then mv "$dir/$f.part" "$dir/$f"
      else rm -f "$dir/$f.part"; echo "Could not fetch $f - Leapster Explorer games need it in $dir" >&2; fi
    done
  fi
  # LeapPad Explorer: FW Base.lfp, the two language packs, the keyboard widget and the video titles' movie player into firmware/lpad, which the core installs into fw/lpad
  if [[ "$1" == */lpad/* ]]; then
    local u xmv=(); have="$dir/fw/lpad/LF/Bulk/LanguagePack_en/meta.inf"; name="LeapPad Explorer"; eabi="$base/rootfs-eabi/didj/libopengles_lite.so"
    mkdir -p "$dir/lpad"
    [[ -e "$dir/fw/lpad/LF/Bulk/ProgramFiles/XMV/meta.inf" ]] || xmv=("Video Player (XMV).lf2")
    { [[ -e "$have" ]] && printf '%s\n' "${xmv[@]}" || printf '%s\n' "FW Base.lfp" "Language Pack.lf2" "Language Pack EN.lf2" "Keyboard Widget.lf2" "${xmv[@]}"; } | while IFS= read -r f; do
      [[ -n "$f" ]] || continue
      [[ -s "$dir/lpad/$f" ]] && continue
      echo "Fetching the LeapPad Explorer firmware ($f) ..." >&2; u="${f// /%20}"
      if curl -sfL --retry 3 --max-time 900 -o "$dir/lpad/$f.part" "https://archive.org/download/didj-leapsterexplorer-leappadexplorer/EnglishLeapPad1Explorer/$u" &&
         { unzip -l "$dir/lpad/$f.part" >/dev/null 2>&1 || [[ "$(head -c 3 "$dir/lpad/$f.part")" == BZh ]]; }; then mv "$dir/lpad/$f.part" "$dir/lpad/$f"
      else rm -f "$dir/lpad/$f.part"; echo "Could not fetch $f - LeapPad Explorer games need it in $dir/lpad" >&2; fi
    done
  fi
  # LeapPad2: its Firmware Base (PAD2-0x00220004-001000.lfp) into firmware/lpad2, which the core installs into fw/lpad2; the critical folders no dumped set has (language packs, widgets) the core makes itself
  if [[ "$1" == */lpad2/* ]]; then
    have="$dir/fw/lpad2/LF/Base/bin/AppManager"; name="LeapPad2"; eabi="$base/rootfs-eabi/didj/libopengles_lite.so"; f="PAD2-0x00220004-001000.lfp"
    mkdir -p "$dir/lpad2"
    if [[ ! -e "$have" && ! -s "$dir/lpad2/$f" ]]; then
      echo "Fetching the LeapPad2 firmware ($f) ..." >&2
      if curl -sfL --retry 3 --max-time 900 -o "$dir/lpad2/$f.part" "https://archive.org/download/LF-Firmware-Collection/$f" &&
         unzip -l "$dir/lpad2/$f.part" >/dev/null 2>&1; then mv "$dir/lpad2/$f.part" "$dir/lpad2/$f"
      else rm -f "$dir/lpad2/$f.part"; echo "Could not fetch $f - LeapPad2 games need it in $dir/lpad2" >&2; fi
    fi
  fi
  if [[ "$1" != */didj/* && "$1" != */lexplorer/* && "$1" != */lpad/* && "$1" != */lpad2/* && ! -e "$have" && ! -s "$dir/$f" ]]; then
    echo "Fetching the $name firmware ..." >&2
    if curl -sfL --retry 3 --max-time 1800 -o "$dir/$f.part" \
         "${url:-https://archive.org/download/openhandhelds032019/openhandhelds.zip/openhandhelds%2Fdl.openhandhelds.org%2F$path}" &&
       { { [[ "$f" == *.iso ]] && [[ "$(dd if="$dir/$f.part" bs=1 skip=32769 count=5 2>/dev/null)" == CD001 ]]; } ||
         { [[ "$f" == *.squashfs || "$f" == *.opk ]] && [[ "$(head -c 4 "$dir/$f.part")" == hsqs ]]; } ||
         { [[ "$f" == *.xz ]] && [[ "$(head -c 5 "$dir/$f.part" | tail -c 4)" == 7zXZ ]]; } ||
         { [[ "$f" == *.tar.gz ]] && gzip -t "$dir/$f.part" 2>/dev/null; } ||
         unzip -l "$dir/$f.part" >/dev/null 2>&1; }; then
      mv "$dir/$f.part" "$dir/$f"
    else
      rm -f "$dir/$f.part"
      echo "Could not fetch the $name firmware - dynamically linked games need $dir/$f" >&2
    fi
  fi
  # GP2X games started by a script on a runtime from the SD card (Python, JamVM, Fenix): its zip into firmware/, the core unpacks it into fw/gp2x-sd
  if [[ "$1" == */gp2x/* && -s "$1" ]]; then
    local g rt=() p; g=$(unzip -p "$1" '*.gpe' '*.GPE' 2>/dev/null | tr -d '\0' | head -c 200000)
    [[ "$g" == *python* && ! -e "$dir/fw/gp2x-sd/python/python" ]] && rt+=("python-gp2x-2.2.4.zip")
    [[ "$g" == *jamvm* && ! -e "$dir/fw/gp2x-sd/jamvm/bin/jamvm" ]] && rt+=("java-GP2X-Runtime-1.0b2.0.zip")
    [[ "$g" == *fxi* && ! -e "$dir/fw/gp2x-sd/fenix/runtime/fxi" ]] && rt+=("fenixb6.zip")
    for p in "${rt[@]}"; do
      [[ -s "$dir/$p" ]] && continue
      echo "Fetching the GP2X runtime $p ..." >&2
      if curl -sfL --retry 3 --max-time 900 -o "$dir/$p.part" "https://archive.org/download/openhandhelds032019/openhandhelds.zip/openhandhelds%2Fdl.openhandhelds.org%2Fgp2x%2Fuploads%2FHome%2Fgp2x%20-%20Development%2FUtilities%2F$p" &&
         unzip -l "$dir/$p.part" >/dev/null 2>&1; then mv "$dir/$p.part" "$dir/$p"
      else rm -f "$dir/$p.part"; echo "Could not fetch $p - the game needs it in $dir" >&2; fi
    done
  fi
  case "$1" in
    */wiz/*|*/caanoo/*|*/pandora/*|*/webos/*|*/didj/*|*/lexplorer/*|*/lpad/*|*/lpad2/*)
      if [[ ! -e "$eabi" ]]; then
        local tmpz; tmpz=$(mktemp)
        echo "Fetching the EABI runtime for $name games ..." >&2
        if curl -sfL --retry 3 --max-time 600 -o "$tmpz" \
             "https://github.com/WizzardSK/portux-libretro/releases/download/libretro-latest/portux_rootfs-eabi.zip" &&
           unzip -oq "$tmpz" -d "$base"; then :
        else
          echo "Could not fetch the EABI runtime - $name games need $base/rootfs-eabi" >&2
        fi
        rm -f "$tmpz"
      fi ;;
  esac
  # webOS apps made for the phones run as a Palm Pre, and games drawing for a turned device get the core's screen rotation
  case "$1" in
    */webos/*)
      local cache="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix" lst n opt line
      lst="$cache/webos_opts.tsv"; mkdir -p "$cache"
      if [[ ! -s "$lst" || -n "$(find "$lst" -mtime +7 2>/dev/null)" ]]; then
        curl -sfL --max-time 60 -o "$lst.tmp" "https://wizzardsk.github.io/webos_opts.tsv" && mv "$lst.tmp" "$lst"
        rm -f "$lst.tmp"
      fi
      n="${1##*/}"; opt="$radir/config/Portux/${n%.*}.opt"
      line=$([[ -s "$lst" ]] && awk -F'\t' -v n="$n" '$1 == n { print $2; exit }' "$lst")
      if [[ ! -e "$opt" && -n "$line" ]]; then
        mkdir -p "$radir/config/Portux"
        printf '%s\n' "$line" | tr '|' '\n' > "$opt"
      fi ;;
  esac
  return 0
}

# VTech V.Flash (flashem_libretro): the core wants a boot ROM in system/flashem, 70004.bin (German) or vflash_us.bin (US).
gameflix_vflash_bios() {
  local dir="$sysdir/flashem"
  [[ -s "$dir/70004.bin" || -s "$dir/vflash_us.bin" ]] && return 0
  mkdir -p "$dir"
  echo "Fetching the V.Flash boot ROM (US) ..." >&2
  if curl -sfL --max-time 300 -o "$dir/vflash_us.bin.part" \
       "https://archive.org/download/vtech-vflash-nor-dump/A29L160ATV%40TSOP48.BIN" &&
     [[ $(stat -c %s "$dir/vflash_us.bin.part" 2>/dev/null) == 2097152 ]]; then
    mv "$dir/vflash_us.bin.part" "$dir/vflash_us.bin"
    return 0
  fi
  rm -f "$dir/vflash_us.bin.part"
  echo "Could not fetch the boot ROM - put 70004.bin or vflash_us.bin in $dir yourself" >&2
  return 1
}

# Fukutake StudyBox (mesen2_libretro): the cassette deck's BIOS as system/StudyBox.bin, where Mesen looks for it.
gameflix_studybox_bios() {
  local dir="$sysdir" tmp rc=1
  [[ -s "$dir/StudyBox.bin" ]] && return 0
  mkdir -p "$dir"; tmp=$(mktemp -d)
  echo "Fetching the StudyBox BIOS ..." >&2
  gameflix_ia_auth
  if curl -sfL --location-trusted --max-time 300 ${ia_auth:+-H "Authorization: $ia_auth"} -o "$tmp/b.zip" \
       "https://archive.org/download/ni-roms/roms/Fukutake%20Publishing%20-%20StudyBox.zip/%5BBIOS%5D%20StudyBox%20%28Japan%29%20%28Unl%29.zip" &&
     unzip -p "$tmp/b.zip" '*.nes' > "$tmp/StudyBox.bin" &&
     [[ $(stat -c %s "$tmp/StudyBox.bin" 2>/dev/null) == 262144 ]]; then
    mv "$tmp/StudyBox.bin" "$dir/StudyBox.bin" && rc=0
  fi
  rm -rf "$tmp"
  [[ $rc -eq 0 ]] || echo "Could not fetch the StudyBox BIOS - put StudyBox.bin into $dir yourself" >&2
  return $rc
}

# Bandai Pippin (livadix_libretro): the console's ROM in system/livadix, known to the core by its content.
gameflix_pippin_rom() {
  local dir="$sysdir/livadix" tmp
  [[ -s "$dir/pippin-dev.rom" && ( -s "$dir/pippin.rom" || -s "$dir/341s0254.u4" ) ]] && return 0
  mkdir -p "$dir"
  tmp=$(mktemp -d)
  echo "Fetching the Pippin ROMs ..." >&2
  if curl -sfL --retry 3 --max-time 300 -o "$tmp/r.zip" "$(gameflix_mame_sys_url pippin)" &&
     unzip -ojq "$tmp/r.zip" '341s025[1-4].u?' -d "$dir" &&
     unzip -p "$tmp/r.zip" '*gm flash*.rom' > "$tmp/dev.rom" && [[ -s "$tmp/dev.rom" ]]; then
    mv "$tmp/dev.rom" "$dir/pippin-dev.rom"
    rm -rf "$tmp"
    return 0
  fi
  rm -rf "$tmp"
  echo "Could not fetch the Pippin ROMs - put pippin.rom (Kinka 1.0) or pippin-dev.rom in $dir yourself" >&2
  return 1
}

# Macintosh CDs (livadix_libretro macintosh_auto)
gameflix_livadix_mac() {
  local dir="$sysdir/livadix" name opt tmp rc=0
  mkdir -p "$dir"
  tmp=$(mktemp -d)
  if [[ ! -s "$dir/ff7439ee.rom" ]]; then
    echo "Fetching the Quadra 605 ROM ..." >&2
    if curl -sfL --retry 3 --max-time 300 -o "$tmp/r.zip" "$(gameflix_mame_sys_url macqd605)" &&
       unzip -p "$tmp/r.zip" '*ff7439ee.bin' > "$tmp/rom" && [[ -s "$tmp/rom" ]]; then
      mv "$tmp/rom" "$dir/ff7439ee.rom"
    else
      echo "Could not fetch the Quadra 605 ROM - put ff7439ee.rom in $dir yourself (the core uses the 6100 meanwhile)" >&2
    fi
  fi
  if [[ ! -s "$dir/9feb69b3.rom" ]]; then
    echo "Fetching the Power Macintosh 6100 ROM ..." >&2
    if curl -sfL --retry 3 --max-time 300 -o "$tmp/r.zip" "$(gameflix_mame_sys_url pmac6100)" &&
       unzip -p "$tmp/r.zip" '*9feb69b3.rom' > "$tmp/rom" && [[ -s "$tmp/rom" ]]; then
      mv "$tmp/rom" "$dir/9feb69b3.rom"
    else
      echo "Could not fetch the ROM - put 9feb69b3.rom in $dir yourself" >&2; rc=1
    fi
  fi
  if [[ ! -s "$dir/78f57389.rom" ]]; then
    echo "Fetching the Power Macintosh G3 ROM ..." >&2
    if curl -sfL --retry 3 --max-time 300 -o "$tmp/rom" "https://archive.org/download/macroms/Mac_ROMs.zip/Mac_ROMs%2FPowerPC%2FOld%20World%2FPower%20Macintosh%20G3%2F1997-11%20-%2078F57389%20-%20Power%20Mac%20G3%20%28v3%29.ROM" &&
       [[ $(od -An -t x1 -N 4 "$tmp/rom" | tr -d ' ') == 78f57389 ]]; then
      mv "$tmp/rom" "$dir/78f57389.rom"
    fi
  fi
  if [[ ! -s "$dir/macintosh.img" && ! -s "$dir/macintosh.chd" ]]; then
    echo "Fetching the System 7.5.5 hard disk ..." >&2
    if curl -sfL --retry 3 --max-time 900 -o "$dir/macintosh.chd.part" "https://archive.org/download/mame-software-list-chds-2/mac_hdd/mac755/mac755.chd"; then
      mv "$dir/macintosh.chd.part" "$dir/macintosh.chd"
    else
      rm -f "$dir/macintosh.chd.part"
      echo "Could not fetch the hard disk - put a raw image with a System as macintosh.img in $dir yourself" >&2; rc=1
    fi
  fi
  rm -rf "$tmp"
  name="${2##*/}"; name="${name%.*}"
  opt="$radir/config/Livadix/$name.opt"
  mkdir -p "$radir/config/Livadix"
  if [[ ! -s "$opt" ]]; then
    cp "$radir/config/Livadix/Livadix.opt" "$opt" 2>/dev/null || : > "$opt"
    sed -i '/^livadix_machine *=/d' "$opt"
  fi
  grep -q '^livadix_machine *=' "$opt" || printf 'livadix_machine = "macintosh_auto"\n' >> "$opt"
  return $rc
}

# Nokia N-Gage (eka2l1_libretro): the core runs on a device installed under system/eka2l1 (devices.yml, drives/z, roms).
gameflix_ngage_firmware() {
  local dir="$sysdir/eka2l1" tmp
  [[ -s "$dir/devices.yml" ]] && return 0
  mkdir -p "$dir"
  tmp=$(mktemp -d)
  echo "Fetching the N-Gage QD firmware ..." >&2
  if curl -sfL --max-time 900 -o "$tmp/fw.zip" \
       "https://archive.org/download/n-gage-rom-eka-2-l-1-windows-x-86-64/N-GageROM%20%2B%20EKA2L1-Windows-x86_64.zip" &&
     unzip -oq "$tmp/fw.zip" 'N-GageROM/Data/*' 'N-GageROM/devices.yml' -d "$tmp" &&
     cp -r "$tmp/N-GageROM/Data/drives" "$tmp/N-GageROM/Data/roms" "$dir/" &&
     cp "$tmp/N-GageROM/devices.yml" "$dir/devices.yml"; then
    rm -rf "$tmp"
    return 0
  fi
  rm -rf "$tmp"
  echo "Could not fetch the N-Gage firmware - install a device into $dir yourself" >&2
  return 1
}

# Nokia Symbian^3 (eka2l1_libretro): the games run on a Nokia C7-00.
gameflix_symbian_firmware() {
  local dir="$sysdir/eka2l1/firmware/C7-00" tmp fa mnt rc=1
  [[ -s "$dir/C7.rom" && -s "$dir/C7.RPKG" ]] && return 0
  grep -qs '^C7.rom ' "$sysdir/eka2l1/firmware/installed.txt" && return 0
  mkdir -p "$dir"
  tmp=$(mktemp -d)
  echo "Fetching the Nokia C7-00 firmware (116 MB) ..." >&2
  if curl -sfL --max-time 1800 -o "$tmp/c7.7z" \
       "https://archive.org/download/images-1_202601/Symbian%20OS%20rom.zip/Symbian%20OS%20rom%20dump%20%28for%20eka2l1%20emulator%29%2FSymbian%5E3%20Anna%20Belle%2FC7-00%20%28Symbian%5E3%29.7z"; then
    if command -v 7z >/dev/null; then
      7z e -y -bd -o"$dir" "$tmp/c7.7z" 'C7-00 (Symbian^3)/C7.rom' 'C7-00 (Symbian^3)/C7.RPKG' >/dev/null && rc=0
    elif command -v bsdtar >/dev/null; then
      bsdtar -xf "$tmp/c7.7z" -C "$tmp" && mv "$tmp/C7-00 (Symbian^3)/C7.rom" "$tmp/C7-00 (Symbian^3)/C7.RPKG" "$dir/" && rc=0
    elif fa=$(gameflix_fuse_archive); then
      mnt="$tmp/mnt"; mkdir -p "$mnt"
      if "$fa" "$tmp/c7.7z" "$mnt"; then
        cp "$mnt/C7-00 (Symbian^3)/C7.rom" "$mnt/C7-00 (Symbian^3)/C7.RPKG" "$dir/" && rc=0
        fusermount -u "$mnt" 2>/dev/null || umount "$mnt"
      fi
    fi
  fi
  rm -rf "$tmp"
  [[ $rc -eq 0 ]] || { rm -f "$dir/C7.rom" "$dir/C7.RPKG"; echo "Could not fetch the Nokia C7-00 firmware - put C7.rom and C7.RPKG into $dir yourself" >&2; }
  return $rc
}

# Common Source Code Project (csp_libretro <machine>): one core for the machines of Takeda's emulators.
gameflix_csp_roms() {
  local dir="$sysdir/csp/$1" tmp set="$1" pairs pair member name skip rc=0
  case "$1" in
    pasopia)  pairs="tbasic.rom>TBASIC.ROM|5t_2716.ic79>FONT.ROM" ;;
    pasopia7) pairs="basic.rom>BASIC.ROM|bios.rom>BIOS.ROM|2732.ic146>FONT.ROM@2048" ;;
    multi8)   pairs="basic.rom>BASIC.ROM|font.rom>FONT.ROM|kanji.rom>KANJI.ROM" ;;
    pc8201)   pairs="3256a41-3b1*>IPL.ROM" ;;
    mz80b)    pairs="ipl.rom>IPL.ROM|mzfont.rom>FONT.ROM" ;;
    fp1100)   pairs="basic.rom>BASIC.ROM|sub1.rom>SUB1.ROM|sub2.rom>SUB2.ROM|sub3.rom>SUB3.ROM" ;;
    familybasic) pairs="" ;;
    *) return 0 ;;
  esac
  mkdir -p "$dir"
  tmp=$(mktemp -d)
  if [[ "$1" == familybasic ]]; then
    if [[ ! -s "$dir/BASIC_V3.NES" ]]; then
      echo "Fetching Family BASIC V3 ..." >&2
      gameflix_ia_auth
      curl -sfL --location-trusted --max-time 300 ${ia_auth:+-H "Authorization: $ia_auth"} -o "$tmp/f.zip" \
        "https://archive.org/download/ni-roms/roms/Nintendo%20-%20Nintendo%20Entertainment%20System%20%28Headered%29.zip/Family%20BASIC%20V3%20%28Japan%29.zip" &&
        unzip -p "$tmp/f.zip" '*.nes' > "$dir/BASIC_V3.NES" &&
        cp "$dir/BASIC_V3.NES" "$dir/BASIC.NES"
      rc=$?
    fi
  else
    local have=1
    while IFS= read -r pair; do
      name="${pair##*>}"; name="${name%@*}"
      [[ -s "$dir/$name" ]] || have=0
    done < <(printf '%s\n' "$pairs" | tr '|' '\n')
    if [[ $have == 0 ]]; then
      echo "Fetching the $set ROMs ..." >&2
      if curl -sfL --retry 3 --max-time 300 -o "$tmp/r.zip" "$(gameflix_mame_sys_url "$set")"; then
        while IFS= read -r pair; do
          member="${pair%>*}"; name="${pair##*>}"; skip=0
          [[ "$name" == *@* ]] && { skip="${name#*@}"; name="${name%@*}"; }
          unzip -p "$tmp/r.zip" "$member" | tail -c +$((skip + 1)) | head -c $((skip ? skip : 1048576)) > "$dir/$name" || rc=1
          [[ -s "$dir/$name" ]] || rc=1
        done < <(printf '%s\n' "$pairs" | tr '|' '\n')
      else
        rc=1
      fi
    fi
  fi
  rm -rf "$tmp"
  [[ $rc == 0 ]] || echo "Could not fetch the $1 ROMs - put them in $dir yourself" >&2
  return $rc
}

# The machine is picked by the core options Manufacturer and Machine
gameflix_csp_setup() {
  local m="$1" rom="$2" optdir name maker label extra="" type=""
  optdir="$radir/config/Common Source Code Project"
  case "$m" in
    pasopia)  maker=TOSHIBA; label="TOSHIBA PASOPIA"
      # T-BASIC asks how many files first; RUN typed while CLOAD reads the tape waits in the keyboard buffer
      type='@700\n0\n@1000\nCLOAD\n@1300\nRUN\n' ;;
    pasopia7) maker=TOSHIBA; label="TOSHIBA PASOPIA 7"
      type='@1000\n0\n@1300\n0\n@1600\nCLOAD\n!wait\nRUN\n' ;;
    multi8)   maker=MITSUBISHI; label="MITSUBISHI Electric MULTI 8"
      # CLOAD wants the name, which a .cas holds after its ten sync bytes.
      local fname=""
      [[ "$rom" == *.[cC][aA][sS] && $(od -An -t x1 -N 2 "$rom" | tr -d ' ') == d3d3 ]] && fname=$(dd if="$rom" bs=1 skip=10 count=6 2>/dev/null | tr -d '\000' | tr -cd 'A-Za-z0-9 ' | tr 'A-Z' 'a-z')
      type="@300\nCLOAD\"${fname}\"\n!wait\nRUN\n" ;;
    pc8201)   maker=NEC; label="NEC PC-8201"
      # the menu's first entry is BASIC
      type='@300\n\n@500\nRUN"CAS:"\n' ;;
    mz80b)    maker=SHARP; label="SHARP MZ-80B" ;;   # the IPL loads the tape
    fp1100)   maker=CASIO; label="CASIO FP-1100"
      type='@300\nRUN"CAS0:"\n' ;;
    familybasic) maker=Nintendo; label="Nintendo Family BASIC"
      extra='csp_familybasic_boot_mode = "BASIC V3"\n'
      # The TOSEC tapes (8-bit WAVs) have the opposite polarity to the one the Famicom keyboard reads (CSP and MAME alike: ?TP ERROR)
      csp_rom="${rom%.*}.csp.wav"
      if [[ ! -s "$csp_rom" ]]; then
        if [[ $(od -An -t u2 -j 34 -N 2 "$rom" | tr -d ' ') == 8 ]]; then
          local a="" b="" i
          for ((i = 0; i < 256; i++)); do a+=$(printf '\\%03o' $i); b+=$(printf '\\%03o' $((255 - i))); done
          { head -c 44 "$rom"; tail -c +45 "$rom" | LC_ALL=C tr "$a" "$b"; } > "$csp_rom"
        else
          cp "$rom" "$csp_rom"
        fi
      fi
      rom="$csp_rom"
      # no motor control: LOAD, then Play, then RUN once the tape has played
      type='@40\nLOAD\n@60\n!play\n!wait\nRUN\n' ;;
    *) return 0 ;;
  esac
  case "$rom" in *.[wW][aA][vV]|*.[cC][aA][sS]|*.[cC][mM][tT]|*.[mM][zZ][tT]) ;; *) type="" ;; esac
  mkdir -p "$optdir"
  name="${rom##*/}"; name="${name%.*}"
  printf 'csp_maker = "%s"\ncsp_machine_%s = "%s"\n%b' "$maker" "$(printf '%s' "$maker" | tr 'A-Z' 'a-z')" "$label" "$extra" > "$optdir/$name.opt"
  rm -f "$rom.autotype"
  [[ -n "$type" ]] && printf '%b' "$type" > "$rom.autotype"
  return 0
}

# Sega Chihiro (xemu_libretro): the BIOS, the media board flash and the EEPROMs in system/xemu/Chihiro, under the MAME names the core looks for.
gameflix_chihiro_files() {
  local dir="$sysdir/xemu/Chihiro" pair from to
  local url="https://archive.org/download/ChihiroNetboot/Chihiro%20BIOS.zip/Chihiro%20BIOS%2F"
  mkdir -p "$dir"
  for pair in chihiro_xbox_bios.bin:chihiro_xbox_bios.bin fpr21042.bin:fpr21042_m29w160et.bin \
      ic10.bin:ic10_g24lc64.bin ic11.bin:ic11_24lc024.bin pc20.bin:pc20_g24lc64.bin; do
    from="${pair%%:*}"; to="${pair#*:}"
    [[ -s "$dir/$to" ]] && continue
    echo "Fetching firmware xemu/Chihiro/$to ..." >&2
    if ! curl -sfL --max-time 120 -o "$dir/$to" "$url$from"; then
      rm -f "$dir/$to"
      echo "Firmware not found: xemu/Chihiro/$to - put it in $dir/$to yourself" >&2
    fi
  done
}

# PlayStation 3 (rpcs3_libretro): a Redump disc image is encrypted
gameflix_ps3_dkey() {
  local name="${1##*/}" dir="$sysdir/rpcs3/data/redump" tmpz f k enc="" i c
  name="${name%.*}"
  [[ -s "$dir/$name.dkey" || -s "$dir/$name.key" ]] && return
  mkdir -p "$dir"
  for ((i=0;i<${#name};i++)); do c="${name:i:1}"; case "$c" in [a-zA-Z0-9._~-]) enc+="$c";; *) printf -v c '%%%02X' "'$c"; enc+="$c";; esac; done
  tmpz=$(mktemp)
  echo "Fetching the disc key of $name ..." >&2
  # the collection's keys are .key files (16 bytes); the core takes .dkey too
  if curl -sfL --max-time 60 -o "$tmpz" \
      "https://archive.org/download/sony-playstation-3-disc-keys-dkey-euler-collection/$enc.zip" &&
     f=$(unzip -Z1 "$tmpz" | grep -i -E '\.d?key$' | head -n 1) && [[ -n "$f" ]]; then
    k="$dir/$name.${f##*.}"
    unzip -p "$tmpz" "$f" > "$k"
    [[ -s "$k" ]] || rm -f "$k"
  else
    echo "No disc key found for $name - the core needs it in $dir/$name.dkey" >&2
  fi
  rm -f "$tmpz"
}

# Whether a core is a build for this machine.
gameflix_core_arch_ok() {
  local f="$1" want machine
  [[ -r "$f" ]] || return 1
  case "$(uname -m)" in
    x86_64)        want=62 ;;   # EM_X86_64
    aarch64|arm64) want=183 ;;  # EM_AARCH64
    armv7l|armv6l) want=40 ;;   # EM_ARM
    i?86)          want=3 ;;    # EM_386
    riscv64)       want=243 ;;  # EM_RISCV
    *)             return 0 ;;  # unknown host: do not second-guess it
  esac
  # e_machine is two little-endian bytes at offset 18, after the magic this also confirms.
  [[ "$(od -An -tx1 -N4 "$f" | tr -d ' ')" == "7f454c46" ]] || return 1
  machine=$(od -An -tu2 -j18 -N2 "$f" | tr -d ' ')
  [[ "$machine" == "$want" ]]
}

# Some cores need support files rather than a console BIOS
gameflix_system_zip() {
  local corebin="$1" stem norm line name href best="" cache tmpz
  cache="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix"
  stem="${corebin%_libretro}"
  norm=$(printf '%s' "${stem,,}" | tr -cd 'a-z0-9')
  local index="$cache/system_zips.index"
  if [[ ! -s "$index" ]] || [[ -n "$(find "$index" -mtime +30 2>/dev/null)" ]]; then
    mkdir -p "$cache"
    local html
    html=$(curl -sfL --max-time 60 "$system_zip_url/") || return 1
    : > "$index"
    printf '%s' "$html" | grep -o 'href="/assets/system/[^"]*\.zip"' | sed 's|href="/assets/system/||; s|"$||' | while IFS= read -r href; do
      name=$(printf '%b' "${href//%/\\x}")
      name="${name%.zip}"
      printf '%s\t%s\n' "$(printf '%s' "${name,,}" | tr -cd 'a-z0-9')" "$href" >> "$index"
    done
  fi
  [[ -s "$index" ]] || return 1
  # Exact first: "mame2003" must not take "MAME 2003-Plus.zip", which a prefix match on its own would hand it.
  best=$(awk -F'\t' -v k="$norm" '$1==k{print $2; exit}' "$index")
  [[ -z "$best" ]] && best=$(awk -F'\t' -v k="$norm" 'index($1,k)==1{print $2; exit}' "$index")
  [[ -z "$best" ]] && return 1
  tmpz=$(mktemp)
  echo "Fetching support files for $stem from the libretro buildbot ..." >&2
  if curl -sfL --max-time 300 -o "$tmpz" "$system_zip_url/$best" && unzip -oq "$tmpz" -d "$sysdir"; then
    rm -f "$tmpz"
    return 0
  fi
  rm -f "$tmpz"
  return 1
}

# A machine's BIOS is often in the merged MAME set under the same file name the core asks for
gameflix_mame_set_for_core() {
  case "$1" in
    freeintv_libretro)     echo intv ;;      # exec.bin, grom.bin
    o2em_libretro)         echo odyssey2 ;;  # o2rom.bin
    mednafen_pcfx_libretro) echo pcfx ;;     # pcfx.rom
    px68k_libretro)        echo x68000 ;;    # iplrom.dat, cgrom.dat
    *)                     echo "${1%_libretro}" ;;
  esac
}

# What the file is called inside the set.
gameflix_mame_member_for() {
  case "$1:$2" in
    a5200_libretro:5200.rom)              echo "co19156.u8" ;;
    gearcoleco_libretro:colecovision.rom) echo "313_10031-4005_73108a.u2" ;;
    mednafen_pcfx_libretro:pcfx.rom)      echo "pcfxbios.bin" ;;
    *)                                    echo "$2" ;;
  esac
}

# Pulls one named file out of a MAME set, downloading the set once per core.
gameflix_mame_firmware() {
  local core="$1" want="${2,,}"
  case "$want" in
    panafz10.bin|panafz1.bin)             echo "3do $want" ;;
    colecovision.rom|coleco.rom|os7.u2)   echo "coleco 313_10031-4005_73108a.u2" ;;
    o2rom.bin)                            echo "videopac o2bios.rom" ;;
    c52.bin)                              echo "videopacf c52.rom" ;;
    g7400.bin)                            echo "videopacp g7400.bin" ;;
    jopac.bin)                            echo "jopac jopac.bin" ;;
    sl31253.bin|sl31254.bin|sl90025.bin)  echo "channelf ${want%.bin}.rom" ;;
    disksys.rom)                          echo "fc_disksys rp2c33a-01a.bin" ;;
    kick34005.a500)                       echo "a500 315093-02.u2" ;;
    monit10.rom)                          echo "bk0010 monit10.rom" ;;
    b11m_bos.rom)                         echo "bk0011m b11m_bos.rom" ;;
    "7800 bios (u).rom")                  echo "a7800 7800.u7" ;;
    dc_boot.bin)                          echo "dcjp mpr-21931.ic501" ;;
    basic10.rom|basic11b.rom|telmon24.rom|teleass.rom|hyperbas.rom|pravetzt.rom)   # Oricutron's ROMs, the MAME machines' own
      [[ "$core" == oricutron* ]] && case "$want" in basic10.rom) echo "oric1 $want" ;; basic11b.rom) echo "orica $want" ;; pravetzt.rom) echo "prav8d $want" ;; *) echo "telstrat $want" ;; esac ;;
    bios7.bin)    [[ "$core" == melonds* ]] && echo "nds biosnds7.rom" ;;
    bios9.bin)    [[ "$core" == melonds* ]] && echo "nds biosnds9.rom" ;;
    firmware.bin) [[ "$core" == melonds* ]] && echo "nds firmware.bin" ;;
  esac
}

gameflix_from_mame_set() {
  local core="$1" want="$2" dest="$3" set_name member map cache zip
  cache="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix"
  map=$(gameflix_mame_firmware "$core" "$want")
  if [[ -n "$map" ]]; then
    set_name="${map%% *}"; member="${map#* }"
  else
    set_name=$(gameflix_mame_set_for_core "$core")
    member=$(gameflix_mame_member_for "$core" "$want")
  fi
  [[ -n "$set_name" ]] || return 1
  zip="$cache/mameset-$set_name.zip"
  if [[ ! -s "$zip" ]]; then
    mkdir -p "$cache"
    if ! curl -sfL --retry 3 --max-time 600 -o "$zip" "$(gameflix_mame_sys_url "$set_name")"; then
      gameflix_ia_auth
      curl -sfL --location-trusted --max-time 600 ${ia_auth:+-H "Authorization: $ia_auth"} \
        -o "$zip" "$mame_rom_url/$set_name.zip" || { rm -f "$zip"; return 1; }
    fi
  fi
  unzip -l "$zip" 2>/dev/null | grep -qF " $member" || return 1
  mkdir -p "$(dirname "$dest")"
  unzip -p "$zip" "$member" > "$dest" 2>/dev/null && [[ -s "$dest" ]] && return 0
  rm -f "$dest"
  return 1
}

# MAME wants a system's own ROM set - neogeo.zip, stvbios.zip, sms.zip - in its rompath, and without it the core stops before the first frame.
gameflix_mame_deps() {
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix" deps col="${2:-2}"
  deps="$cache/mame_deps.tsv"
  # Refetch when the copy is a month old, or a day old and doesn't know the driver yet (a platform added since it was fetched).
  if [[ ! -s "$deps" ]] || [[ -n "$(find "$deps" -mtime +30 2>/dev/null)" ]] ||
     { [[ -n "$(find "$deps" -mtime +0 2>/dev/null)" ]] &&
       ! awk -F'\t' -v d="$1" '$1 == d { f = 1 } END { exit !f }' "$deps" 2>/dev/null; }; then
    mkdir -p "$cache"
    curl -sfL --max-time 60 -o "$deps.tmp" "https://wizzardsk.github.io/mame_deps.tsv" && mv "$deps.tmp" "$deps"
    rm -f "$deps.tmp"
  fi
  if [[ "$col" == 2 ]]; then
    awk -F'\t' -v d="$1" '$1 == d { print $2; f = 1 } END { if (!f) print d }' "$deps" 2>/dev/null || echo "$1"
  else
    awk -F'\t' -v d="$1" '$1 == d { print $3 }' "$deps" 2>/dev/null
  fi
}

# A MAME start script (lua/<name>.lua on the site, the recipes the snap capture found for the platform)
gameflix_lua_str() { local v="${1//\\/\\\\}"; printf '%s' "${v//\"/\\\"}"; }
gameflix_mame_lua() {
  local name="$1" out="$2" spec="$3" cache="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix/lua" f
  mkdir -p "$cache"
  f="$cache/$name.lua"
  if [[ ! -s "$f" || -n "$(find "$f" -mtime +7 2>/dev/null)" ]]; then
    curl -sfL --max-time 60 -o "$f.tmp" "https://wizzardsk.github.io/lua/$name.lua" && mv "$f.tmp" "$f"
    rm -f "$f.tmp"
  fi
  [[ -s "$f" ]] || return 1
  local pre post t wait gap boot mode prefix body
  shopt -u patsub_replacement 2>/dev/null
  body=$(<"$f")
  body=${body//@GAME@/$(gameflix_lua_str "$lua_game")}
  body=${body//@HASH@/$(gameflix_lua_str "$lua_hash")}
  body=${body//@ITEM@/$(gameflix_lua_str "$lua_item")}
  if [[ -z "$spec" ]]; then printf '%s\n' "$body" > "$out"; return; fi
  if [[ "$name" == rk ]]; then
    # GO|T: the run command and when I is typed
    IFS='|' read -r pre t <<< "$spec"
    body=${body//@GO@/$pre}
    body=${body//@T@/${t:-4}}
    printf '%s\n' "$body" > "$out"
    return
  fi
  IFS='|' read -r pre post t wait gap boot mode prefix <<< "$spec"
  # Lua strings: the escapes stay, a quote is escaped.
  body=${body//@PRE@/${pre//\"/\\\"}}
  body=${body//@PREFIX@/${prefix//\"/\\\"}}
  body=${body//@MODE@/$mode}
  body=${body//@POST@/${post//\"/\\\"}}
  body=${body//@BOOT@/${boot//\"/\\\"}}
  body=${body//@T@/${t:-4}}
  body=${body//@WAIT@/${wait:-0}}
  body=${body//@GAP@/${gap:-0}}
  printf '%s\n' "$body" > "$out"
}

gameflix_fetch_mame_bios() {
  local driver="$1" dest="$HOME/share/bios" set tmp
  [[ -z "$driver" || "$driver" == -* ]] && return 0
  mkdir -p "$dest"
  for set in $(gameflix_mame_deps "$driver"); do
    # .gameflix-0289 lists the sets that came from the 0.289 set; one from an older set (the merged 0.268 or the earlier "latest") is fetched once more.
    [[ -e "$dest/$set.zip" ]] && grep -qxF "$set" "$dest/.gameflix-0289" 2>/dev/null && continue
    # RetroArch's own system directories are searched too, so a set that is already there is not fetched again.
    [[ -e "$sysdir/mame/bios/$set.zip" || -e "$sysdir/mame/roms/$set.zip" ]] && continue
    echo "Fetching MAME system ROMs $set.zip ..." >&2
    tmp="$dest/.$set.zip.part"
    if curl -sfL --retry 3 --max-time 600 -o "$tmp" "$(gameflix_mame_sys_url "$set")"; then
      mv -f "$tmp" "$dest/$set.zip"
      echo "$set" >> "$dest/.gameflix-0289"
      continue
    fi
    rm -f "$tmp"
    [[ -e "$dest/$set.zip" ]] && continue
    gameflix_ia_auth
    if ! curl -sfL --location-trusted --max-time 600 ${ia_auth:+-H "Authorization: $ia_auth"} -o "$dest/$set.zip" "$mame_rom_url/$set.zip"; then
      rm -f "$dest/$set.zip"
      # Not every driver has a set of its own - a cartridge machine keeps everything in the cartridge - so this is a note, not a failure.
      echo "No MAME system ROMs $set.zip in the MAME sets; continuing" >&2
    fi
  done
}


# Software named in the core arguments rather than picked on the page
mame_chd_dirs=()
gameflix_fetch_mame_software() {
  local -a words
  local i w prev="" list item lists got dest href chd listing
  read -ra words <<< "$1"
  for ((i = 1; i < ${#words[@]}; i++)); do
    w="${words[i]}"
    list=""; item=""
    if [[ "$w" =~ ^([a-z0-9_]+):([a-z0-9_]+)$ ]]; then
      list="${BASH_REMATCH[1]}"; item="${BASH_REMATCH[2]}"
    elif [[ "$w" =~ ^[a-z0-9_]+$ ]] && { [[ $i == 1 ]] || [[ "$prev" =~ ^-(cart|cass|flop|hard|cdrm|cdrom|rom|memc|utap|quik)[0-9]*$ ]]; }; then
      item="$w"
    fi
    prev="$w"
    [[ -z "$item" ]] && continue
    lists="$list"
    [[ -z "$lists" ]] && lists=$(gameflix_mame_deps "${words[0]}" 3)
    got=0
    for list in $lists; do
      dest="$HOME/share/bios/$list"
      if [[ -e "$dest/$item.zip" ]]; then got=1; break; fi
      if [[ -d "$dest/$item" ]]; then got=1; mame_chd_dirs+=("$list/$item"); break; fi
      mkdir -p "$dest"
      gameflix_ia_auth
      if curl -sfL --location-trusted ${ia_auth:+-H "Authorization: $ia_auth"} -o "$dest/$item.zip" \
           "https://archive.org/download/mame-sl/mame-sl/$list.zip/$list/$item.zip"; then
        echo "Fetched MAME software $list:$item" >&2; got=1; break
      fi
      rm -f "$dest/$item.zip"
      listing=$(curl -sfL --location-trusted ${ia_auth:+-H "Authorization: $ia_auth"} \
        "https://archive.org/download/mame-software-list-chds-2/$list/$item/") || continue
      while IFS= read -r href; do
        [[ -z "$href" ]] && continue
        mkdir -p "$dest/$item"
        chd=$(printf '%b' "${href//%/\\x}")
        echo "Fetching MAME software $list:$item ($chd) ..." >&2
        curl -sfL --location-trusted ${ia_auth:+-H "Authorization: $ia_auth"} -o "$dest/$item/$chd" \
          "https://archive.org/download/mame-software-list-chds-2/$list/$item/$href" && got=1 || rm -f "$dest/$item/$chd"
      done < <(printf '%s' "$listing" | grep -o 'href="[^"/?]*\.chd"' | sed 's/^href="//; s/"$//' | sort -u)
      [[ $got == 1 ]] && { mame_chd_dirs+=("$list/$item"); break; }
    done
    [[ $got == 0 ]] && echo "MAME software $w not found in the software-list sets; continuing" >&2
  done
}

# The CHD sets on the Internet Archive are older than the core
gameflix_chd_names() {
  local dir="$1" list="$2" item="$3" xml want have
  xml="$sysdir/mame/hash/$list.xml"
  [[ -d "$dir" && -f "$xml" ]] || return 0
  want=$(awk -v n="$item" '/<software /{ inside = (index($0, "name=\"" n "\"") > 0) } inside && /<disk / { if (match($0, /name="[^"]*"/)) print substr($0, RSTART + 6, RLENGTH - 7) } /<\/software>/{ inside = 0 }' "$xml")
  [[ $(printf '%s\n' "$want" | grep -c .) == 1 ]] || return 0
  [[ -e "$dir/$want.chd" ]] && return 0
  have=$(find "$dir" -maxdepth 1 -name '*.chd' -type f)
  [[ $(printf '%s\n' "$have" | grep -c .) == 1 ]] || return 0
  ln -sf "$(basename "$have")" "$dir/$want.chd"
}

# One file from the Internet Archive into $2.
gameflix_fetch() {
  local try rc resume=(-C -)
  for try in 1 2 3 4 5 6 7 8; do
    curl -sfL --location-trusted ${ia_auth:+-H "Authorization: $ia_auth"} "${resume[@]}" -o "$2.part" "$1"
    rc=$?
    if [[ $rc == 0 ]]; then mv -f "$2.part" "$2"; return 0; fi
    [[ $rc == 22 && ! -s "$2.part" ]] && break   # the server has no such file
    [[ $rc == 33 ]] && { resume=(); rm -f "$2.part"; }   # a file inside a zip on the Internet Archive takes no byte ranges: start over
    (( try < 8 )) && { echo "Download interrupted (curl $rc), resuming ..." >&2; sleep 3; }
  done
  rm -f "$2.part"
  return 1
}

# A Sega Lindbergh game unpacked by an earlier launcher is the folder beside where its zip was (gameflix_lindbergh)
lindbergh_unpacked=0
[[ "$core" == linuxloader_libretro && "$1" == *.zip && -n $(find "${1%.zip}" -mindepth 1 -maxdepth 1 ! -name gameflix-upper ! -name gameflix-work 2>/dev/null | head -n 1) ]] && lindbergh_unpacked=1
# eXoWin3x: the folder beside the zip holds only the conf and the overlay of C: now, the zip stays; unpacked only by an earlier launcher
[[ "$src" == *exowin3x* && "$1" == *.zip && -n $(find "${1%.zip}" -mindepth 1 -maxdepth 1 -type d ! -name gameflix-overlay 2>/dev/null | head -n 1) ]] && lindbergh_unpacked=1
# eXoWin9x: the folder beside the zip holds only the conf and the game's differencing disk now, the zip stays; unpacked only by an earlier launcher
[[ "$src" == *exowin9x* && "$1" == *.zip && -n $(find "${1%.zip}" -mindepth 2 -maxdepth 2 -iname '*.vhd' 2>/dev/null | head -n 1) ]] && lindbergh_unpacked=1
# The Atari Falcon Archive's game folders are fetched file by file (gameflix_falcon)
[[ "$src" == *atari-falcon_202301* || "$src" == */atari-tt/* ]] && lindbergh_unpacked=1

if [[ -n "$src" && ! -e "$1" && $lindbergh_unpacked == 0 ]]; then
  mkdir -p "$(dirname "$1")"
  relpath="${1#$HOME/share/roms/}"
  inner="${relpath#*/}"; inner="${inner#*/}"
  urlenc() { local LC_ALL=C s="$1" i c e=""; for ((i=0;i<${#s};i++)); do c="${s:i:1}"; case "$c" in [/a-zA-Z0-9._~-]) e+="$c";; *) printf -v c '%d' "'$c"; printf -v c '%%%02X' $((c & 255)); e+="$c";; esac; done; printf '%s' "$e"; }
  enc=$(urlenc "$inner")
  fname="${1##*/}"
  gameflix_ia_auth
  echo "Fetching $fname ..." >&2
  if [[ "$fname" != *.* && ( "$src" == *mame-software-list-chds* || "$core" == atarivcs ) ]]; then
    # A CHD software-list entry is a folder holding the disc or disk images (cd32/abreed3d/alien breed 3d (europe).chd)
    mkdir -p "$1"
    mirror_ext=chd; [[ "$core" == atarivcs ]] && mirror_ext=zip
    listing=$(curl -sfL --location-trusted ${ia_auth:+-H "Authorization: $ia_auth"} "${src}${enc}/") || listing=""
    got=0
    while IFS= read -r href; do
      [[ -z "$href" ]] && continue
      chd=$(printf '%b' "${href//%/\\x}")
      echo "Fetching $fname/$chd ..." >&2
      curl -sfL --location-trusted ${ia_auth:+-H "Authorization: $ia_auth"} -o "$1/$chd" "${src}${enc}/$href" && got=1 || rm -f "$1/$chd"
    done < <(printf '%s' "$listing" | grep -o 'href="[^"/?]*\.'"$mirror_ext"'"' | sed 's/^href="//; s/"$//' | sort -u)
    if [[ $got == 0 ]]; then
      rm -rf "$1"
      echo "Download failed: ${src}${enc}/" >&2
      exit 1
    fi
  elif ! gameflix_fetch "${src}${enc}" "$1"; then
    rm -f "$1"
    # Some TOSEC zips keep UTF-8 names without the UTF-8 flag
    enc437=""
    [[ "$inner" == *[![:ascii:]]* ]] && command -v iconv >/dev/null && enc437=$(urlenc "$(printf '%s' "$inner" | iconv -f CP437 -t UTF-8 2>/dev/null)")
    if [[ -z "$enc437" || "$enc437" == "$enc" ]] || ! gameflix_fetch "${src}${enc437}" "$1"; then
      rm -f "$1"
      echo "Download failed: ${src}${enc}" >&2
      exit 1
    fi
  fi
fi

# The files a cue sheet or an .m3u playlist names (a game's .bin tracks, the discs of a PSX game) and a PSX disc's subchannel data (Game.sbi)
gameflix_part_refs() {
  case "${1,,}" in
    *.cue) grep -i '^[[:space:]]*FILE[[:space:]]' "$1" | tr -d '\r' |
             sed -e 's/^[[:space:]]*[Ff][Ii][Ll][Ee][[:space:]]*"\([^"]*\)".*/\1/;t' -e 's/^[[:space:]]*[Ff][Ii][Ll][Ee][[:space:]]*\([^ ]*\).*/\1/' ;;
    *.m3u) tr -d '\r' < "$1" | grep -v '^[[:space:]]*#' | grep -v '^[[:space:]]*$' ;;
  esac
}
if [[ -n "$src" && -f "$1" ]]; then
  # (defined in the download above only when the game itself was fetched)
  declare -F urlenc >/dev/null || urlenc() { local LC_ALL=C s="$1" i c e=""; for ((i=0;i<${#s};i++)); do c="${s:i:1}"; case "$c" in [/a-zA-Z0-9._~-]) e+="$c";; *) printf -v c '%d' "'$c"; printf -v c '%%%02X' $((c & 255)); e+="$c";; esac; done; printf '%s' "$e"; }
  relpath="${1#$HOME/share/roms/}"
  inner="${relpath#*/}"; inner="${inner#*/}"
  idir=""; [[ "$inner" == */* ]] && idir="${inner%/*}/"
  ldir="${1%/*}"
  parts=("$1"); n=0
  while (( n < ${#parts[@]} && n < 64 )); do
    f="${parts[n]}"; ((n++))
    while IFS= read -r ref; do
      ref="${ref//\\//}"
      [[ -z "$ref" || "$ref" == /* || "$ref" == *..* || "$ref" == *:* ]] && continue
      if [[ ! -e "$ldir/$ref" ]]; then
        gameflix_ia_auth
        mkdir -p "$(dirname "$ldir/$ref")"
        echo "Fetching $ref ..." >&2
        gameflix_fetch "${src}$(urlenc "$idir$ref")" "$ldir/$ref" || echo "Download failed: $ref" >&2
      fi
      [[ -f "$ldir/$ref" ]] && parts+=("$ldir/$ref")
    done < <(gameflix_part_refs "$f")
    if [[ "$relpath" == psx/* && "${f,,}" =~ \.(chd|cue|bin|iso|img|pbp)$ ]]; then
      sbi="${f%.*}.sbi"; sbi="${sbi##*/}"
      [[ -e "$ldir/$sbi" ]] || { gameflix_ia_auth; gameflix_fetch "${src}$(urlenc "$idir$sbi")" "$ldir/$sbi"; }
    fi
  done
fi

# Sega Hikaru (odin_libretro): a clone's set holds only what differs from its parent (airtrixo, sgnascaro)
if [[ "$core" == odin_libretro* && -n "$src" && "$1" == *.zip ]]; then
  case "$(basename "$1" .zip)" in
    airtrixo) parent=airtrix ;; sgnascaro) parent=sgnascar ;; *) parent="" ;;
  esac
  if [[ -n "$parent" && ! -e "$(dirname "$1")/$parent.zip" ]]; then
    gameflix_ia_auth
    echo "Fetching $parent.zip (the parent set) ..." >&2
    curl -sfL --location-trusted ${ia_auth:+-H "Authorization: $ia_auth"} -o "$(dirname "$1")/$parent.zip" "${src}$parent.zip" || rm -f "$(dirname "$1")/$parent.zip"
  fi
fi

# A Sega Naomi GD-ROM game: flycast, as MAME, finds its disc in a folder named after the game beside its zip (ikaruga.zip, ikaruga/gdl-0010.chd).
if [[ "$src" == *"/sega-naomi-naomi2/"* && "$1" == *.zip ]]; then
  game="${1##*/}"; game="${game%.zip}"
  gddir="$(dirname "$1")/$game"
  if ! ls "$gddir"/*.chd >/dev/null 2>&1; then
    gdbase="${src%%/sega-naomi-naomi2/*}/sega-naomi-naomi2/$game/"
    gameflix_ia_auth
    listing=$(curl -sfL --location-trusted ${ia_auth:+-H "Authorization: $ia_auth"} "$gdbase") || listing=""
    while IFS= read -r href; do
      [[ -z "$href" ]] && continue
      chd=$(printf '%b' "${href//%/\\x}")
      mkdir -p "$gddir"
      echo "Fetching $game/$chd ..." >&2
      curl -sfL --location-trusted ${ia_auth:+-H "Authorization: $ia_auth"} -o "$gddir/$chd" "$gdbase$href" || rm -f "$gddir/$chd"
    done < <(printf '%s' "$listing" | grep -o 'href="[^"/?]*\.chd"' | sed 's/^href="//; s/"$//' | sort -u)
  fi
fi

# The largest file under a folder.
gameflix_largest() {
  find "$1" -type f -exec stat -c '%s	%n' {} + | sort -rn | head -n 1 | cut -f2-
}

# The disc image to start out of an extracted archive: the list's own type first, then the usual ones in order of preference, then the largest file.
gameflix_pick_image() {
  local dir="$1" want="$2" e f
  for e in $want cue gdi m3u ccd chd cdi iso bin img; do
    f=$(find "$dir" -type f -iname "*.$e" | sort | head -n 1)
    [[ -n "$f" ]] && { printf '%s' "$f"; return; }
  done
  gameflix_largest "$dir"
}

# fuse-archive for .rar/.7z: the installed one, else the static build from the gameflix repo
gameflix_fuse_archive() {
  command -v fuse-archive && return
  local arch bin="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix/bin/fuse-archive"
  case "$(uname -m)" in
    x86_64) arch=x86_64 ;;
    aarch64|arm64) arch=aarch64 ;;
    *) return 1 ;;
  esac
  if [[ ! -x "$bin" ]]; then
    mkdir -p "${bin%/*}"
    curl -sfL --max-time 120 -o "$bin.part" "https://raw.githubusercontent.com/WizzardSK/gameflix/main/bin/linux-$arch/fuse-archive" &&
      chmod +x "$bin.part" && mv "$bin.part" "$bin" || { rm -f "$bin.part"; return 1; }
  fi
  printf '%s' "$bin"
}

# An archive opened at $isodir (~/iso, or a kept unpack in the cache)
#
# .rar/.7z: a non-solid archive (each file compressed on its own) is mounted by fuse-archive -o lazycache
gameflix_open_archive() {
  local fa cache="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix" keep mode=""
  isodir=~/iso
  fusermount3 -uz ~/iso 2>/dev/null || fusermount -uz ~/iso 2>/dev/null || umount -l ~/iso 2>/dev/null
  mkdir -p ~/iso
  if [[ "$1" == *.rar || "$1" == *.7z ]]; then
    if command -v 7z >/dev/null; then
      if 7z l -slt -- "$1" 2>/dev/null | grep -q '^Solid = +'; then
        keep="$cache/unpacked/$(basename "$1")"
        if [[ ! -f "$keep.done" ]]; then
          echo "Unpacking $(basename "$1") once (solid archive) ..." >&2
          rm -rf "$keep" "$keep.part"; mkdir -p "$keep.part"
          if 7z x -y -bd -o"$keep.part" -- "$1" >/dev/null; then
            mv "$keep.part" "$keep" && touch "$keep.done"
          else
            rm -rf "$keep.part"
          fi
        fi
        if [[ -f "$keep.done" ]]; then
          # a lone top folder is skipped, as fuse-archive does
          isodir="$keep"
          [[ $(find "$keep" -mindepth 1 -maxdepth 1 | wc -l) == 1 && -d $(find "$keep" -mindepth 1 -maxdepth 1) ]] &&
            isodir=$(find "$keep" -mindepth 1 -maxdepth 1)
          return
        fi
      else
        mode="-o lazycache"
      fi
    fi
    # the cache of fuse-archive goes to disk, not to /tmp, which is often in RAM and too small for a Wii U title
    fa=$(gameflix_fuse_archive) && mkdir -p "$cache/tmp" &&
      TMPDIR="$cache/tmp" "$fa" $mode ${gameflix_notrim:+-o notrim} "$1" ~/iso && return
    command -v ratarmount >/dev/null && ratarmount "$1" ~/iso && return
  else
    command -v mount-zip >/dev/null && mount-zip "$1" ~/iso && return
    # a zip compresses each file on its own: lazycache unpacks only what is read
    fa=$(gameflix_fuse_archive) && mkdir -p "$cache/tmp" &&
      TMPDIR="$cache/tmp" "$fa" -o lazycache ${gameflix_notrim:+-o notrim} "$1" ~/iso && return
  fi
  # never into a mount point that failed to come off
  mountpoint -q ~/iso 2>/dev/null && { echo "$HOME/iso is still mounted" >&2; return 1; }
  echo "Unpacking $(basename "$1") (no mount-zip/fuse-archive/ratarmount) ..." >&2
  find ~/iso -mindepth 1 -delete
  if [[ "$1" == *.zip ]] && command -v unzip >/dev/null; then
    unzip -qo "$1" -d ~/iso
  elif command -v 7z >/dev/null; then
    7z x -y -bd -o"$HOME/iso" "$1" >/dev/null
  else
    bsdtar -xf "$1" -C ~/iso
  fi
}

if [[ -n "$ext" && "$1" != *.zip && "$1" != *.rar && "$1" != *.7z ]]; then
  rom="$1"   # not an archive after all (3DS .cci); the core takes it as it is
elif [ -n "$ext" ]; then
  # mount-zip reads zips only; .rar and .7z (Wii U NUS titles ship as .7z) go through fuse-archive or ratarmount, which handle both.
  gameflix_open_archive "$1"
  rom=$(gameflix_pick_image "$isodir" "$ext")
  # ScummVM detects the game in the folder of the file it is given: a file straight inside the game's folder, never one from a subfolder of it
  if [[ "$core" == scummvm_libretro* ]]; then
    rom=$(find "$isodir" -mindepth 1 -maxdepth 2 -type f -exec stat -c '%s	%n' {} + | awk -F'\t' '{print split($2, parts, "/") "\t" $0}' | sort -t$'\t' -k1,1n -k2,2nr | head -n 1 | cut -f3-)
  fi
elif [[ "$1" == *.rar || "$1" == *.7z ]]; then
  gameflix_open_archive "$1"
  # A title of many files (Wii U NUS) is started from its folder; a single image (a No-Intro DS .7z) is handed over itself.
  rom="$isodir"
  [[ $(find "$isodir" -type f | head -n 2 | wc -l) == 1 ]] && rom=$(find "$isodir" -type f)
else
  rom="$1"
fi

# Atari VCS (2021) store packages.
gameflix_atarivcs() {
  local pkg="$1" game="$1/game" root ini dir launcher exe zip
  if [[ -d "$game" ]]; then
    root="$game"   # unpacked by an earlier launcher, the zip deleted
  else
    zip=$(find "$pkg" -maxdepth 1 -type f -name '*.zip' | head -n 1)
    [[ -n "$zip" ]] || { echo "No package in $pkg" >&2; exit 1; }
    if command -v mount-zip >/dev/null || gameflix_fuse_archive >/dev/null; then
      # mounted read-only into ~/iso, the zip kept as downloaded
      gameflix_open_archive "$zip" || exit 1
      root="$isodir"
    else
      # no mount tool: unpacked once beside it (gameflix_open_archive would unpack a 5 GB package again at every start)
      echo "Unpacking $(basename "$pkg") ..." >&2
      mkdir -p "$game.part"
      unzip -qo "$zip" -x '__MACOSX/*' -d "$game.part" || { rm -rf "$game.part"; echo "Could not unpack $zip" >&2; exit 1; }
      mv "$game.part" "$game"
      rm -f "$zip"   # unpacked, the zip is only a second copy (ATARI 50 is 5 GB)
      root="$game"
    fi
  fi
  # the shallowest one; by depth without -printf, which busybox find lacks
  ini=$(find "$root" -name bundle.ini -not -path '*/__MACOSX/*' | awk -F/ '{print NF "\t" $0}' | sort -n | head -n 1 | cut -f2-)
  [[ -n "$ini" ]] || { echo "No bundle.ini in $(basename "$pkg")" >&2; exit 1; }
  dir=$(dirname "$ini")
  launcher=$(sed -n 's/^Launcher=//p' "$ini" | tr -d '\r' | head -n 1)
  exe=$(sed -n 's/^Exec=//p' "$ini" | tr -d '\r' | head -n 1)
  case "$launcher" in
    stella)    core="stella_libretro";    rom="$dir/$exe"; return 0 ;;
    prosystem) core="prosystem_libretro"; rom="$dir/$exe"; return 0 ;;
    dosbox)
      # The conf mounts folders relative to the package (mount C C) and in the case of a Mac or Windows file system, where the folder is "c".
      local conf="$pkg/gameflix-dosbox.conf" line d real ov="" letter
      core="dosbox_pure_libretro"
      : > "$conf"
      while IFS= read -r line || [[ -n "$line" ]]; do
        line="${line%$'\r'}"
        letter=""
        if [[ "$line" =~ ^([[:space:]]*mount[[:space:]]+([A-Za-z])[[:space:]]+)([^[:space:]\"/][^[:space:]]*)(.*)$ ]]; then
          d="${BASH_REMATCH[3]//\\//}"
          real=$(find "$dir" -maxdepth 1 -iname "$d" | head -n 1)
          if [[ -n "$real" ]]; then
            line="${BASH_REMATCH[1]}\"$real\"${BASH_REMATCH[4]}"
            [[ "$root" != "$game" ]] && letter="${BASH_REMATCH[2]}"
          fi
        fi
        printf '%s\n' "$line" >> "$conf"
        if [[ -n "$letter" ]]; then
          ov="$pkg/gameflix-overlay"; mkdir -p "$ov"
          printf 'mount -t overlay %s "%s"\n' "$letter" "$ov" >> "$conf"
          core="dosbox_libretro"
        fi
      done < "$dir/$exe"
      rom="$conf"; return 0 ;;
    chrome)
      echo "$(basename "$pkg") is a web app: $exe" >&2
      xdg-open "$exe" 2>/dev/null
      exit 0 ;;
    "")
      # A native Linux game: the atarivcs core runs it (box64 or FEX on aarch64) and gives it RetroArch's pads, sound and picture
      core="atarivcs_libretro"; rom="$ini"; return 0 ;;
    *) echo "$(basename "$pkg") runs in \"$launcher\", which gameflix does not know" >&2; exit 1 ;;
  esac
}
[[ "$core" == atarivcs ]] && gameflix_atarivcs "$1"

# Atari Falcon Archive: a game is a folder of the zip; its files (falcon_files.tsv on the site: entry, program, files |-separated) become drive C of hatariB, run by an .m3u's #AUTO on a Falcon with EmuTOS
gameflix_falcon() {
  local dir="$1" key cache="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix" lst line prog f name fl
  key="${src%/}"; key="${key##*/}/${dir#$HOME/share/roms/*/*/}"
  lst="$cache/falcon_files.tsv"; mkdir -p "$cache"
  if [[ ! -s "$lst" || -n "$(find "$lst" -mtime +7 2>/dev/null)" ]]; then
    curl -sfL --max-time 60 -o "$lst.tmp" "https://wizzardsk.github.io/falcon_files.tsv" && mv "$lst.tmp" "$lst"
    rm -f "$lst.tmp"
  fi
  line=$(awk -F'\t' -v k="$key" '$1 == k { print; exit }' "$lst" 2>/dev/null)
  [[ -n "$line" ]] || { echo "$key is not in falcon_files.tsv" >&2; exit 1; }
  prog=$(cut -f2 <<< "$line")
  if [[ ! -e "$dir/C.gem" ]]; then
    IFS='|' read -ra fl <<< "$(cut -f3 <<< "$line")"
    for f in "${fl[@]}"; do
      [[ -s "$dir/C/$f" ]] && continue
      mkdir -p "$(dirname "$dir/C/$f")"
      echo "Fetching ${key##*/}/$f ..." >&2
      curl -sfL --retry 3 -o "$dir/C/$f" "${src}$(gameflix_falcon_enc "${key#*/}/$f")" || { rm -f "$dir/C/$f"; echo "Download failed: $f" >&2; exit 1; }
    done
    : > "$dir/C.gem"
  fi
  name="${key##*/}"; gem="C.gem"
  [[ "$prog" == */* ]] && { gem="C/${prog%/*}.gem"; : > "$dir/$gem"; }
  printf '#EXTM3U\n#AUTO:C:\\%s\n%s\n' "${prog##*/}" "$gem" > "$dir/$name.m3u"
  rom="$dir/$name.m3u"
}
gameflix_falcon_enc() { local LC_ALL=C s="$1" i c e=""; for ((i=0;i<${#s};i++)); do c="${s:i:1}"; case "$c" in [/a-zA-Z0-9._~-]) e+="$c";; *) printf -v c '%d' "'$c"; printf -v c '%%%02X' $((c & 255)); e+="$c";; esac; done; printf '%s' "$e"; }
[[ "$src" == *atari-falcon_202301* || "$src" == */atari-tt/* ]] && gameflix_falcon "$1"

# Sega Lindbergh (linuxloader_libretro).
gameflix_lindbergh_elf() {
  local f name head b size max=-1 best=""
  while IFS= read -r -d '' f; do
    name="${f##*/}"; name="${name,,}"
    case "${f,,}" in */lib/*|*/lib32/*|*/lost+found/*) continue ;; esac
    case "$name" in *.so|*.so.*|*.ko|*test*) continue ;; esac
    # the ELF magic, 32-bit (EI_CLASS 1), an executable (e_type 2)
    head=$(od -An -tu1 -N17 -v "$f" 2>/dev/null | tr -s ' \n' ' ')
    read -ra b <<< "$head"
    [[ "${b[0]} ${b[1]} ${b[2]} ${b[3]} ${b[4]} ${b[16]}" == "127 69 76 70 1 2" ]] || continue
    [[ -x "$f" ]] || chmod u+x "$f" 2>/dev/null   # on the overlay a chmod copies the file up
    size=$(stat -c %s "$f")
    (( size > max )) && { max=$size; best="$f"; }
  done < <(find "$1" -type f -size +100k -print0)
  printf '%s' "$best"
}

# fuse-overlayfs: the installed one, else the static build of its release, downloaded once into the cache
gameflix_fuse_overlayfs() {
  command -v fuse-overlayfs && return
  local arch bin="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix/bin/fuse-overlayfs"
  case "$(uname -m)" in
    x86_64) arch=x86_64 ;;
    aarch64|arm64) arch=aarch64 ;;
    *) return 1 ;;
  esac
  if [[ ! -x "$bin" ]]; then
    mkdir -p "${bin%/*}"
    curl -sfL --max-time 120 -o "$bin.part" "https://github.com/containers/fuse-overlayfs/releases/download/v1.18/fuse-overlayfs-$arch" &&
      chmod +x "$bin.part" && mv "$bin.part" "$bin" || { rm -f "$bin.part"; return 1; }
  fi
  printf '%s' "$bin"
}

gameflix_lindbergh() {
  local zip="$1" game="${1%.zip}" root ofs merged="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix/lindbergh"
  # an earlier launcher's unpack: the dump itself beside the (deleted) zip
  if [[ -n $(find "$game" -mindepth 1 -maxdepth 1 ! -name 'gameflix-upper' ! -name 'gameflix-work' 2>/dev/null | head -n 1) ]]; then
    root="$game"
  else
    fusermount3 -uz "$merged" 2>/dev/null || fusermount -uz "$merged" 2>/dev/null
    if ofs=$(gameflix_fuse_overlayfs) && { command -v mount-zip >/dev/null || gameflix_fuse_archive >/dev/null; } &&
       gameflix_open_archive "$zip" && mountpoint -q "$isodir" &&
       mkdir -p "$game/gameflix-upper" "$game/gameflix-work" "$merged" &&
       "$ofs" -o "lowerdir=$isodir,upperdir=$game/gameflix-upper,workdir=$game/gameflix-work" "$merged"; then
      root="$merged"
    else
      [[ -e "$zip" ]] || { echo "$zip is gone and $game holds no game" >&2; exit 1; }
      echo "Unpacking $(basename "$zip") (no FUSE mount) ..." >&2
      rm -rf "$game" "$game.part"; mkdir -p "$game.part"
      unzip -qo "$zip" -d "$game.part" || { rm -rf "$game.part"; echo "Could not unpack $zip" >&2; exit 1; }
      mv "$game.part" "$game"
      rm -f "$zip"   # unpacked, the zip is only a second copy (up to 6 GB)
      root="$game"
    fi
  fi
  rom=$(gameflix_lindbergh_elf "$root")
  [[ -n "$rom" ]] || { echo "No Lindbergh game program found in $(basename "$game")" >&2; exit 1; }
  echo "Lindbergh program: ${rom#$root/}" >&2
}
[[ "$core" == linuxloader_libretro && "$1" == *.zip ]] && gameflix_lindbergh "$1"

# Windows 3.x games from eXoWin3x, in the DOSBox-X core (dosbox_libretro).
gameflix_exowin3x_path() {
  local p="${1//\\//}" out="$2" part real
  p="${p#/}"
  local IFS=/
  for part in $p; do
    [[ -z "$part" ]] && continue
    real=$(find "$out" -mindepth 1 -maxdepth 1 -iname "$part" 2>/dev/null | head -n 1)
    out="${real:-$out/$part}"
  done
  printf '%s' "$out"
}

gameflix_exowin3x_enc() {
  local LC_ALL=C s="$1" i c e=""
  for ((i=0;i<${#s};i++)); do
    c="${s:i:1}"
    case "$c" in [a-zA-Z0-9._~-]) e+="$c" ;; *) printf -v c '%d' "'$c"; printf -v c '%%%02X' $((c & 255)); e+="$c" ;; esac
  done
  printf '%s' "$e"
}

# eXoAppleIIGS (apple2gs, list eXo): a zip holds the game's folder with its disk images. eXo starts most games in GSplus
gameflix_exoiigs_file() {   # the file named $2 (no case) in $1
  local f want
  want=$(printf '%s' "$2" | tr '[:upper:]' '[:lower:]')
  for f in "$1"/*; do
    [[ "$(printf '%s' "${f##*/}" | tr '[:upper:]' '[:lower:]')" == "$want" ]] && { printf '%s' "$f"; return 0; }
  done
  return 1
}
gameflix_exoiigs() {
  local zip="$1" game="${1%.zip}" top name meta cfg key val f hard=() flop=() i
  # unpacked once beside the zip (kept, so it is not fetched again); the game writes to the unpacked disks
  if [[ -z $(find "$game" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | head -n 1) ]]; then
    mkdir -p "$game"
    unzip -qo "$zip" -d "$game" || { echo "Could not unpack $zip" >&2; exit 1; }
  fi
  top=$(find "$game" -mindepth 1 -maxdepth 1 -type d | head -n 1)
  [[ -n "$top" ]] || { echo "No game folder in $zip" >&2; exit 1; }
  name="${top##*/}"
  meta="https://archive.org/download/eXoAppleIIGS/Content/%21AppleIIGSmetadata.zip/eXo%2FeXoAppleIIGS%2F%21appleiigs%2F$(gameflix_exowin3x_enc "$name")"
  cfg="$game/gameflix-exo.txt"
  if [[ ! -s "$cfg" ]]; then
    echo "Fetching the disk setup of $name ..." >&2
    for f in exception.bat config.txt config1.txt; do
      if curl -sfL --retry 3 -o "$cfg.part" "$meta%2F$f" && grep -qiE '^(SET DISK1=|s[5-7]d[1-4] *=)' "$cfg.part"; then
        mv -f "$cfg.part" "$cfg"; break
      fi
    done
    rm -f "$cfg.part"
    [[ -s "$cfg" ]] || { echo "No disk setup for $name in the eXo metadata" >&2; exit 1; }
  fi
  hard=(); flop=("" "" "" "")   # flop[0..3] = -flop1..-flop4
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    if [[ "$line" =~ ^[Ss][Ee][Tt][[:space:]]+DISK([1-3])=(.+)$ ]]; then
      key="${BASH_REMATCH[1]}"; val="${BASH_REMATCH[2]}"
      f=$(gameflix_exoiigs_file "$top" "$val") || continue
      if [[ $key == 3 ]]; then flop[2]="$f"; else hard[key-1]="$f"; fi
    elif [[ "$line" =~ ^s([5-7])d([1-4])[[:space:]]*=[[:space:]]*(.+)$ ]]; then
      key="${BASH_REMATCH[1]}"; i="${BASH_REMATCH[2]}"; val="${BASH_REMATCH[3]}"
      val="${val%\"}"; val="${val#\"}"; val="${val##*[\\/]}"
      f=$(gameflix_exoiigs_file "$top" "$val") || continue
      case "$key" in
        7) (( i <= 2 )) && hard[i-1]="$f" ;;
        5) (( i <= 2 )) && flop[i+1]="$f" ;;
        6) (( i <= 2 )) && flop[i-1]="$f" ;;
      esac
    fi
  done < "$cfg"
  exo_mame_args="apple2gs -ramsize 8M -gameio joy"
  if (( ${#hard[@]} )); then
    exo_mame_args+=" -sl7 cffa2"
    for i in 0 1; do
      f="${hard[i]}"; [[ -n "$f" ]] || continue
      if [[ "${f,,}" == *.po ]]; then
        ln -sf "${f##*/}" "${f%.*}.hdv"; f="${f%.*}.hdv"
      fi
      exo_mame_args+=" -hard$((i + 1)) $(printf '%q' "$f")"
    done
  fi
  for i in 0 1 2 3; do
    [[ -n "${flop[i]}" ]] && exo_mame_args+=" -flop$((i + 1)) $(printf '%q' "${flop[i]}")"
  done
  [[ "$exo_mame_args" == *-hard1* || "$exo_mame_args" == *-flop* ]] || { echo "No disk of $name found in $top" >&2; exit 1; }
  exo_cfg="$cfg"; exo_top="$top"
}

# A game eXo starts in GSplus runs in the GSplus core (gsplus_libretro, from its fork's release), which reads the GSplus config.txt itself
gameflix_exoiigs_setzip() {   # where gameflix_fetch_mame_bios left set $1
  local d
  for d in "$HOME/share/bios" "$sysdir/mame/bios" "$sysdir/mame/roms"; do
    [[ -s "$d/$1.zip" ]] && { printf '%s' "$d/$1.zip"; return 0; }
  done
  return 1
}
gameflix_exoiigs_gsplus() {
  local gs="$sysdir/gsplus" t z
  gameflix_exoiigs "$1"
  grep -qiE '^SET DISK1=' "$exo_cfg" && return 0
  # named after the game: the core keeps its settings in saves/gsplus/<name>
  tr -d '\r' < "$exo_cfg" > "$exo_top/${exo_top##*/}.kegs" || exit 1
  mkdir -p "$gs"
  if [[ ! -s "$gs/ROM.03" ]]; then
    gameflix_fetch_mame_bios apple2gs
    t=$(mktemp -d)
    if z=$(gameflix_exoiigs_setzip apple2gs) && unzip -qo "$z" 341-0728 341-0748 -d "$t"; then
      { cat "$t/341-0728"; tail -c 65536 "$t/341-0748"; head -c 65536 "$t/341-0748"; } > "$gs/ROM.03.part" &&
        mv "$gs/ROM.03.part" "$gs/ROM.03"
    fi
    rm -rf "$t"
  fi
  if [[ ! -s "$gs/ROM.01" ]]; then
    gameflix_fetch_mame_bios apple2gsr1
    z=$(gameflix_exoiigs_setzip apple2gsr1) &&
      unzip -p "$z" 342-0077-b > "$gs/ROM.01.part" 2>/dev/null && [[ -s "$gs/ROM.01.part" ]] &&
      mv "$gs/ROM.01.part" "$gs/ROM.01"
    rm -f "$gs/ROM.01.part"
  fi
  [[ -s "$gs/ROM.03" || -s "$gs/ROM.01" ]] || { echo "No Apple IIgs ROM for GSplus in $gs" >&2; exit 1; }
  core="gsplus_libretro"; rom="$exo_top/${exo_top##*/}.kegs"
}

gameflix_exowin3x() {
  local zip="$1" game="${1%.zip}" top conf line pre path post root real ov
  root="$game"   # an earlier launcher's unpacked folder: <game>/<top>/WINDOWS
  if [[ -z $(find "$game" -mindepth 1 -maxdepth 1 -type d ! -name gameflix-overlay 2>/dev/null | head -n 1) ]]; then
    # the zip's one folder is the game's eXo name: fuse-archive must keep it (Microsoft Encarta '95's MSEncart was trimmed away, leaving Apps)
    gameflix_notrim=1 gameflix_open_archive "$zip" || exit 1
    root="$isodir"
    mkdir -p "$game"
  fi
  top=$(find "$root" -mindepth 1 -maxdepth 1 -type d | head -n 1)
  [[ -n "$top" ]] || { echo "No game folder in $zip" >&2; exit 1; }
  conf="$game/gameflix-dosbox.conf"
  if [[ ! -s "$conf" ]]; then
    echo "Fetching dosbox.conf of ${top##*/} ..." >&2
    curl -sfL --retry 3 -o "$conf.orig" "https://archive.org/download/exowin3x_202107/Content/%21Win3Xmetadata.zip/eXo/eXoWin3x/%21win3x/$(gameflix_exowin3x_enc "${top##*/}")/dosbox.conf" ||
      { rm -f "$conf.orig"; echo "No dosbox.conf for ${top##*/}" >&2; exit 1; }
    : > "$conf.part"
    while IFS= read -r line || [[ -n "$line" ]]; do
      line="${line%$'\r'}"
      # every .\eXoWin3x\... path, quoted or not
      while [[ "$line" =~ ^(.*)\.\\[eE][xX][oO][wW][iI][nN]3[xX]\\(.*)$ ]]; do
        pre="${BASH_REMATCH[1]}"; path="${BASH_REMATCH[2]}"; post=""
        if [[ "$pre" == *\" ]]; then
          pre="${pre%\"}"
          [[ "$path" == *\"* ]] && post="${path#*\"}"
          path="${path%%\"*}"
        elif [[ "$path" == *" "* ]]; then
          post=" ${path#* }"; path="${path%% *}"
        fi
        real=$(gameflix_exowin3x_path "$path" "$root")
        line="$pre\"$real\"$post"
        ov=""
        if [[ "$root" != "$game" && "$real" == "$root"/* ]]; then
          # C: from the read-only mount: an overlay takes the writes
          if [[ "${line,,}" =~ ^[[:space:]]*@?mount[[:space:]]+c[[:space:]] ]]; then
            ov="$game/gameflix-overlay"
          # C: as a disk image: a copy beside the zip, written to
          elif [[ "${line,,}" =~ ^[[:space:]]*@?imgmount[[:space:]]+c[[:space:]] && -f "$real" ]]; then
            [[ -s "$game/${real##*/}" ]] || cp "$real" "$game/${real##*/}" ||
              { echo "Could not copy ${real##*/}" >&2; exit 1; }
            line="$pre\"$game/${real##*/}\"$post"
          fi
        fi
      done
      printf '%s\n' "$line" >> "$conf.part"
      [[ -n "$ov" ]] && { mkdir -p "$ov"; printf 'mount -t overlay c "%s"\n' "$ov" >> "$conf.part"; }
    done < "$conf.orig"
    mv "$conf.part" "$conf"; rm -f "$conf.orig"
  fi
  grep -qF "\"$game/gameflix-overlay\"" "$conf" && mkdir -p "$game/gameflix-overlay"
  core="dosbox_libretro"; rom="$conf"
}
[[ "$src" == *exowin3x* && "$1" == *.zip ]] && gameflix_exowin3x "$1"

# Windows 95/98 games from eXoWin9x, in the DOSBox-X core (dosbox_libretro; DOSBox Pure has no differencing VHDs).
gameflix_exowin9x_le32() {
  printf '\\x%02x\\x%02x\\x%02x\\x%02x' $(( $1 & 255 )) $(( ($1 >> 8) & 255 )) $(( ($1 >> 16) & 255 )) $(( ($1 >> 24) & 255 ))
}

gameflix_exowin9x_base() {
  local f="$1" name="${1##*/}" from to crc size
  [[ -s "$f" ]] && return 0
  case "${name,,}" in
    w98-c.vhd)        from=1640769394 to=1782090774 crc=5877c6df size=396591616 ;;
    w98-c-net.vhd)    from=1353870470 to=1497314868 crc=c00eab56 size=394493952 ;;
    w98-c-net2.vhd)   from=1497314941 to=1640769326 crc=0d5c34de size=392396288 ;;
    win95dx8.vhd)     from=1782090845 to=1932357669 crc=ef585192 size=264308224 ;;
    win98chinese.vhd) from=1932357744 to=2048314995 crc=00b25022 size=273129984 ;;
    win98jap.vhd)     from=2048315066 to=2231365705 crc=f6efa920 size=469918720 ;;
    *) echo "Unknown eXoWin9x base disk $name" >&2; return 1 ;;
  esac
  echo "Fetching the Windows base disk $name ($((size / 1048576)) MB) ..." >&2
  mkdir -p "${f%/*}"
  { printf '\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\xff'
    curl -sfL --retry 3 -r "$from-$to" "https://archive.org/download/exowin9x-full/eXoWin9x/eXo/util/utilWin9x.zip" || return 1
    printf "$(gameflix_exowin9x_le32 $((16#$crc)))$(gameflix_exowin9x_le32 $size)"
  } | gzip -dc > "$f.part" && [[ $(stat -c %s "$f.part") == "$size" ]] ||
    { rm -f "$f.part"; echo "Could not fetch the base disk $name" >&2; return 1; }
  mv "$f.part" "$f"
}

gameflix_exowin9x() {
  local zip="$1" game="${1%.zip}" year top conf line pre path post rel real base root child
  year="${game%/*}"; year="${year##*/}"
  [[ "$year" =~ ([0-9]{4})$ ]] && year="${BASH_REMATCH[1]}"   # the list's folder: "eXoWin9x 1994"
  base="$sysdir/eXoWin9x"
  conf="$game/gameflix-dosbox.conf"
  root="$game"   # an earlier launcher's unpacked folder: <game>/<top>/<game>.vhd
  if [[ -z $(find "$game" -mindepth 2 -maxdepth 2 -iname '*.vhd' 2>/dev/null | head -n 1) ]]; then
    gameflix_notrim=1 gameflix_open_archive "$zip" || exit 1   # keep its folder
    root="$isodir"
    mkdir -p "$game"
  fi
  top=$(find "$root" -mindepth 1 -maxdepth 1 -type d | head -n 1)
  [[ -n "$top" ]] || { echo "No game folder in $zip" >&2; exit 1; }
  if [[ ! -s "$conf" ]]; then
    echo "Fetching Play.conf of ${top##*/} ..." >&2
    curl -sfL --retry 3 -o "$conf.orig" "https://archive.org/download/exowin9x-full/eXoWin9x/Content/%21Win9Xmetadata.zip/eXo/eXoWin9x/%21win9x/$year/$(gameflix_exowin3x_enc "${top##*/}")/Play.conf" ||
      { rm -f "$conf.orig"; echo "${top##*/} has no Play.conf: it runs in 86Box or PCBox, not DOSBox-X" >&2; exit 1; }
    : > "$conf.part"
    while IFS= read -r line || [[ -n "$line" ]]; do
      line="${line%$'\r'}"
      # every .\eXoWin9x\... and .\emulators\... path, quoted or not
      while [[ "$line" =~ ^(.*)\.\\([eE][xX][oO][wW][iI][nN]9[xX]|[eE][mM][uU][lL][aA][tT][oO][rR][sS])\\(.*)$ ]]; do
        pre="${BASH_REMATCH[1]}"; rel="${BASH_REMATCH[2]}"; path="${BASH_REMATCH[3]}"; post=""
        if [[ "$pre" == *\" ]]; then
          pre="${pre%\"}"
          [[ "$path" == *\"* ]] && post="${path#*\"}"
          path="${path%%\"*}"
        elif [[ "$path" == *" "* ]]; then
          post=" ${path#* }"; path="${path%% *}"
        fi
        path="${path%"${path##*[![:space:]]}"}"
        if [[ "${rel,,}" == emulators ]]; then
          real="$base/emulators/${path//\\//}"
          [[ "${real,,}" == */parent/*.vhd ]] && { gameflix_exowin9x_base "$real" || exit 1; }
        else
          real=$(gameflix_exowin3x_path "${path#*\\}" "$root")   # past the year
        fi
        line="$pre\"$real\"$post"
        # the game's disk in the read-only mount: a differencing disk beside the zip on it
        if [[ "$root" != "$game" && "${line,,}" =~ ^[[:space:]]*imgmount[[:space:]] && "${real,,}" == *.vhd && "$real" == "$root"/* ]]; then
          child="$game/${real##*/}"
          printf 'vhdmake -l "%s" "%s"\n' "$real" "$child" >> "$conf.part"
          line="$pre\"$child\"$post"
        fi
      done
      printf '%s\n' "$line" >> "$conf.part"
    done < "$conf.orig"
    mv "$conf.part" "$conf"; rm -f "$conf.orig"
  fi
  # a later start of the game: the base disk may have been removed since
  grep -io '"[^"]*/parent/[^"]*\.vhd"' "$conf" | tr -d '"' | while IFS= read -r line; do gameflix_exowin9x_base "$line" || exit 1; done || exit 1
  core="dosbox_libretro"; rom="$conf"
}
[[ "$src" == *exowin9x* && "$1" == *.zip ]] && gameflix_exowin9x "$1"
[[ "$core" == *-gameflix_exoiigs* && "$1" == *.zip ]] && gameflix_exoiigs_gsplus "$1"

# RetroArch itself: the one on PATH, else the flatpak
ra_home="${XDG_DATA_HOME:-$HOME/.local/share}/gameflix/retroarch"
gameflix_7z() {   # a 7-Zip for the buildbot's .7z; 7-Zip's static 7zz if none
  local t a
  for t in 7z 7zz 7za; do command -v "$t" >/dev/null && { echo "$t"; return 0; }; done
  t="$ra_home/7zz"
  if [[ ! -x "$t" ]]; then
    case "$(uname -m)" in x86_64) a=x64 ;; aarch64|arm64) a=arm64 ;; *) return 1 ;; esac
    mkdir -p "$ra_home" &&
      curl -sfL --max-time 300 "https://www.7-zip.org/a/7z2600-linux-$a.tar.xz" | tar -xJ -C "$ra_home" 7zz 2>/dev/null &&
      chmod 755 "$t" || return 1
  fi
  echo "$t"
}
gameflix_ra_bin() {   # the program in an unpacked nightly
  if [[ -x "$1/AppRun" ]]; then echo "$1/AppRun"; else echo "$1/retroarch"; fi
}
gameflix_retroarch_nightly() {
  local barch url stamp z tmp new bin sz code
  case "$(uname -m)" in x86_64) barch=x86_64 ;; aarch64|arm64) barch=aarch64 ;; *) return 1 ;; esac
  url="https://buildbot.libretro.com/nightly/linux/$barch/RetroArch.7z"
  stamp="$ra_home/RetroArch.7z.date"
  if [[ -d "$ra_home/current" ]]; then
    [[ -e "$ra_home/checked" && -z "$(find "$ra_home/checked" -mmin +1440 2>/dev/null)" ]] && return 0
    touch "$ra_home/checked"
    # not under a running RetroArch (one instance at a time)
    pgrep -f "$ra_home/current/" >/dev/null && return 0
  fi
  mkdir -p "$ra_home" || return 1
  z="$ra_home/RetroArch.7z.part"
  [[ -d "$ra_home/current" ]] || echo "Downloading RetroArch (nightly) from the libretro buildbot ..." >&2
  local since=()
  [[ -e "$stamp" && -d "$ra_home/current" ]] && since=(-z "$stamp")
  code=$(curl -sL --max-time 1800 -R "${since[@]}" -o "$z" -w '%{http_code}' "$url")
  if [[ "$code" != 200 ]]; then
    rm -f "$z"
    [[ "$code" == 304 ]] && return 0
    [[ -d "$ra_home/current" ]] && return 0
    echo "Could not download RetroArch from $url (HTTP $code)" >&2
    return 1
  fi
  [[ -d "$ra_home/current" ]] && echo "Updating RetroArch (nightly) from the libretro buildbot ..." >&2
  sz=$(gameflix_7z) || { rm -f "$z"; echo "No 7-Zip to unpack RetroArch with" >&2; return 1; }
  tmp=$(mktemp -d "$ra_home/unpack.XXXXXX")
  new="$ra_home/new"; rm -rf "$new"
  if ! "$sz" x -y -bd -o"$tmp" "$z" >/dev/null; then
    rm -rf "$tmp" "$z"; echo "Could not unpack $url" >&2; return 1
  fi
  if [[ -e "$tmp/RetroArch-Linux-x86_64/RetroArch-Linux-x86_64.AppImage" ]]; then
    ( cd "$tmp" && chmod +x RetroArch-Linux-x86_64/RetroArch-Linux-x86_64.AppImage &&
      ./RetroArch-Linux-x86_64/RetroArch-Linux-x86_64.AppImage --appimage-extract >/dev/null ) &&
      mv "$tmp/squashfs-root" "$new"
    # the assets, filters, shaders etc. it ships for its config folder, where this RetroArch looks for them; what is there already stays
    if [[ -d "$tmp/RetroArch-Linux-x86_64/RetroArch-Linux-x86_64.AppImage.home/.config/retroarch" ]]; then
      mkdir -p "$HOME/.config/retroarch" &&
        cp -rn "$tmp/RetroArch-Linux-x86_64/RetroArch-Linux-x86_64.AppImage.home/.config/retroarch/." "$HOME/.config/retroarch/" 2>/dev/null
    fi
  elif [[ -f "$tmp/retroarch" ]]; then
    mkdir -p "$new" && mv "$tmp/retroarch" "$new/retroarch" && chmod 755 "$new/retroarch"
  fi
  rm -rf "$tmp"
  bin=$(gameflix_ra_bin "$new")
  # it has to run here before it replaces the copy that does
  if [[ ! -x "$bin" ]] || ! "$bin" --version >/dev/null 2>&1; then
    echo "The buildbot's RetroArch does not start on this system:" >&2
    [[ -x "$bin" ]] && ldd "$bin" 2>/dev/null | grep 'not found' >&2
    rm -rf "$new" "$z"
    [[ -d "$ra_home/current" ]] && return 0
    echo "Install RetroArch with your package manager (or its flatpak) instead." >&2
    return 1
  fi
  rm -rf "$ra_home/current" && mv "$new" "$ra_home/current"
  touch -r "$z" "$stamp"; rm -f "$z"
  touch "$ra_home/checked"
}
gameflix_retroarch() {   # sets ra_cmd
  if command -v retroarch >/dev/null; then
    ra_cmd=(retroarch)
  elif command -v flatpak >/dev/null && flatpak info org.libretro.RetroArch >/dev/null 2>&1; then
    ra_cmd=(flatpak run org.libretro.RetroArch)
  elif gameflix_retroarch_nightly; then
    ra_cmd=("$(gameflix_ra_bin "$ra_home/current")")
  else
    echo "RetroArch is not installed and the libretro buildbot's could not be set up; install RetroArch." >&2
    exit 1
  fi
}

# Ensure the libretro core exists locally: look in the native and flatpak cores directories
if [[ "$core" == *libretro* ]]; then
  gameflix_retroarch
  corebin="${core%% *}"
  # Flatpak cores dir first: on flatpak-RetroArch machines a same-named core in ~/.config may be built against the wrong libc for the sandbox.
  coredirs=()
  [[ -d "$HOME/.var/app/org.libretro.RetroArch/config/retroarch/cores" ]] && coredirs+=("$HOME/.var/app/org.libretro.RetroArch/config/retroarch/cores")
  coredirs+=("$HOME/.config/retroarch/cores")
  case "$(uname -m)" in
    x86_64) barch="x86_64";;
    aarch64|arm64) barch="aarch64";;
    armv7l|armv6l) barch="armhf";;
    *) barch="";;
  esac
  # Cores the buildbot did not build come from the releases of their forks.
  corerel=""
  case "$corebin" in
    flashem_libretro) corerel="https://github.com/WizzardSK/flashem-libretro/releases/latest/download" ;;
    eka2l1_libretro) corerel="https://github.com/WizzardSK/eka2l1-libretro/releases/latest/download" ;;
    csp_libretro) corerel="https://github.com/WizzardSK/csp-libretro/releases/latest/download" ;;
    atarivcs_libretro) corerel="https://github.com/WizzardSK/atarivcs-libretro/releases/download/libretro-latest" ;;
    gsplus_libretro) corerel="https://github.com/WizzardSK/gsplus-libretro/releases/download/libretro-latest" ;;
    livadix_libretro) corerel="https://github.com/WizzardSK/livadix-libretro/releases/download/libretro-latest" ;;
    portux_libretro) corerel="https://github.com/WizzardSK/portux-libretro/releases/download/libretro-latest" ;;
    oricutron_libretro) corerel="https://github.com/WizzardSK/oricutron-libretro/releases/download/libretro-latest" ;;
    # DOSBox-X: on the buildbot since libretro/dosbox-libretro#158, the fork's release only where the buildbot has no build of it (armhf)
    dosbox_libretro) corerel="https://github.com/WizzardSK/dosboxx-libretro/releases/download/libretro-latest" ;;
  esac
  bbzip="https://buildbot.libretro.com/nightly/linux/${barch}/latest/${corebin}.so.zip"
  gameflix_on_buildbot() { [[ -n "$barch" ]] && curl -sfI --max-time 30 "$bbzip" >/dev/null; }
  corepath=""
  for d in "${coredirs[@]}"; do
    [[ -e "$d/$corebin.so" ]] || continue
    if gameflix_core_arch_ok "$d/$corebin.so"; then corepath="$d/$corebin.so"; break; fi
    echo "Core $d/$corebin.so is not a build for $(uname -m); ignoring it" >&2
  done
  # A fork's core is not in RetroArch's Online Updater either, so nothing else would ever replace the copy fetched the first time
  if [[ -n "$corepath" && -n "$corerel" && -n "$barch" ]]; then
    stamp="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix/corecheck-$corebin"
    if [[ ! -e "$stamp" || -n "$(find "$stamp" -mmin +1440 2>/dev/null)" ]]; then
      mkdir -p "${stamp%/*}" && touch "$stamp"
      tmpz=$(mktemp)
      if gameflix_on_buildbot; then
        # The buildbot's build, when it is newer than the copy here (a fork's copy is replaced by it the first time)
        bbdir=$(mktemp -d)
        if [[ $(curl -sL --max-time 600 -z "$corepath" -o "$tmpz" -w '%{http_code}' "$bbzip") == 200 ]] &&
           unzip -oq "$tmpz" -d "$bbdir" && gameflix_core_arch_ok "$bbdir/$corebin.so" &&
           cp "$bbdir/$corebin.so" "$corepath" && chmod 755 "$corepath"; then
          echo "Updated core $corebin from the libretro buildbot" >&2
        fi
        rm -rf "$bbdir"
      elif [[ $(curl -sL --max-time 600 -z "$corepath" -o "$tmpz" -w '%{http_code}' "$corerel/${corebin}_linux-${barch}.so") == 200 ]] &&
         [[ -s "$tmpz" ]] && gameflix_core_arch_ok "$tmpz" && cp "$tmpz" "$corepath" && chmod 755 "$corepath"; then
        echo "Updated core $corebin from $corerel" >&2
        curl -sfL --max-time 60 "$corerel/$corebin.info" -o "$tmpz" && cp "$tmpz" "${corepath%.so}.info" && chmod 644 "${corepath%.so}.info"
      fi
      rm -f "$tmpz"
    fi
  fi
  if [[ -z "$corepath" ]]; then
    if [[ -n "$barch" ]]; then
      echo "Fetching core $corebin ($barch) from the libretro buildbot ..." >&2
      dl="${coredirs[0]}"
      mkdir -p "$dl"
      tmpz=$(mktemp)
      if [[ -n "$corerel" ]] && ! gameflix_on_buildbot; then
        echo "Fetching core $corebin ($barch) from $corerel ..." >&2
        if curl -sfL --max-time 600 "$corerel/${corebin}_linux-${barch}.so" -o "$tmpz" &&
           cp "$tmpz" "$dl/$corebin.so" && chmod 755 "$dl/$corebin.so"; then
          curl -sfL --max-time 60 "$corerel/$corebin.info" -o "$dl/$corebin.info" || rm -f "$dl/$corebin.info"
          if gameflix_core_arch_ok "$dl/$corebin.so"; then corepath="$dl/$corebin.so"; else rm -f "$dl/$corebin.so"; fi
        fi
      elif curl -sfL "$bbzip" -o "$tmpz" && unzip -oq "$tmpz" -d "$dl"; then
        if gameflix_core_arch_ok "$dl/$corebin.so"; then
          corepath="$dl/$corebin.so"
        else
          # The download worked and the file is wrong.
          echo "The buildbot's $barch build of $corebin is not a $barch binary; falling back" >&2
          rm -f "$dl/$corebin.so"
        fi
      fi
      rm -f "$tmpz"
    fi
  fi
  if [[ -z "$corepath" ]]; then
    stem="${corebin%_libretro}"
    for d in "${coredirs[@]}"; do
      while IFS= read -r alt; do
        [[ -z "$alt" ]] && continue
        gameflix_core_arch_ok "$d/$alt" || continue
        corepath="$d/$alt"; echo "Core $corebin unavailable; using ${alt%.so} instead" >&2; break
      done < <(ls "$d" 2>/dev/null | grep -E "^${stem}[^/]*_libretro\.so$")
      [[ -n "$corepath" ]] && break
    done
  fi
  if [[ -z "$corepath" ]]; then
    echo "Core $corebin is not installed and the buildbot has no build for this system; install it via RetroArch's Online Updater." >&2
    exit 1
  fi
  # Whatever core we ended up with - the one asked for, the one fetched, or the near-name fallback - it is the one whose firmware has to be there.
  case "$corepath" in */x16emu_libretro.so) gameflix_x16_rom ;; */flashem_libretro.so) gameflix_vflash_bios ;; */mesen2_libretro.so) case "$1" in */studybox/*) gameflix_studybox_bios ;; esac ;; */eka2l1_libretro.so) case "$1" in */symbian/*) gameflix_symbian_firmware ;; *) gameflix_ngage_firmware ;; esac ;; */livadix_libretro.so) [[ "$core" == *" macintosh"* ]] || gameflix_pippin_rom ;; */portux_libretro.so) gameflix_gph_firmware "$1" ;; esac
  gameflix_fetch_firmware "$(basename "$corepath" .so)"
  case "$1" in */chihiro/*) gameflix_chihiro_files ;; */ps3/*) LC_ALL=C gameflix_ps3_dkey "$1" ;; esac
fi

if [[ "$core" == "mame_libretro" || "$core" == "mame_libretro "* ]]; then
  if [[ -z "$ext" ]]; then
    rompath="$(dirname "$1");$HOME/share/bios"
    case "$src" in
      *tosec*|*ni-roms*|*redump*|*memorex*)
        # A plain image (TOSEC, No-Intro, Redump), not a MAME set: MAME needs its path, and it cannot open an image inside a zip.
        rom="$1"
        if [[ "$1" == *.zip ]]; then
          gameflix_open_archive "$1"
          rom=$(gameflix_largest "$isodir")
        fi
        ;;
      *) rom="${1##*/}"; rom="${rom%.*}" ;;   # a set MAME finds by its short name
    esac
  else
    # The image comes out of ~/iso; the system ROMs are still in ~/share/bios.
    rompath="$HOME/share/bios"
  fi
  case "$1" in
    # A Model 1/2/3 game can need its parent from the MAME folder.
    */model1/*|*/model2/*|*/model3/*) rompath="$(dirname "$1");$HOME/share/roms/mame/MAME;$HOME/share/bios" ;;
  esac
  # A Model 1 board takes the ROMs of its I/O, link and display devices from sets of their own.
  if [[ "$1" == */model1/* ]]; then
    for set in model1io model1io2 m1comm hd44780 hd44780u; do gameflix_fetch_mame_bios "$set"; done
  fi
  mame_args="${core#mame_libretro}"; mame_args="${mame_args# }"
  # The start script, out of the arguments MAME gets (gameflix_mame_lua)
  lua_name=""; lua_spec=""; lua_nomedia=""
  # -gameflix_exoiigs: an eXoAppleIIGS game, its disks named by eXo's setup (gameflix_exoiigs); the images are in the arguments, so no ROM follows
  if [[ "$mame_args" =~ (^|[[:space:]])-gameflix_exoiigs([[:space:]]|$) ]]; then
    gameflix_exoiigs "$1"
    mame_args="$exo_mame_args"; lua_nomedia=1
    # the CFFA2 card's ROM is a set of its own (a slot card, not in the machine's default configuration)
    [[ "$mame_args" == *cffa2* ]] && gameflix_fetch_mame_bios a2cffa2
  fi
  # -gameflix_nomedia: the start script puts the program into memory itself, so the image is not given to a device (MAME would refuse a .bas)
  if [[ "$mame_args" =~ (^|[[:space:]])-gameflix_nomedia([[:space:]]|$) ]]; then
    lua_nomedia=1; mame_args="${mame_args/"${BASH_REMATCH[0]}"/ }"
  fi
  # -gameflix_slname: the entry goes by its list's name (famibox:1943)
  if [[ "$mame_args" =~ (^|[[:space:]])-gameflix_slname([[:space:]]|$) ]]; then
    mame_args="${mame_args/"${BASH_REMATCH[0]}"/ }"
    [[ "$src" =~ /mame-sl/([^/]+)\.zip/ && "$rom" != */* ]] && rom="${BASH_REMATCH[1]}:$rom"
  fi
  # -gameflix_pad N: a disk image cut off after its last used sector (TOSEC's Rainbow .cpm)
  if [[ "$mame_args" =~ (^|[[:space:]])-gameflix_pad[[:space:]]+([0-9]+) ]]; then
    pad_to="${BASH_REMATCH[2]}"
    mame_args="${mame_args/"${BASH_REMATCH[0]}"/ }"
    pad_have=$(stat -c %s "$rom")
    if (( pad_have < pad_to )); then
      pad_img="$(dirname "$1")/$(basename "${rom%.*}").img"
      { cat "$rom"; head -c $((pad_to - pad_have)) /dev/zero | LC_ALL=C tr '\000' '\345'; } > "$pad_img" && rom="$pad_img"
    fi
  fi
  # A SmartMedia card (GP32's -memc) is opened for writing and MAME gives up on one it cannot write
  if [[ "$mame_args" =~ (^|[[:space:]])-memc([[:space:]]|$) && -f "$rom" && ! -w "$rom" ]]; then
    rw_img="$(dirname "$1")/$(basename "$rom")"
    [[ -s "$rw_img" ]] || cp "$rom" "$rw_img"
    [[ -s "$rw_img" ]] && rom="$rw_img"
  fi
  if [[ "$mame_args" =~ (^|[[:space:]])-gameflix_tape[[:space:]]+\'([^\']*)\' ]]; then
    lua_name=tape; lua_spec="${BASH_REMATCH[2]}"
    mame_args="${mame_args/"${BASH_REMATCH[0]}"/ }"
  elif [[ "$mame_args" =~ (^|[[:space:]])-gameflix_rk[[:space:]]+(be|le)(:([0-9]+))? ]]; then
    # A Radio-86RK family tape: G and the start address in its first two bytes (big-endian, little-endian on Specialist / Partner .rks)
    lua_name=rk
    mame_args="${mame_args/"${BASH_REMATCH[0]}"/ }"
    rk_order="${BASH_REMATCH[2]}" rk_t="${BASH_REMATCH[4]}"
    rk_hd=$(unzip -p "$1" 2>/dev/null | head -c 2 | od -An -tu1)
    read -r rk_b0 rk_b1 <<< "$rk_hd"
    if [[ -n "$rk_b1" ]]; then
      if [[ "$rk_order" == le ]]; then rk_go=$(( rk_b1 << 8 | rk_b0 )); else rk_go=$(( rk_b0 << 8 | rk_b1 )); fi
      lua_spec=$(printf 'G%04X|%s' "$rk_go" "${rk_t:-4}")
    else
      lua_spec="G0|${rk_t:-4}"
    fi
  elif [[ "$mame_args" =~ (^|[[:space:]])-gameflix_lua[[:space:]]+([^[:space:]]+) ]]; then
    lua_name="${BASH_REMATCH[2]}"
    mame_args="${mame_args/"${BASH_REMATCH[0]}"/ }"
  fi
  # -gameflix_compat 'M=super80m,V=super80v,...': the machine the software list names for the entry in its compatibility feature
  if [[ "$mame_args" =~ (^|[[:space:]])-gameflix_compat[[:space:]]+\'([^\']*)\' ]]; then
    compat_map="${BASH_REMATCH[2]}"
    mame_args="${mame_args/"${BASH_REMATCH[0]}"/ }"
    if [[ "$src" =~ /mame-sl/([^/]+)\.zip/ ]]; then
      compat_xml="$sysdir/mame/hash/${BASH_REMATCH[1]}.xml"
      mkdir -p "$sysdir/mame/hash"
      [[ -f "$compat_xml" ]] || curl -sfL -o "$compat_xml" \
        "https://raw.githubusercontent.com/libretro/mame/master/hash/${BASH_REMATCH[1]}.xml" || rm -f "$compat_xml"
      compat_item="${rom##*/}"; compat_item="${compat_item%.*}"
      compat=$(awk -v n="<software name=\"$compat_item\"" 'index($0, n) { f = 1 }
        f && /name="compatibility"/ { sub(/.*value="/, ""); sub(/".*/, ""); print; exit }
        f && /<\/software>/ { exit }' "$compat_xml" 2>/dev/null)
      for pair in ${compat_map//,/ }; do
        if [[ ",$compat," == *",${pair%%=*},"* ]]; then
          mame_args="${pair#*=} ${mame_args#* }"
          break
        fi
      done
    fi
  fi
  gameflix_fetch_mame_bios "${mame_args%% *}"
  gameflix_fetch_mame_software "$mame_args"
  filename="${rom##*/}"; basename="${filename%.*}"
  # Software-list games ("aes -cart mslug") need the list XML
  hashpath_opt=""
  lists=$(gameflix_mame_deps "${mame_args%% *}" 3)
  [[ "$src" =~ /mame-sl/([^/]+)\.zip/ ]] && lists="$lists ${BASH_REMATCH[1]}"
  mkdir -p "$sysdir/mame/hash"
  for list in $lists; do
    [[ -f "$sysdir/mame/hash/$list.xml" ]] && continue
    curl -sfL -o "$sysdir/mame/hash/$list.xml" \
      "https://raw.githubusercontent.com/libretro/mame/master/hash/$list.xml" || rm -f "$sysdir/mame/hash/$list.xml"
  done
  ls "$sysdir/mame/hash/"*.xml >/dev/null 2>&1 && hashpath_opt=" -hashpath \"$sysdir/mame/hash\""
  # CHD entries: the game's own folder, and any fetched for the core arguments
  if [[ -d "$1" && "$src" =~ /mame-software-list-chds[^/]*/([^/]+)/ ]]; then
    gameflix_chd_names "$1" "${BASH_REMATCH[1]}" "${1##*/}"
  fi
  for d in "${mame_chd_dirs[@]}"; do
    gameflix_chd_names "$HOME/share/bios/$d" "${d%%/*}" "${d##*/}"
  done
  # Keep the .cmd file next to the ROM, not in /tmp
  cmd_file="$(dirname "$1")/.gameflix-$$.cmd"
  # -rompath, not -rp: current cores (0.28x) no longer merge a "-rp" path into their own rompath
  [[ -n "$rompath" ]] && rompath="$rompath;$sysdir/mame/bios;$sysdir/mame/roms"
  # The table quotes arguments for a shell ("-autoboot_command 'LOAD \"\"\n'")
  cmd_args=""
  eval "margs=($mame_args)"
  for a in "${margs[@]}"; do
    [[ "$a" == *[[:space:]\"]* ]] && a="\"${a//\"/\\x22}\""
    cmd_args+="${cmd_args:+ }$a"
  done
  # The start script goes beside the .cmd file: the core puts the content folder in front of an argument with a dot, so it is named without a path.
  lua_file=""; lua_opt=""; lua_img=""
  if [[ -n "$lua_name" ]]; then
    lua_file="$(dirname "$1")/.gameflix-$$.lua"
    # The script's image: the plain image itself, or a software-list entry's first file (not its notes or pictures) taken out of the zip
    lua_game="$rom"; lua_item="${rom##*/}"; lua_item="${lua_item%.*}"; lua_hash=""
    if [[ "$rom" != */* && "$1" == *.zip ]]; then
      lua_m=$(unzip -Z1 "$1" 2>/dev/null | grep -viE '\.(txt|nfo|diz|jpe?g|png|gif|pdf|htm|html|xml)$|/$' | head -n 1)
      if [[ -n "$lua_m" ]]; then
        lua_img="$(dirname "$1")/.gameflix-$$.${lua_m##*.}"
        unzip -p "$1" "$(printf '%s' "$lua_m" | sed 's/[][*?\\]/\\&/g')" > "$lua_img" 2>/dev/null
        lua_game="$lua_img"
      fi
    fi
    [[ "$src" =~ /mame-sl/([^/]+)\.zip/ && -f "$sysdir/mame/hash/${BASH_REMATCH[1]}.xml" ]] \
      && lua_hash="$sysdir/mame/hash/${BASH_REMATCH[1]}.xml"
    if gameflix_mame_lua "$lua_name" "$lua_file" "$lua_spec"; then
      lua_opt=" -autoboot_script \"${lua_file##*/}\""
    else
      lua_file=""
    fi
  fi
  lua_rom="\"$rom\""; [[ -n "$lua_nomedia" ]] && lua_rom=""
  echo "${cmd_args:+$cmd_args }$lua_rom${rompath:+ -rompath \"$rompath\"}$hashpath_opt -skip_gameinfo -snapname \"$basename\"$lua_opt" > "$cmd_file"
  trap 'rm -f "$cmd_file" ${lua_file:+"$lua_file"} ${lua_img:+"$lua_img"}' EXIT   # do not litter the ROM dir if we are killed
  "${ra_cmd[@]}" -L "$corepath" "$cmd_file"
  rm -f "$cmd_file" ${lua_file:+"$lua_file"} ${lua_img:+"$lua_img"}
  exit
fi

if [[ "$core" == "mame" || "$core" == "mame "* ]]; then
  if [[ -z "$ext" ]]; then
    rompath="$(dirname "$1");$HOME/share/bios"
    rom="$(basename "${1%.*}")"
  fi
  mame_args="${core#mame}"; mame_args="${mame_args# }"
  gameflix_fetch_mame_bios "${mame_args%% *}"
  core=$(echo "$core" | sed -E 's|(-hard[0-9]+) ([a-z0-9_]+):([a-z0-9_]+)|\1 '"$HOME"'/share/bios/\2/\3/\3.chd|g')
  filename="${rom##*/}"; basename="${filename%.*}"
  eval "cmd=($core)"
  "${cmd[@]}" "${rom}" ${rompath:+-rompath "$rompath"} -skip_gameinfo -snapname "${basename}"
  exit
fi

if [[ "$core" == "csp_libretro "* ]]; then
  gameflix_csp_roms "${core#csp_libretro }"
  csp_rom="$rom"
  gameflix_csp_setup "${core#csp_libretro }" "$rom"
  rom="$csp_rom"
fi

# Oricutron (oricutron_libretro <machine>): the machine through the content's own core options file
if [[ "$core" == "oricutron_libretro "* ]]; then
  oric_opt="$radir/config/Oricutron/${rom##*/}"; oric_opt="${oric_opt%.*}.opt"
  if [[ ! -s "$oric_opt" ]]; then mkdir -p "${oric_opt%/*}"; { printf 'oricutron_machine = "%s"\n' "${core#oricutron_libretro }"; [[ "${rom##*/}" == "Cross Chase "* ]] && echo 'oricutron_dpad = "ijkl"'; } > "$oric_opt"; fi
fi

if [[ "$core" == "livadix_libretro macintosh"* ]]; then
  gameflix_livadix_mac "" "$rom" || exit 1
fi

# Nintendo DSi: melonDS DS in DSi mode, with the DSi BIOS, firmware and NAND in its system folder (melonDS DS/).
if [[ "$core" == melondsds_libretro && "$adresar/" == *"/dsi/"* ]]; then
  dsi_name="${1##*/}"; dsi_name="${dsi_name%.*}"
  dsi_app=""; dsi_tmd=""
  if [[ "$1" == *.zip ]]; then
    dsi_app=$(unzip -Z1 "$1" 2>/dev/null | grep -xE '[0-9a-fA-F]{8}' | head -n 1)
    dsi_tmd=$(unzip -Z1 "$1" 2>/dev/null | grep -xE 'tmd(\.[0-9]+)?' | head -n 1)
  fi
  if [[ -n "$dsi_app" ]]; then
    dsi_dir="${XDG_CACHE_HOME:-$HOME/.cache}/gameflix/dsi"
    mkdir -p "$dsi_dir"
    unzip -p "$1" "$dsi_app" > "$dsi_dir/$dsi_name.nds" && rom="$dsi_dir/$dsi_name.nds"
    if [[ -n "$dsi_tmd" ]]; then
      mkdir -p "$sysdir/melonDS DS/tmd"
      unzip -p "$1" "$dsi_tmd" > "$sysdir/melonDS DS/tmd/$dsi_name.tmd"
    fi
  fi
  # the game's own options file (config/<core>/<content>.opt)
  mkdir -p "$radir/config/melonDS DS"
  printf 'melonds_console_mode = "dsi"\n' > "$radir/config/melonDS DS/$dsi_name.opt"
fi

# Bandai Pippin's CHD list: the entry is a folder (MAME's software list), and the core takes the disc in it.
if [[ "$core" == livadix_libretro && -d "$rom" ]]; then
  pippin_chd=$(find "$rom" -maxdepth 1 -name '*.chd' | sort | head -n 1)
  [[ -n "$pippin_chd" ]] && rom="$pippin_chd"
fi

# hatariB: a program (.prg/.tos) becomes drive C, run by an .m3u's #AUTO; the machine per list (Falcon, TT, STE) in the content's options file
if [[ "$core" == hatarib_libretro ]]; then
  case "$rom" in
    *.[pP][rR][gG]|*.[tT][oO][sS])
      hb_prog=$(basename "$rom"); hb_hd="${rom%.*}.hd"; hb_run="RUN.${hb_prog##*.}"; hb_run="${hb_run^^}"
      mkdir -p "$hb_hd/C"; cp -f "$rom" "$hb_hd/C/$hb_run"; : > "$hb_hd/C.gem"
      printf '#EXTM3U\n#AUTO:C:\\%s\nC.gem\n' "$hb_run" > "$hb_hd/${hb_prog%.*}.m3u"
      rom="$hb_hd/${hb_prog%.*}.m3u" ;;
  esac
  case "$1" in
    */falcon/TT*) hb_opt='hatarib_machine = "4"\nhatarib_tos = "<etos1024k>"\nhatarib_memory = "10240"\nhatarib_monitor = "2"\n' ;;
    */falcon/*) hb_opt='hatarib_machine = "5"\nhatarib_tos = "<etos1024k>"\nhatarib_memory = "14336"\nhatarib_monitor = "2"\n' ;;
    */atariste/*) hb_opt='hatarib_machine = "2"\nhatarib_tos = "<etos192uk>"\nhatarib_memory = "4096"\n' ;;
    *) hb_opt='hatarib_tos = "<etos1024k>"\n' ;;   # #AUTO needs TOS 1.04 or later, the user's tos.img may be older
  esac
  hb_name=$(basename "$rom"); hb_name="${hb_name%.*}"
  if [[ ! -e "$radir/config/hatarib/$hb_name.opt" ]]; then
    mkdir -p "$radir/config/hatarib"; printf "$hb_opt" > "$radir/config/hatarib/$hb_name.opt"
  fi
fi

if [[ "$core" == *"libretro"* ]]; then
  gameflix_note "Starting ${1##*/}" 6000
  "${ra_cmd[@]}" -L "$corepath" "${rom}"
else
  ${core} "${rom}"
fi

if [ -z "$core" ]; then
  ark "$1"
fi
