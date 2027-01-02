# Redesign report

Scores are self-assessed against Hinge, Bumble, Tinder and Raya, from rendered screens and working flows. Nobody else has rated them, and the app hasn't run on an iPhone or in the simulator yet. Only the first and last versions were scored; the rounds in between were reviewed and fixed without scores.

| Area | Before | After | Why it moved |
|---|---|---|---|
| Onboarding | 4.5 | 9.0 | Each answer reshapes your soulprint, and the end shows who fits. Was a form. |
| Discover swipe | 4.0 | 8.5 | Real card physics, spark, undo, filters. Buttons no longer hit the tab bar. |
| Match moment | 4.0 | 9.0 | Two shapes collide and merge, then you write right there. Not every like matches. |
| Chat | 4.5 | 8.5 | Ten voices, no repeats, reactions, read states, help in three tones. |
| AI coach | 3.5 | 8.5 | Opens with whose move it is, quotes the real chat, drafts go straight in. |
| Profile | 3.0 | 8.5 | Editable, tunable shape, bio redraft, photo, appearance, reset. |
| Motion | 3.5 | 8.5 | One match clock, profiles grow out of cards. Haptics not yet felt on a phone. |
| Visual identity | 4.0 | 9.0 | One idea everywhere: cut paper and the soulprint. Was cream, serif and coral. |

## Found and fixed between rounds
- The match scene was pushed off the right edge.
- Undo brought the card back in data but not on screen.
- The open profile left a gap above the portrait, and posters cropped faces.
- "Yes, count me in" was read as a compliment, and a story about a weekend as a date invitation.
- The coach gave the same answer to three different starters when nobody was picked.
- The pass button and close button disappeared in dark mode.

## How it was checked
89 checks, all passing, on a macOS build of the same sources: simulated drags, clicks and typing through onboarding, swipe, undo, spark, like, profile, chat and coach, plus filters, reply variety, saving, relaunch and reset. Main screens were also rendered at 375x667 and 440x956.

## Not checked
- A build in Xcode, the simulator, and haptics.
- The iOS-only code paths (colors, haptics, keyboard dismissal) and the three previews. They were read, not compiled.
- Picking a photo, the reaction bar, the unmatch dialog and the match toast on screen.
- Onboarding in dark mode after the first step.

## Screens
Rendered from the macOS build at iPhone size. These are not simulator screenshots.

Before:
![Before](screenshots/before-overview.png)

After:
![After](screenshots/after-overview.png)

Full size, including dark mode: [screenshots/after](screenshots/after)
