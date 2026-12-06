# CHXSDL3Renderer primitive tests

Visual/interactive programs for `cCHXSDL3Renderer` drawing primitives.

## Compiling

From this folder:

```sh
./build.sh TestFrame.pas
```

```bat
Build.bat TestFrame.pas
```

To compile all primitive tests:

```sh
./buildall.sh
```

Binaries are written to `../bin/` (`Tests/bin/`) and units to `../lib/`.
Add `-dRELEASE` for an optimized executable. The SDL3 runtime library must
be available to the executable.

These programs are interactive and require a working display.
