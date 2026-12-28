# Let go

A short, abstract browser game about human history, played around a single fire.

Each age teaches your hand a gesture. The only way forward is to let go of it, so the world can do it for you. Each age is shorter than the last.

It takes about four minutes. Play it with sound, and play it once before reading the code.

## Play

Open `index.html` in a browser. There is nothing to install or build.

It works with a mouse, touch, or by holding the space bar.

## Start at a later age

Add `?age=` to the address to skip ahead, for example `?age=5` or `?age=engines`. This is meant for testing.

It takes a number from 1 to 9 or a name: `fire`, `blades`, `farming`, `writing`, `engines`, `computers`, `networks`, `phones`, `ai`. The parts after that are `allow`, `silence`, `epilogue` and `last`.

## How it is made

Everything is in `index.html`: one canvas, plain JavaScript, and sound with Web Audio. The recordings in `audio/` are by Eileen. Sounds that are not recorded yet are generated, and so is any recording that cannot be loaded, for example when you open the file directly instead of through a web server.

The original recordings are large and not in the repository. `prepare-sounds.sh` trims and compresses them from `sounds/` into `audio/`.

The only thing loaded from outside is two Google Fonts, and the game falls back to system fonts offline.

If you want to change something, start here:

| What | Where |
| --- | --- |
| The ages: names, dates, words, colours | `AGES` |
| What AI asks for, then stops asking for | `LAST`, `answer` |
| The epilogue script and its timing | `BEYOND` |
| How long the line after each age stays | `LINGER` |
| What the player does in each age | `WORK` |
| Tapping to skip near the end | `tap` |
| The final chart and what it turns into | `chart`, `grow` |
| How each ring is drawn | `DRAW` |
| The sound of each age | `VOICE` |
| How loud each recording plays | `DRONE`, `FIRE` and the rest of that line |

Finished rings are kept as images instead of being redrawn every frame. Without that, the fastest section stutters.

The dates are approximate. Fire comes before tools for the sake of the story, although simple stone tools are older.

The ember at the start and the last fire were inspired by Ram Dass's words in "Sit Around the Fire" by Jon Hopkins, with East Forest (2021). None of the text or music is used here.

Made by Timo and Claude, at the end of 2026.
