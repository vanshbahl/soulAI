# Technical

- Swift 6 language mode, SwiftUI, iOS 17+, iPhone portrait.
- Observation (`@Observable`), MVVM, one shared `AppState`.
- No third-party packages.

```
SoulAI/
  SoulAIApp.swift      Entry point, saves when the app leaves the foreground
  Theme/               Colors, spacing, motion, haptics
  Art/                 Soulprint shape, portraits and scenes, all drawn in code
  Models/              Codable value types
  Services/            Compatibility, replies, coaching, bios, saving
  MockData/            Ten people and eight starter portraits
  Navigation/          AppState, root and tab views, shared hero namespace
  Components/          Buttons, pills, tab bar, poster, avatars
  ViewModels/          One per screen
  Views/               Screens
```

## State
`AppState` owns everything that is saved (profile, decisions, conversations, coach history, filters, appearance) and what is on screen. Changes are written to UserDefaults as one JSON snapshot, debounced by 0.4 s, and again when the app goes to the background. `PersistenceStore.inMemory` is for previews.

## Mock intelligence
| Engine | In | Out |
|---|---|---|
| `CompatibilityEngine` | Two soulprints, interests, intentions | Score from 50 to 99, reasons, openers |
| `ReplyEngine` | Message, person's voice, history | One or two replies, never repeated in a chat |
| `CoachEngine` | Question, conversation | Advice, drafts, follow-ups, whose move it is |
| `BioWriter` | Profile, tone | Short bio |

All four are deterministic rules. `AppState.pace` scales every simulated delay, so tests can run fast.

## Hero transition
Cards and tiles call `heroSource(id, open:)`. `MatchDetailView` follows that source's frame, then a full-screen target, through one shared namespace.
