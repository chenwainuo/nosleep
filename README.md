# NoSleep

A tiny macOS menu bar toggle for `pmset -a disablesleep`.

- **Disable Sleep** (checked, cup icon) → `sudo pmset -a disablesleep 1`
- **Disable Sleep** (unchecked, moon icon) → `sudo pmset -a disablesleep 0`

The menu re-reads the real state from `pmset -g` every time it opens.

## Build

```sh
./build.sh
open NoSleep.app
```

Requires the Xcode command line tools (`swiftc`). Move `NoSleep.app` to `/Applications` and add it to
System Settings → General → Login Items to start it at login.

## Admin rights

By default, each toggle shows the macOS admin password dialog. To skip it, run:

```sh
./install-sudoers.sh
```

This installs `/etc/sudoers.d/nosleep`, which lets only your user run only
`pmset -a disablesleep 0` and `pmset -a disablesleep 1` without a password.
Remove it with `sudo rm /etc/sudoers.d/nosleep`.

> Note: `disablesleep` persists across quits and reboots. Turn it off when you're done.
