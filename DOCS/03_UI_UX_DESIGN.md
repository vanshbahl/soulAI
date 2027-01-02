# Design: cut paper

Flat shapes, torn edges, a small set of strong paper colors. Portraits, scenes, buttons and the logo all look cut from the same stack.

## Color
| Token | Light | Dark | Use |
|---|---|---|---|
| `canvas` | `#E6EFE4` | `#0C2A20` | Background |
| `surface` | `#F9FCF7` | `#153B2E` | Cards, fields |
| `raised` | `#D3E1D1` | `#21503F` | Quiet controls |
| `ink` | `#0C2A20` | `#EDF5EA` | Text |
| `inkSoft` | `#466055` | `#A6C2B4` | Secondary text |
| `action` | `#0F4A38` | `#FFB7D0` | Main buttons, your messages |

Fixed in both: bottle `#0F4A38`, petal `#FFB7D0`, poppy `#F4452E` (always means yes), butter `#FFD054` (sparks and help), cobalt `#2F4BD8`. Each person also has a three-color poster palette.

## Type
SF only. `Font.poster` is compressed and black, for names and titles, as large as it will go. Regular SF for everything you read.

## Shape
The soulprint is the signature: avatars, fit marks, icon buttons, typing dots, the progress marker, the app icon. Poppy marks overlap.

## Motion
- Cards swing from where they're held. Crossing the line gives a tap, and the stamp snaps to size.
- The match: two shapes accelerate in, collide, and merge into one outline. Haptics, confetti and lettering share one clock (`MatchTiming`).
- Profiles grow out of the card that was tapped and fold back into it.
- Reduce Motion swaps all of this for short fades.

## Words
Plain and short, sentence case. Buttons say what they do. Empty screens say what to do next.
