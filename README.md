# NoSleep

A tiny macOS menu bar toggle for `pmset -a disablesleep`.

- **Disable Sleep** (checked, cup icon) → `sudo pmset -a disablesleep 1`
- **Disable Sleep** (unchecked, moon icon) → `sudo pmset -a disablesleep 0`

The menu re-reads the real state from `pmset -g` every time it opens.

## Why

On a MacBook, closing the lid puts the Mac to sleep unless an external display, keyboard and power
are connected (clamshell mode). `caffeinate`, the Energy settings, and most "keep awake" apps only
stop *idle* sleep. They don't stop the lid from putting the Mac to sleep.

`pmset -a disablesleep 1` turns off system sleep completely, including when the lid closes. The
command needs `sudo`, and it's easy to forget to turn it back off. NoSleep makes it a one-click
toggle and shows the current state in the menu bar.

## When to use it

Use it when the Mac has to keep working with the lid closed and nothing attached, for example:

- long builds, test runs, renders or data jobs
- coding agents or other scripts left running unattended
- large downloads, uploads, backups or syncs
- keeping SSH sessions, remote access or a local server reachable
- carrying the laptop between rooms or to a meeting without stopping what it's running

If you only need the Mac to stay awake with the lid open, use `caffeinate` instead.

**Caution:** with sleep disabled, a closed MacBook in a bag keeps running. It can get hot and drain
the battery. Turn the toggle off when you're done.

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
