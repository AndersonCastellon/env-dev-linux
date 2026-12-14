#!/bin/sh
# Copy stdin to the desktop clipboard from tmux.
# A long-lived tmux session can lose DISPLAY/WAYLAND_DISPLAY (for example after
# a client attaches from a TTY or SSH), so fall back to tmux's global
# environment and then to the live desktop sockets.

global_env() {
	tmux show-environment -g "$1" 2>/dev/null | sed -n "s/^$1=//p"
}

runtime_dir=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}

[ -n "$WAYLAND_DISPLAY" ] || WAYLAND_DISPLAY=$(global_env WAYLAND_DISPLAY)
[ -n "$DISPLAY" ] || DISPLAY=$(global_env DISPLAY)
[ -n "$XAUTHORITY" ] || XAUTHORITY=$(global_env XAUTHORITY)

if [ -z "$DISPLAY" ] && [ -S /tmp/.X11-unix/X0 ]; then
	DISPLAY=:0
fi
# The X cookie file name changes on every login; use the newest one if needed.
if [ -z "$XAUTHORITY" ] || [ ! -f "$XAUTHORITY" ]; then
	XAUTHORITY=$(ls -t "$runtime_dir"/xauth_* 2>/dev/null | head -n 1)
fi
export DISPLAY XAUTHORITY WAYLAND_DISPLAY

if [ -n "$WAYLAND_DISPLAY" ] && [ -S "$runtime_dir/$WAYLAND_DISPLAY" ] && command -v wl-copy >/dev/null 2>&1; then
	exec wl-copy >/dev/null 2>&1
elif [ -n "$DISPLAY" ] && command -v xclip >/dev/null 2>&1; then
	# xclip keeps serving the selection in the background; detach its output
	# so tmux does not wait for it.
	exec xclip -in -selection clipboard >/dev/null 2>&1
else
	cat >/dev/null
fi
