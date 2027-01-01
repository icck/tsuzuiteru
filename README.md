<img src="Icon/icon.png" width="160" alt="A watering can watering a grid of green squares">

# tsuzuiteru

English | [日本語](README.ja.md)

> 草、続いてる？ (Is your grass still growing?)

A Mac app that grows your GitHub contribution streak in the menu bar.

```
🌿 12
```

All you see is a plant and a number. Keep going and it grows. Slack off and it withers.

*Tsuzuiteru* (続いてる) means "still going". The app's menu is in Japanese only.

## Features

- Shows your current streak in the menu bar, as a plant that grows through 6 stages
- Withers to `🥀` until you make today's first contribution
- Remembers your previous streak with a grave
- Checks every 10 minutes through the GitHub CLI. The app never holds a token
- Read-only, with no external libraries

## Requirements

- macOS 13 or later
- [GitHub CLI](https://cli.github.com/) (`gh`), logged in to github.com
- Xcode or the Command Line Tools (only for building)

```sh
brew install gh
gh auth login
xcode-select --install
```

## Installation

```sh
git clone https://github.com/icck/tsuzuiteru.git
cd tsuzuiteru
./build.sh
mv Tsuzuiteru.app /Applications/
open /Applications/Tsuzuiteru.app
```

When a plant sprouts in your menu bar, you're done.

## Usage

Click the plant to open the menu.

```
tsuzuiteru 1.1
──────────────
草生える（12日連続）                      Grass is growing (12-day streak)
「いい感じに茂ってきた。自分で言うけど」  "I'm filling out nicely, if I do say so myself"
──────────────
今日の水やり   3回                        Watered today: 3 times
🪦 先代の草    享年 37日                  Previous grass: died aged 37 days
最後に確認     21:30                      Last checked: 21:30
──────────────
今すぐ確認                                Check now
GitHub を開く                             Open GitHub
ログイン時に起動                          Launch at login
終了                                      Quit
```

The English is only here to explain. It doesn't appear in the app.

To use it every day, click the plant and choose 「ログイン時に起動」 (Launch at login).

## Stages

In Japanese, the green squares on GitHub are called 草 (*kusa*, "grass"). 草 is also internet slang for "lol". This app grows one as the other.

| Streak | Menu bar | Title | Meaning |
|---|---|---|---|
| 0 days | `🟫 0` | 草も生えない | "Not even grass grows": not even funny |
| 1–6 days | `🌱 3` | 草 | "Grass": lol |
| 7–29 days | `🌿 12` | 草生える | "Grass is growing": lmao |
| 30–99 days | `🌾 45` | 大草原 | "Vast grassland": ROFL |
| 100–364 days | `🌳 120` | 草超えて森 | "Beyond grass, a forest" |
| 365+ days | `🦜 365+` | 森超えてアマゾン | "Beyond forest, the Amazon" (it stops counting) |

## Rules

1. **Once grass grows, today's watering is done.** It counts the way GitHub does, so opening PRs and issues counts as well as commits. If today is still at zero, any stage shows as `🥀 12`. One contribution brings it back
2. **When it dies, it gets a grave.** After a streak breaks, the previous one is listed with its age at death

## What the grass says

The grass does the talking. The bigger it gets, the bigger its ego.

| Stage | Line | Meaning |
|---|---|---|
| 草 | 「は、生えました…！」 | "I-I sprouted…!" |
| 草生える | 「いい感じに茂ってきた。自分で言うけど」 | "I'm filling out nicely, if I do say so myself" |
| 大草原 | 「見渡すかぎり、俺」 | "As far as the eye can see: me" |
| 草超えて森 | 「最近、鳥が住みはじめた」 | "Birds have started moving in lately" |
| 森超えてアマゾン | 「地球の酸素、だいたい俺」 | "Earth's oxygen? Mostly me" |
| Nothing yet today | 「水、まだ？」 | "Water? Anytime now?" |
| 草も生えない | 「（土です）」 | "(I am dirt)" |

## Troubleshooting

- **You committed, but it still shows `🥀`**: GitHub mostly counts commits that reach the default branch. Commits on an unmerged branch may not count. Updates can also be delayed
- **You're online, but it still shows `📡`**: check your connection, and check your login with `gh auth status`

## Network use

**The app runs `gh` only at launch, every 10 minutes after that, when the network comes back, and when you choose 「今すぐ確認」 (Check now).**

- That's about 6 times an hour. The GitHub API allows 5,000 points an hour, and each check uses 1
- It doesn't run while the Mac is asleep or offline
- It gives up if there's no reply within 30 seconds
- All it sends is a request for your daily counts over the past year. All it receives is dates and counts. It never sees repository names or code
- It only reads. It never writes anything to GitHub

**When you're offline or a check fails, it shows only `📡`.** It won't show a number while it doesn't know the real one. Click to see which of the two it is. It checks again as soon as you're back online. After a failed check, the plant returns the next time a check succeeds.

## How it works

- Written in Swift only, with no external libraries
- Gets its data through the GitHub CLI (`gh`). The app never holds a token
- Days are split by your Mac's clock
- The streak is counted from the past year of data. If today is at zero but the streak ran through yesterday, it isn't treated as broken

## Development

Stages and lines are in the table in `Sources/Grass.swift`. Run the tests after changing them.

```sh
./test.sh
```

The source image for the icon is `Icon/art.png` (made with an image generation AI). If you change it, rebuild the icon before building the app.

```sh
./Icon/draw.sh
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for bug reports and pull requests.

## What it won't do

- Notifications, a settings screen, rankings, payments, sound effects
- Automatic commits (those are plastic flowers)

## License

[MIT](LICENSE)
