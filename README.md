# StackClock

A tiny macOS menu bar clock that stacks the hour above the minutes, so it takes about
as much room as one icon.

![StackClock in the menu bar, next to another icon](docs/preview.png)

- **Narrow**: about 13 pt wide, handy on MacBooks where the notch eats the menu bar.
- **Light on resources**: it wakes once a minute, on the minute. About 14 MB of memory
  and 0% CPU in Activity Monitor.
- **Follows the system**: 12- or 24-hour time, time zone, language, light and dark menu bar.
- **One file**: about 150 lines of Swift and AppKit, no dependencies, no Xcode project.

Click it for the full date, a **Launch at Login** switch and **Quit**.

## Install

You need macOS 13 or later and the Xcode Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/borgateo/stack-clock.git
cd stack-clock
./build.sh
```

`build.sh` builds a universal app (Apple silicon and Intel), installs it in
`~/Applications` and launches it. Use `./build.sh --build-only` to just build it into
`build/`.

Then turn on **Launch at Login** from its menu if you want it to start by itself.

## Notes

- macOS doesn't let you remove the system clock. Set it to analog
  (System Settings → Control Center → Clock Options) to keep it small, or hide it with
  a menu bar manager.
- The app is signed ad hoc on your machine. After a rebuild, toggle **Launch at Login**
  off and on again so macOS picks up the new build.
- To change the size or weight of the digits, edit `render()` in `main.swift` and run
  `./build.sh` again.

## License

MIT
