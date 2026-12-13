# LuLu (GPL-3.0) on macOS

LuLu is a free, open-source outbound firewall built on Apple's Network
Extension framework. It asks the first time each program tries to connect.

## Setup

1. Install from <https://objective-see.org/products/lulu.html> and approve the
   network extension in *System Settings > General > Login Items & Extensions*.
2. Choose **Allow Apple programs** and **allow previously installed** on first
   run only if you want fewer prompts. For the strictest setup, leave both off
   and answer each prompt.
3. Block analytics helpers when LuLu asks. Typical candidates: vendor
   "updater" or "crash reporter" daemons of apps you don't trust, and Adobe /
   Microsoft / Google background agents.
4. LuLu filters by program, not by domain. For domain blocking, add a DNS
   layer: `os/macos/harden.sh --hosts`, or point macOS at your AdGuard Home /
   blocky.
