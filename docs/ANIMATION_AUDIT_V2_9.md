# Animation audit — V2.9

| Animation | Status | Notes |
| --- | --- | --- |
| Wheel spin / reveal | Implemented | SoloWheel + multiplayer wheel |
| Card entrance | Implemented | `animate-card-enter` / Arena `animate-slide-up` |
| Image reveal | Implemented | ItemImage skeleton → fade |
| Price increment pulse | Implemented | Arena `pricePulse` |
| Leading bidder highlight | Partial | Highest bidder shown; strip highlight enhanced via price pulse |
| Countdown ring colours | Implemented | Lime → amber ≤10s → red pulse ≤5s |
| Budget deduction | Implemented (paid only) | BudgetMeter; free picks do not animate deduction |
| Item sold / FREE PICK | Implemented | SOLD / FREE PICK flash |
| Item → squad highlight | Implemented | Brief slot highlight (no gameplay delay) |
| Protected shield consume | Implemented | PassShields count update |
| Item skipped | Implemented | ITEM SKIPPED toast + meme |
| Free allocation | Implemented | FREE label + gold-ish flash path + meme |
| Squad completion | Implemented | Squad locked toast/meme |
| Bidding war | **New** | Subtle banner when ≥2 distinct bidders |
| Voting / winner / confetti / trophy | Implemented | RoundResults + FinalResults |
| Arena reactions | **Enhanced** | Fire / Laugh / Skull / Shock strip (rate-limited RPC) |
| Contextual memes | **Extended** | ABSOLUTE STEAL, FREE REAL ESTATE, etc. |

All animations remain presentation-only and do not delay RPCs.
