#!/bin/sh
# Copy stdin to the desktop clipboard from tmux.
# A long-lived tmux session can lose DISPLAY/WAYLAND_DISPLAY (for example after
# a client attaches from a TTY or SSH), so fall back to tmux's global
# environment without guessing a desktop or X authority.

global_env() {
	tmux show-environment -g "$1" 2>/dev/null | sed -n "s/^$1=//p"
}

runtime_dir=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}

[ -n "$WAYLAND_DISPLAY" ] || WAYLAND_DISPLAY=$(global_env WAYLAND_DISPLAY)
[ -n "$DISPLAY" ] || DISPLAY=$(global_env DISPLAY)
if [ "${XAUTHORITY+x}" != x ]; then
	XAUTHORITY=$(global_env XAUTHORITY)
fi
if [ -n "$XAUTHORITY" ]; then export XAUTHORITY; else unset XAUTHORITY; fi
export DISPLAY WAYLAND_DISPLAY

case "$WAYLAND_DISPLAY" in
	/*) wayland_socket=$WAYLAND_DISPLAY ;;
	*) wayland_socket=$runtime_dir/$WAYLAND_DISPLAY ;;
esac
if [ -n "$WAYLAND_DISPLAY" ]; then
	if [ -S "$wayland_socket" ] && command -v wl-copy >/dev/null 2>&1; then
		exec wl-copy >/dev/null 2>&1
	fi
	cat >/dev/null
elif [ -n "$DISPLAY" ] && command -v xclip >/dev/null 2>&1; then
	# xclip keeps serving the selection in the background; detach its output
	# so tmux does not wait for it.
	exec xclip -in -selection clipboard >/dev/null 2>&1
else
	cat >/dev/null
fi
