#!/bin/sh
# Sample resolver -- as is, no support.
# Run:  sh run_resolver.sh      (or ./run_resolver.sh)
# The first run sets everything up by itself (a few minutes, needs internet): a private ".venv"
# folder next to this script holds Python packages and Deno. Nothing is installed system-wide.
# Needs Python 3.10 or newer, which every current Linux has.
#
# OPTIONS: what to turn on for every start. --auto-update is on by default; to turn it off, empty the line:
#     OPTIONS=""
#     OPTIONS="--auto-update --update-hours 12"
# Anything typed after the file name is added too:  sh run_resolver.sh 9000
# List every option:  sh run_resolver.sh --help
#   --auto-update   keep yt-dlp current while this runs (this file also upgrades it at each start)
OPTIONS="--auto-update"
cd "$(dirname "$0")" || exit 1

if [ -d .venv ] && ! .venv/bin/python3 -c "import sys" >/dev/null 2>&1; then
  echo "Repairing the setup (Python was changed or removed)..."
  rm -rf .venv
fi

if [ ! -x .venv/bin/python3 ]; then
  PY=""
  for c in python3.13 python3.12 python3.11 python3.10 python3; do
    if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; sys.exit(sys.version_info < (3, 10))' 2>/dev/null; then
      PY="$c"; break
    fi
  done
  if [ -z "$PY" ]; then
    echo "Python 3.10 or newer was not found." >&2
    echo "Ubuntu/Debian:  sudo apt install python3 python3-venv" >&2
    echo "Fedora:         sudo dnf install python3" >&2
    echo "Then run this again." >&2
    exit 1
  fi
  echo "Setting up (first run only)..."
  rm -rf .venv
  if ! "$PY" -m venv .venv >/dev/null 2>&1; then
    # Ubuntu/Debian ship Python without the venv helper (ensurepip). Build the environment without pip
    # and fetch pip ourselves, so nothing has to be installed with sudo.
    rm -rf .venv
    if "$PY" -m venv --without-pip .venv >/dev/null 2>&1 && \
       "$PY" -c 'import urllib.request as u; u.urlretrieve("https://bootstrap.pypa.io/get-pip.py", ".venv/get-pip.py")' && \
       .venv/bin/python3 .venv/get-pip.py -q; then
      rm -f .venv/get-pip.py
    else
      rm -rf .venv
      echo "Could not create the private environment (is this computer online?)." >&2
      echo "On Ubuntu/Debian you can also run:  sudo apt install python3-venv" >&2
      exit 1
    fi
  fi
fi

# Every run also upgrades yt-dlp, which YouTube changes break within weeks.
echo "Checking for updates (this can take up to a minute)..."
if ! .venv/bin/python3 -m pip install -q --disable-pip-version-check -U -r requirements.txt; then
  echo "Setup failed. Check that this computer is online, then run this again." >&2
  echo "If it keeps failing, delete the .venv folder here and try once more." >&2
  exit 1
fi
echo "Starting..."
# $OPTIONS is deliberately not quoted: it holds several words.
exec .venv/bin/python3 reference_resolver.py $OPTIONS "$@"
