# SoulAI

A dating app in SwiftUI where everyone has a shape. Six answers cut your **soulprint**, a six-petal paper shape, and the app shows how it overlaps with other people's.

![Screens](DOCS/screenshots/after-overview.png)

## Run it

1. Open `SoulAI.xcodeproj` in Xcode 16 or later.
2. Pick an iPhone simulator (iOS 17 or later) and press Cmd+R.

Debug builds accept launch arguments for jumping straight to a filled-in state:

| Argument | Opens |
|---|---|
| `-demo` | Sample profile with three matches |
| `-demo -tab coach` | A tab: `discover`, `matches`, `chats`, `coach`, `you` |
| `-demo -chat Maya` | A chat |
| `-demo -match Maya` | The match moment |
| `-demo -profile Theo` | A full profile |
| `-demo -dark` | Dark mode |

## What's inside

- **Discover**: cards you throw. They swing from where you grab them, arm at a threshold, and can be undone. Swipe up to send a spark.
- **Matches**: who likes you, who you matched with, who you're waiting on.
- **Chats**: each person answers in their own voice. Three suggested replies, or your draft reworded three ways.
- **Coach**: reads your chats, tells you whose move it is, and drafts something you can send.
- **You**: edit everything, tune your shape, redraft your bio, pick an appearance, erase it all.

Everything runs on the phone. There is no server, account, network call or language model: replies, coaching and scores are rules. State is saved in UserDefaults. People and their portraits are made up and drawn in code.

## Docs

[Product](DOCS/01_PRD.md), [technical](DOCS/02_TRD.md), [design](DOCS/03_UI_UX_DESIGN.md), [flow](DOCS/04_APP_FLOW.md), [future backend](DOCS/05_BACKEND_SCHEMA.md), [status](DOCS/06_IMPLEMENTATION_PLAN.md), [redesign report](DOCS/07_REDESIGN_REPORT.md)

## License

Copyright (C) 2026 Vansh Bahl

Licensed under the GNU Affero General Public License, version 3 only (AGPL-3.0-only). See [LICENSE](LICENSE).
