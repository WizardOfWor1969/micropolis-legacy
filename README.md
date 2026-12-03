# Micropolis Legacy

This is a fork of [Micropolis Activity](https://github.com/SimHacker/micropolis/tree/master/micropolis-activity). It's uses the ["old gen"](https://wiki.laptop.org/go/Micropolis#Old_Generation:_C_TCL/Tk_Micropolis) source code, which had only minor, cosmetic changes compared to the [DUX SimCity for Unix](https://web.archive.org/web/19970714233606/http://www.dux.com/simctyux.html). It expects assets from the original game, effectively reversing changes mentioned in [here](https://raw.githubusercontent.com/SimHacker/micropolis/master/micropolis-activity/src/PLAN.txt). Targets vintage Unix systems not supported by the commercial version.


![Micropolis-IRIX](simirix.png)

## Installation

Download a demo version of [DUX SimCity for Unix](https://web.archive.org/web/19970714233306/http://www.dux.com/demo.html) also mirrored [here](http://osarchive.org/apps/simcity) and [here](http://tenox.pdp-11.ru/apps/simcity/).

Unpack the tarball to a folder on your disk, typically under `/usr/SimCity`.

Replace `/usr/SimCity/res/sim` with the binary from the releases folder (or compile yourself). 

The scripts must come from the IRIX release, which is written for this code's Tcl 6.4 and Tk. The later Linux 3.6b demo ships Tcl 7 / Tk 3.6 scripts instead, which stop with `wrong version of Tcl loaded (6.4): need 7.x`. Its `cities` and `images` are fine, though.

Set `SIMHOME` to that folder and `SIMRES` to its `res` directory, then run the binary. The `SimCity` demo launcher does this in csh; it comes down to:

    SIMHOME=/usr/SimCity SIMRES=/usr/SimCity/res /usr/SimCity/res/sim

## Building on Linux

Needs `gcc`, `bison` and the X11 headers and libraries (`libx11-dev` and `libxext-dev` on Debian). Then from the top of the tree:

    make

This builds the bundled Tcl, TclX, XPM and Tk libraries and leaves the `sim` binary in `src/sim/`. The Linux configuration lives in the `makefile.linux` files next to the per-system `makefile`s. `make clean` removes everything.

To package it as an AppImage, put a DUX SimCity tree (see Installation) in a `SimCity` directory at the top of this repository, where `.gitignore` keeps the game's copyrighted files out of git, and point `make appimage` at an [appimagetool](https://github.com/AppImage/appimagetool/releases) binary. It has to be the IRIX release: the Linux 3.6b demo's scripts are for Tcl 7 and won't run. `SIMCITY=/path/to/SimCity` uses a tree somewhere else.

    make appimage APPIMAGETOOL=/path/to/appimagetool-x86_64.AppImage

The result is `build/MicropolisLegacy-x86_64.AppImage`. It bundles the X libraries and the game's resources, and patches its own copies of the scripts with the TrueColor fix described below and with sound, which DUX never released: the sound server was a separate program, so the game is silent without the patch. The AppImage plays the `.au` effects with the first of `pw-cat`, `paplay`, `play`, `aplay` and `ffplay` it finds; with `sox` installed, each one is first stripped of the DC offset it stops on and faded at the ends, since the recordings end in a thump otherwise (kept in `~/.cache/micropolis-legacy`). A silent stream keeps the audio device awake for as long as the game runs, so that the first sound after a pause isn't lost to a slow wake-up. The Sound entry in the Options menu still turns them off. The mounted AppImage is read-only, so saved cities go to `~/.local/share/micropolis-legacy/cities`; set `SIMHOME` to use some other directory.

## Troubleshooting

### Couldn't add a player on :0.0...

Most commonly this is an authorization issue. Try running `xhost +`.

Second most common problem is lack of 8-bit color display or visual. Try changing number of colors to 8bpp or add add a 8bpp visual. Current builds also run directly on 24 and 32 bit TrueColor displays, which is what a modern X server gives you, so the 8-bit visual is only needed for the old binaries. The scripts still turn away such displays, though: `res/whead.tcl` only accepts `pseudocolor` (and 1-bit `staticgray`) visuals. To play on a TrueColor display, add `("$visual" == "truecolor") || ("$visual" == "directcolor") ||` to that test.

### The window editor is too small on a modern screen

Edit `res/weditor.tcl` and change "wm maxsize ..."

### The Time menu doesn't slow the traffic

Time only throttles the simulation: Slow runs it every fifth frame, Medium every third, Fast on every frame. Sprites, tile animation and the view itself still update on every frame; the frame rate is the Priority menu's job. The startup default of 50 ms is 20 frames a second, which makes Fast about three seconds a month. This is how the engine has always worked.

## Currently supported OS

Binaries available for:

- Apple A/UX 3.1 (m68k)
- AViiON DG/UX 4.20 (x86)
- Dell UNIX SVR4 2.2 (x86)
- HP-UX 11i-v1 (hppa2)
- HP-UX 11i-v3 (ia64,hppa2)
- IBM AIX 4.3, 5.1 (ppc, ia64)
- Motorola SVR4 (m88k)
- SCO OpenServer 5.0.7 / Open Desktop (x86)
- SGI IRIX 6.5 (mips)
- Siemens Reliant UNIX 5.45 (mips)
- Siemens SINIX-Z 5.42 (x86)
- Sun Solaris 2.5.1 (ppc)
- Sun Solaris 9 (x86)

## Upcoming

- UnixWare
- Dynix
- DG/UX 88k
- Minix
- Ultrix
- Interactive Unix
- Solaris (amd64)
- NextStep via CubX

## Legal

- License: GPL
- Copyright (C) 1989 - 2007 Electronic Arts Inc.
