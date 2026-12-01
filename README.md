# Sample resolver for Jukoke

**Provided as is, with no warranty and no support.** It is example code, not part of Jukoke.
It may break whenever the sites it talks to change.

Compatible with: NICE Resolver Contract v1.1.

Jukoke has no online song source of its own. If you want Net Search, Paste URL and playlist
import, you point Jukoke at a small program called a *resolver*. This is one working example,
built on the open-source [yt-dlp](https://github.com/yt-dlp/yt-dlp) library, so you can see what
a resolver does or use it as a starting point for your own. It speaks the NICE Resolver Contract
v1.1 (`/search`, `/resolve`, `/playlist`) using the contract's default field names, so Jukoke
needs no field-mapping setup.

## Start here

1. Download the latest zip from the [Releases page](https://github.com/CASpirit1969/sample-resolver/releases/latest)
   and unzip it anywhere.
2. Start it:
   - **Windows 11**: double-click `run_resolver.bat`.
   - **Linux**: open a terminal in the folder and run `sh run_resolver.sh`.
3. Wait. The first start sets everything up by itself (a few minutes, needs internet): it installs Python on
   Windows if the PC has none, then puts yt-dlp, Deno and the rest in a private `.venv` folder next to the script.
   Nothing else on the computer is changed and there are no commands to type. Later starts take seconds.
4. When the window says `Serving NICE resolver contract on http://127.0.0.1:8787` and `SELF-TEST OK`, it is ready.
   Leave the window open while you use it, and start it **before** your party. Then [point Jukoke at it](#point-jukoke-at-it).

Linux needs Python 3.10 or newer, which current Ubuntu, Debian and Fedora include; if it is missing, the script
says what to install. Windows needs Windows 11 or a Windows 10 with winget (both have it).

Every start also upgrades yt-dlp, which keeps songs playing as YouTube changes. The start files also turn on
`--auto-update`, which keeps a long-running resolver current without restarting it (below).

Doing it by hand instead: `python3 -m venv .venv`, activate it, `pip install -r requirements.txt`, then
`python reference_resolver.py`. Recent Ubuntu, Debian and macOS Homebrew Pythons refuse `pip install` outside a
virtual environment. macOS: `sh run_resolver.sh` works the same way (not tested by the author).
Deno comes with `requirements.txt` (the `deno` package carries the official binary); a Deno, Node, Bun or
QuickJS already on your PATH is used instead.

It listens on `http://127.0.0.1:8787` (this computer only). Another port: `python reference_resolver.py 9000`.
To reach it from another device on your network: `--host 0.0.0.0` (only on a network you trust --
anyone who can reach it can use it).

### Options

Type them after the script name (`run_resolver.bat --auto-update`, `./run_resolver.sh 9000`), or put them
on the `OPTIONS` line at the top of the script to use them at every start. `run_resolver.bat --help` (or
`./run_resolver.sh --help`) lists them all:

| Option | What it does |
|---|---|
| `9000` | Listen on another port (default 8787). |
| `--host 0.0.0.0` | Reachable from other devices on your network. Only on a network you trust. |
| `--auto-update` | Keep yt-dlp current while the resolver runs: checked shortly after start, then every 24 hours, and loaded in place with no restart. On in the start files; off if you run the script by hand. |
| `--update-hours 12` | Hours between those checks (minimum 1). |
| `--no-selftest` | Skip the test video played at startup. |
| `--selftest` | Check that this computer can play a real stream, print the result and exit (0 = ok). |

The start files turn it on, and they also upgrade yt-dlp at every start. To turn it off, empty the `OPTIONS`
line at the top of the start file. It updates yt-dlp only, not Deno, and a failed update (no network, no permission) is
logged and retried at the next check; `/status` shows the last result. A bad yt-dlp release can break playback
until the next fix; if you prefer to update only when you restart, turn it off.

## Point Jukoke at it

1. In Jukoke open **Setup > Song Source > Resolver**.
2. Tick **Use an external resolver for Net Search**. Ticking it is your consent; read the info box first.
3. Enter the address, for example `http://127.0.0.1:8787`.
4. Press **Test Connection**. Search should report OK. Resolve is a real test: Jukoke asks for one well-known
   video and fetches the start of the stream from its own computer, so a green check means songs can really play.
   (Playlist can only use a made-up address, so it just reports "responded".) A "Stream refused" result means this
   resolver's yt-dlp is out of date (run the start file again) -- see below.
5. To check for real, look at the resolver's window: at startup it plays a test video and logs
   `SELF-TEST OK` or `SELF-TEST FAILED` with the likely cause. The same information is at
   `http://127.0.0.1:8787/status` (add `?selftest=1` to run the check again now). From a terminal:
   `python reference_resolver.py --selftest` (exit code 0 = fine).

## When something doesn't play

- **Update yt-dlp first**: run `run_resolver.bat` or `./run_resolver.sh` again; both upgrade yt-dlp every time.
  By hand, in the same Python that runs this resolver: `pip install -U "yt-dlp[default]"` (Windows:
  `py -m pip install -U "yt-dlp[default]"`). YouTube changes every few weeks; a yt-dlp more than about 90 days old
  is likely broken. Most "403 Forbidden", "Requested format is not available", "no results" and "resolve failed"
  problems are fixed by a newer version. Then restart the resolver.
- **No JavaScript runtime**: if the log says `JS runtime: NONE`, run the start file again (it installs Deno into
  `.venv`). If that does not help, delete the `.venv` folder and start again; it is rebuilt in a few minutes.
- **Jukoke cannot connect**: the resolver window must still be open. On the same computer use
  `http://127.0.0.1:8787`. From another device use `--host 0.0.0.0`, then the computer's network address
  (for example `http://192.168.1.20:8787`) and allow it through the firewall if Windows asks.
- Do this on every device that runs a resolver, and about once a month. Songs that play on one computer and not
  on another are almost always a difference here.
- Some videos cannot be fetched this way at all (restricted or age-gated uploads). Pick a different upload.
- This sample uses plain yt-dlp lookups, with no cookies and no workarounds.

## Your responsibility

You decide what to point this at and what to play. Make sure your use complies with the terms of the
sites you access and with the copyright laws where you live. The Jukoke authors don't vet, host or
endorse any content you reach through a resolver.

## Writing your own

Read `CONTRACT.md` for the three endpoints and their request and response shapes, then
`reference_resolver.py` for a working implementation. Both are short.

## License

MIT. See `LICENSE`.
