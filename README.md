# YouFixIt

A small face in your menu bar that notices when your Mac is struggling and offers one safe button.

**[getyoufixit.vercel.app](https://getyoufixit.vercel.app)** · free forever, a gift to the community. The site's source is in `site/` (built from `web/` with `node web/build.mjs`).

It watches quietly. When something you are not using is weighing the Mac down, the pebble turns green and shows how many things it found; amber means the Mac is struggling right now. Open it, read the plain-words list, press **Tidy up**. Apps it closes can be reopened with **Undo** for a minute, and anything it clears from disk goes to the Trash first.

**Tidy up** acts on: apps untouched for an hour with no window open and nothing going on inside them, Docker Desktop or OrbStack with no containers running, iPhone simulators nothing is using, dev servers in any language (Node, Bun, Deno, PHP, Python, Ruby) left behind by finished coding sessions with nobody connected (small ones share a row), idle Gradle and Kotlin build daemons, headless test browsers, Homebrew services nothing is connected to (stopped and taken off the login list; Undo puts them back), old npx downloads, Claude Code's scratch folders from sessions that ended days ago, Xcode build and preview caches, download caches of developer tools (npm, pnpm, Yarn, pip, Homebrew, CocoaPods, Gradle, Maven, Go, Cargo, Bun), caches left behind by removed apps, old installers in Downloads, and unusable simulators.

**Good to know** explains the rest, and most rows there come with a button of their own for when you decide: Stop a database or program a coding session left running, a busy program, or a Homebrew service that is in use; Quit a menu bar app holding memory, or an app that has kept the Mac awake for an hour; quit the Dock apps you haven't touched for ten minutes from the Memory row, which also says how much memory is in use, whether that is normal, and which apps hold the most; Move a big app cache, a tool folder that needs reinstalling, or Claude Code worktrees nothing has touched for a day to the Trash (merged ones, ones that still hold local files such as an .env, and unmerged ones whose branches keep the commits; never selected for you, because a Claude session may still use one); Skip a Time Machine backup; open the Restart window after a long uptime; Empty the Trash; remove an old simulator or test iPhone. Nothing there is ever selected for you, and the buttons that delete for good ask first, right in the row. Spotlight and Photos indexing, software updates, browsers with many tabs, open Claude coding sessions, virtual machines, thermal throttling, apps that open at login and worktrees with uncommitted changes are only explained, with a link to where you can act.

**Ask Claude** is on every row (the sparkle that shows on hover, next to Keep or Hide) and in the footer for everything at once. It opens a new Claude chat, in the Claude app or on claude.ai, with the question already written: what the thing is, what YouFixIt's button would do, and the folders or command lines behind it, so Claude can tell you whether it is safe to let go. Everything listed goes along; if that is more than a link can carry, the full question is copied and the chat tells you to paste it. Your home folder shows as ~, and anything that looks like a password or a token is blanked out. Claude only gets the question; nothing on the Mac changes until you press one of YouFixIt's own buttons.

It never force-quits, never deletes anything on its own, never touches anything owned by macOS or another user, never closes what is in front of you, playing audio or showing a dialog, never stops something busy with CPU or disk work unless you press that row's own button, and never moves a folder something wrote into in the last ten minutes.

## Build

Needs Xcode 26 or newer.

```bash
./build.sh install        # universal release build, ad-hoc signed, installed to /Applications and opened
swift build               # debug build for iteration
.build/debug/YouFixIt --selftest           # rules, safety, spike detector, nudge budget, disk rows, wording
.build/debug/YouFixIt --scan --window 60   # watch this Mac from the terminal; N shrinks the idle thresholds
.build/debug/YouFixIt --scan --window 60 --apply ID --then-undo   # run one row's action, then take it back
.build/debug/YouFixIt --scan --window 60 --explain PID            # why a process is, or is not, a row
.build/debug/YouFixIt --scan --window 60 --ask all                # the question Ask Claude would send, printed
.build/debug/YouFixIt --mock heavy         # run the UI on a fixture
.build/debug/YouFixIt --snapshot snapshots # render every state to PNG, light and dark
./build.sh dmg                             # dist/YouFixIt.dmg
./build.sh release                         # Developer ID signed, notarized, stapled
```

macOS 14.4 or newer. Not sandboxed: it has to see other processes to help with them. No network, no account, no analytics: Ask Claude hands its question to the Claude app or to claude.ai in your browser, and YouFixIt itself never goes online.
