# Build Micropolis Legacy on Linux (gcc, X11, bison).
#
# The libraries are built in dependency order:
#   tcl     Berkeley Tcl                                  -> src/tcl/libtcl.a
#   xpm     XPM library, plus the src/X11/xpm.h symlink    -> src/xpm/libXpm.a
#   tk      Tk                                             -> src/tk/libtk.a
#   tclx    Extended Tcl, appended to copies of the above  -> src/tclx/libtcl.a, libtk.a
#   sim     Micropolis itself                              -> src/sim/sim
#
# The plain "makefile" in each directory stays configured for the last
# vintage system port; on Linux use these "makefile.linux" variants instead.
# tclx has no makefile.linux: its config.mk is per system too, so the
# compiler settings are passed to it on the command line.

# gcc 14 and newer make implicit int and implicit function declarations
# errors in C99 and later modes; -std=gnu89 keeps them at the warning level.
# -fno-strict-aliasing is for the pointer casts this vintage code relies on.
OPTFLAGS = -O2 -fno-strict-aliasing -std=gnu89 \
	-Wno-implicit-int -Wno-implicit-function-declaration

TCLX = $(MAKE) -C src/tclx TCL_CONFIG_FILE=linux CC=gcc YACC="bison -y" \
	OPTIMIZE_FLAG="$(OPTFLAGS) -DIS_LINUX" XCFLAGS=

# Package the game as an AppImage.  SIMCITY must name a DUX SimCity for Unix
# tree (res/, images/, cities/), by default the SimCity directory here, which
# .gitignore keeps out of the repository.  It must be the IRIX release, whose
# scripts match this code's Tcl 6.4 and Tk: the Linux 3.6b demo's are for
# Tcl 7.  APPIMAGETOOL is the appimagetool binary.
SIMCITY ?= SimCity
APPIMAGETOOL ?= appimagetool
APPIMAGE ?= build/MicropolisLegacy-x86_64.AppImage

.PHONY: all sim tclx tk xpm tcl clean appimage

all: sim

appimage: sim
	sh src/appimage/mkappimage "$(SIMCITY)" "$(APPIMAGETOOL)" "$(APPIMAGE)"

sim: tclx
	$(MAKE) -C src/sim -f makefile.linux

# tcl: appends Extended Tcl to a copy of tcl/libtcl.a and links a tcl shell.
# TKX_MAKES: swaps TclX's patched tkevent.o into a copy of tk/libtk.a.
tclx: tk
	$(TCLX) tcl
	$(TCLX) TKX_MAKES

tk: tcl xpm
	$(MAKE) -C src/tk -f makefile.linux libtk.a

xpm:
	$(MAKE) -C src/xpm -f makefile.linux

tcl:
	$(MAKE) -C src/tcl -f makefile.linux

clean:
	$(MAKE) -C src/sim -f makefile.linux clean
	$(TCLX) clean
	$(MAKE) -C src/tk -f makefile.linux clean
	$(MAKE) -C src/xpm -f makefile.linux clean
	$(MAKE) -C src/tcl -f makefile.linux clean
	rm -rf build
