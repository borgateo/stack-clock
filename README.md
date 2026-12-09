# StackClock

A tiny macOS menu bar clock that stacks the hour above the minutes, so it takes about
as much room as one icon.

<img src="docs/preview.png" width="111" alt="StackClock in the menu bar showing 21 above 36">

- **Narrow**: about 13 pt wide, handy on MacBooks where the notch eats the menu bar.
- **Light on resources**: it wakes once a minute, on the minute. About 14 MB of memory
  and 0% CPU in Activity Monitor.
- **Follows the system**: 12- or 24-hour time, time zone, date language, light and dark
  menu bar. The menu is in English, or Italian if that's your system language.
- **One file**: about 150 lines of Swift and AppKit, no dependencies, no Xcode project.

Click it for the full date, a **Launch at Login** switch and **Quit**.

## Download

Get `StackClock-x.y.zip` from the [latest release](https://github.com/borgateo/stack-clock/releases/latest),
unzip it and drag `StackClock.app` to your Applications folder. It runs on macOS 13 or
later, on Apple silicon and Intel.

The app isn't notarized by Apple, so the first launch is blocked. Open it once, then go to
System Settings → Privacy & Security and click **Open Anyway**. Or, from Terminal:

```sh
xattr -dr com.apple.quarantine /Applications/StackClock.app
```

Then turn on **Launch at Login** from its menu if you want it to start by itself.

If you'd rather not trust a downloaded binary, build it yourself as below.

## Build from source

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

## What about the system clock?

You can't remove it. macOS hasn't allowed turning off the built-in menu bar clock since
macOS 11 Big Sur, and menu bar managers can't hide it either.

What you can do is shrink it to a single small icon:

1. Open **System Settings → Menu Bar → Clock Options** (on macOS 13–15:
   **System Settings → Control Center → Clock Options**).
2. Choose the **analog** style.
3. Turn off showing the date and the day of the week.

Then let StackClock show the time. If you'd like Apple to bring the option back, you can
ask for it through [macOS Feedback](https://www.apple.com/feedback/macos.html).

## Privacy

StackClock doesn't connect to the internet, collect any data or ask for any permission.
It only reads the system clock.

## Uninstall

1. Turn off **Launch at Login** from its menu.
2. Choose **Quit**.
3. Move `StackClock.app` to the Trash.

The only thing that may stay behind is a tiny preferences file that macOS writes if you
moved the icon: `defaults delete com.borgateo.stackclock` removes it.

## Notes

- The app is signed ad hoc on your machine. After a rebuild, toggle **Launch at Login**
  off and on again so macOS picks up the new build.
- To change the size or weight of the digits, edit `render()` in `main.swift` and run
  `./build.sh` again.

## License

MIT
