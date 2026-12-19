# Island

Run from this directory with `qs -p shell.qml` in a Wayland session.

Click to expand or collapse. Right-click toggles large, and middle-click toggles compact.

From another terminal, use `qs -p /absolute/path/to/island/shell.qml ipc call island setState expanded` or replace the last two arguments with `toggle`. Valid states are `idle`, `compact`, `expanded`, and `large`.

Edit `Theme.qml` to change scale, dimensions, or timing. Set `primaryOnly` in `shell.qml` to use only the first reported screen. All screens share the same state.

`Island.qml` exposes the three slot items and a default content property for future additions. The slots are empty by design.
