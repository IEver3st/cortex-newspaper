# Cortex Newspaper

[![Cortex Newspaper](https://raw.githubusercontent.com/IEver3st/gsd-tebex-media/main/heroes/newspaper.jpg)](https://gsdmods.com/scripts/cortex-newspaper?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper)

**[Download Latest Release (v1.0.0)](https://github.com/IEver3st/cortex-newspaper/releases/latest)** · [Product Page](https://gsdmods.com/scripts/cortex-newspaper?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) · [All 36 Cortex Scripts](https://gsdmods.com/scripts?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) · [Docs](https://gsdmods.com/docs?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) · [Discord](https://discord.com/invite/gsdmods)

> **Free direct download — no Tebex checkout or Asset Escrow required.** Download the ready-to-drop `cortex-newspaper-1.0.0.zip` from [GitHub Releases](https://github.com/IEver3st/cortex-newspaper/releases/latest) and extract `cortex-newspaper` into your FiveM `resources/` folder.

A free, standalone newspaper for FiveM. Take a copy of the Los Santos Meteor from any newspaper stand in the city, carry it, read it, throw it at someone, or put it in your pocket for later.

The paper opens as a real six-page broadsheet. Pages turn in 3D and bend as they go. You can drag a corner to turn it by hand, and zoom in with the mouse wheel to read the small print.

## What's in the paper

A new edition goes to press every day at a server hour you choose. Every player gets the same edition that day, and each copy keeps the edition it was taken with.

1. **Front page.** The lead story, two shorts, an index of the inside pages and how many players took a copy today. Staff can replace the lead with a Stop Press from inside the paper, and every player gets a notice when one goes out.
2. **City.** City news, the police blotter, corrections, and wanted and missing notices.
3. **People.** A "Spotted" photo of you, printed from your character in halftone, with where and when you picked the paper up. Letters to the editor, which players can write themselves.
4. **Business.** The BAWSAQ close, a stock of the day with a chart, a business story and the day's business briefs.
5. **Weather & Stars.** The weather right now in your game world, a four-day forecast and horoscopes.
6. **Classifieds.** Ads written by players, with house ads filling the rest of the page. Clip the coupon at the bottom of the page to place your own. It appears in every copy until it expires.

Other resources can file blotter lines, stories and notices into the paper with the exports under **Wire desk**, so arrests, business openings or a missing person can show up in the next copy anyone takes.

All the writing is original and set in GTA's world (Cluckin' Bell, Pisswasser, Vinewood, Maze Bank and so on). There are no real brands.

## Requirements

- Game build **2802** or newer for the `w_am_papers_xm3` paper bundle from Los Santos Drug Wars. The paper in your hand is the bundle's own throwable weapon (`WEAPON_ACIDPACKAGE`), so GTA's grip and idle animations hold it. On older builds the script attaches a plain paper prop instead.
- If your inventory or anticheat removes weapons it didn't hand out, allow `WEAPON_ACIDPACKAGE` or set `Config.Props.weapon = false`. A removed paper goes back in the pocket.
- **OneSync** for throwing papers that other players can pick up. Without it, thrown papers are removed when they land.
- No framework, database or other resource is required.

Optional, detected at runtime:

| Resource | Used for |
| --- | --- |
| `qbx_core` | Your character name on the People page (otherwise your FiveM name) |
| `ox_target` | Stand interaction, when set in `Config.Stands.interaction` |
| `cortex-lib` | 3D prompts on stands and loose papers, notices, the controls legend, and your accent colour (otherwise native help text and feed notices) |
| `cortex-hud` | Hidden while the paper is open |

## Install

1. Put the `cortex-newspaper` folder in your `resources` directory.
2. Add it to `server.cfg`:

   ```cfg
   ensure cortex-newspaper
   ```

3. Give your staff the editor permission:

   ```cfg
   add_ace group.admin newspaper.editor allow
   ```

4. Restart the server, or run `refresh` then `ensure cortex-newspaper` in the server console.

The built interface is included in `web/dist`. You only need Bun if you change the interface (see **Editing the interface**).

## Controls

All keys can be rebound in **Settings > Key Bindings > FiveM**.

| Key | Action |
| --- | --- |
| `E` | Take a paper at a stand, pick one up off the ground, or read the one in your hand |
| `G` or left click | Throw the paper you're holding. Hold right click first to aim it where the crosshair points |
| `X` | Put the paper in your pocket |
| `/newspaper` | Take a pocketed paper out again |

While reading:

| Input | Action |
| --- | --- |
| `A` / `D`, arrow keys, Page Up / Page Down | Turn pages |
| Click the outer edge of a page, or drag a corner | Turn pages by hand |
| Mouse wheel, double-click | Zoom in and out |
| `Home` / `End` | Front page / back page |
| `Esc` or `Backspace` | Close the paper |

## Letters to the editor

Any player can press **Write in** next to the letters on the People page, write up to 280 characters and sign it. Letters wait for staff. An editor sees **2 waiting** in the same place, reads each one as it would print, and chooses **Print it** or **Spike**. Printed letters replace the paper's own letters for two days by default (`Config.Letters.lifetimeHours`), newest first. The writer sees theirs marked **Yours**.

## Staff

Players with `newspaper.editor` get these extra controls in the paper:

- **Edit front page** on the front page writes a Stop Press that replaces the lead story for the rest of the day. Every player gets a notice with the headline. **Clear stop press** removes it.
- **Pull** next to any classified ad removes it.
- **Waiting** on the People page opens the letters queue.

The same tools work as a command, from the server console or in game:

```text
/newsroom ads                                        list running ads
/newsroom pull <number>                              remove an ad
/newsroom letters                                    list letters waiting for approval
/newsroom print <number>                             print a letter
/newsroom spike <number>                             throw a letter away
/newsroom press Headline | Deck | Story text         print a stop press
/newsroom press clear                                clear the stop press
/newsroom blotter Zone | What happened               add a police blotter line
/newsroom notice wanted Name | Details | Reward      print a wanted notice
/newsroom notice missing Name | Details | Reward     print a missing notice
/newsroom wire                                       list everything filed to the paper
/newsroom unfile <number>                            remove a filed item
```

## Wire desk

Other resources file into the paper from the server. Every export returns the new item's number, or `nil` and a reason (`generic`, `too_short`, `too_long`, `blocked`, `disabled`). Filed items show up in every copy taken after that, and leave the paper when their time runs out.

```lua
-- A line in the police blotter (City page). Up to 200 characters.
exports['cortex-newspaper']:fileBlotter({
    zone = 'Mission Row',
    text = 'A man was arrested after trying to pay a parking ticket with a parking ticket.',
})

-- A story. section = 'city' (default) runs it on the City page;
-- 'business' prints its headline and first paragraph under In brief.
exports['cortex-newspaper']:fileStory({
    section = 'city',
    kicker = 'Downtown',              -- optional, up to 24 characters
    headline = 'Pacific Standard Vault Found Open, Nothing Missing',
    deck = 'Staff arrived Monday to a wide-open vault.',   -- optional
    byline = 'Meteor staff',          -- optional
    body = { 'First paragraph.', 'Second paragraph.' },   -- or one string with line breaks
    hours = 24,                       -- optional, 1 to 168
})

-- A wanted or missing notice (City page, up to two at a time).
exports['cortex-newspaper']:fileNotice({
    kind = 'wanted',                  -- or 'missing'
    name = 'Trevor "Tow" Haskins',
    text = 'Wanted for questioning over eleven towed cars.',
    reward = '$5,000',                -- optional
    hours = 48,                       -- optional
})

-- Take something back out.
exports['cortex-newspaper']:unfile(number)
```

Resources that only trigger events can use `TriggerEvent('cortex-newspaper:file', 'blotter' | 'story' | 'notice', data)` with the same fields. It is a server event; clients cannot file into the paper.

The newest items come first. The City page holds three stories and five blotter lines, and the paper's own content fills whatever filed items leave free.

## Configuration

Everything is in `config.lua`, with a comment on each option. The ones people change most:

| Setting | Default | Notes |
| --- | --- | --- |
| `Config.Paper.name` | `Los Santos Meteor` | Also `motto`, `price` and `city` |
| `Config.Paper.pressHour` | `5` | Server hour when a new edition comes out |
| `Config.Paper.temperature` | `fahrenheit` | Or `celsius` |
| `Config.Paper.circulation` | `true` | Copies taken today, on the front page |
| `Config.Stands.interaction` | `prompt` | `prompt` or `ox_target` |
| `Config.Props.weapon` | `WEAPON_ACIDPACKAGE` | `false` holds an attached prop instead of the weapon |
| `Config.Throw.enabled` | `true` | Also `speed`, `range` (how far aimed throws reach), `perPlayer` and `worldLimit` caps, and `lifetime` |
| `Config.Classifieds.cooldownMinutes` | `30` | Per player. Also `maxLength`, `maxActive`, `lifetimeHours`, `blockedWords` |
| `Config.Letters.enabled` | `true` | Also `maxLength`, `cooldownMinutes`, `lifetimeHours`, `maxPending` |
| `Config.Wire.hours` | `24` | How long filed lines and stories stay in print. `noticeHours` for notices |
| `Config.Newsroom.ace` | `newspaper.editor` | The permission staff need |
| `Config.Newsroom.newsflash` | `true` | Tell every player when a stop press is printed |
| `Config.Reading.headshot` | `true` | Your portrait on the People page |
| `Config.Reading.sound` | `true` | Page turn sounds. They are GTA's own, so the game's SFX volume sets how loud |
| `Config.Locale` | `en` | `auto` follows the `ox:locale` convar |

`Config.Classifieds.blockedWords` also applies to letters and filed items.

Classified ads, letters, filed items, the stop press and today's circulation are saved to `newsroom.json` inside the resource folder, so the paper needs no database. Delete that file to clear them.

### Prop positions

The weapon needs no positioning. If the reading paper, or the held prop with `Config.Props.weapon = false`, doesn't sit right in a custom ped's hand, set `Config.Debug = true`, hold or read a paper, and adjust it live with F8:

```text
newspaper_offset held x y z rx ry rz
newspaper_offset reading x y z rx ry rz
```

Each call prints a line you can paste into `Config.Props`.

### Translations

Copy `locales/en.lua` to a new file such as `locales/de.lua`, translate the strings, and set `Config.Locale = 'de'`. Missing strings fall back to English. The stories themselves live in `server/stories.lua`.

## Editing the interface

The reader is Svelte 5 and TypeScript, built with Vite and Bun.

```sh
cd web
bun install
bun run dev      # browser lab at http://localhost:5191
bun run check    # type check
bun run build    # writes web/dist
```

The browser lab runs the real interface against a sample edition, with no game needed. Add `?scene=editor` to see the staff tools, `?live=1` for a busy server with filed stories, notices and readers' letters, or `?bg=bright` for a daytime backdrop.

Remove `web/node_modules` before you upload the resource to a server.

## Credits

Made by GSDMODS / Cortex. Free to use on any server.

Fonts are League Gothic, PT Serif and Barlow Condensed, all under the SIL Open Font License 1.1. The licences are in `licenses/`. Page sounds are GTA's own. The paper texture and halftone screen are generated by `tools/gen_assets.py`.

## More from Cortex

Cortex Newspaper is free and stays free. All 36 Cortex scripts share one free library ([`cortex-lib`](https://github.com/IEver3st/cortex-lib)) and one consistent UI, with native cross-script integrations and zero conflicts.

### Flagship Paid Suites & Scripts

| Police & Tactical | Economy & World | Core UI & Vehicles |
| --- | --- | --- |
| [**Cortex MDT**](https://gsdmods.com/scripts/cortex-mdt?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): Full police MDT + Dispatch included free | [**Cortex Banking**](https://gsdmods.com/scripts/cortex-banking?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): 4 banks, rebuilt 3D ATMs, cards, credit scores & loans | [**Cortex HUD**](https://gsdmods.com/scripts/cortex-hud?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): HUD Studio with Cortex, Lore Friendly & VI layouts |
| [**Cortex PolCam**](https://gsdmods.com/scripts/cortex-polcam?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): FLIR helicopter camera with tracking & ground link | [**Cortex Vending**](https://gsdmods.com/scripts/cortex-vending?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): Player-owned vending machines with 105 3D products | [**Cortex Handling**](https://gsdmods.com/scripts/cortex-handling?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): Live in-game vehicle handling editor & exporter |
| [**Cortex Dispatch**](https://gsdmods.com/scripts/cortex-dispatch?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): Live alerts, unit routing & panic calls | [**Cortex Caseboard**](https://gsdmods.com/scripts/cortex-caseboard?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): Detective corkboards with red strings & 18 card types | [**Cortex Multicharacter**](https://gsdmods.com/scripts/cortex-multicharacter?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): Character roster, dossier & ID registration |
| [**Cortex Radar**](https://gsdmods.com/scripts/cortex-radar?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): Handheld 3D police radar gun | [**Cortex Whiteboard**](https://gsdmods.com/scripts/cortex-whiteboard?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): 28 drawable boards with city maps & physics | [**Cortex Rewind**](https://gsdmods.com/scripts/cortex-rewind?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): Forza-style vehicle rewind in FiveM |
| [**Cortex Arges**](https://gsdmods.com/scripts/cortex-arges?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) · [**Radio**](https://gsdmods.com/scripts/cortex-radio?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) · [**SceneKit**](https://gsdmods.com/scripts/cortex-scenekit?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) | [**Cortex Computer**](https://gsdmods.com/scripts/cortex-computer?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper): In-world playable computers & monitors | [**Cortex Chat**](https://gsdmods.com/scripts/cortex-chat?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) · [**Spawn**](https://gsdmods.com/scripts/cortex-spawn?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) · [**Emote Studio**](https://gsdmods.com/scripts/cortex-emote-studio?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) |

### Save with Bundles (One-Time or All-Access)

- [**Cortex Complete**](https://gsdmods.com/scripts/cortex-complete?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) — One-time lifetime bundle, no subscription.
- [**Cortex LEO Kit**](https://gsdmods.com/scripts/cortex-leo-kit?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) — Complete unified police stack (`MDT`, `Dispatch`, `PolCam`, `Radar`, `ALPR`, `Arges`, `Radio`, `SceneKit`, `Caseboard`, `Whiteboard`, `Flashlight`, `Binoculars`).
- [**Cortex Interface Kit**](https://gsdmods.com/scripts/cortex-interface-kit?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) — Complete core UI stack (`HUD`, `Chat`, `Spawn`, `Multicharacter`, `Loading Screen`).
- [**Cortex All-Access**](https://gsdmods.com/scripts/cortex-all-access?utm_source=github&utm_medium=readme&utm_campaign=cortex-newspaper) — Every current paid script + every future release on day one.

### All Free Cortex Scripts on GitHub

[`cortex-pause`](https://github.com/IEver3st/cortex-pause) · [`cortex-alpr`](https://github.com/IEver3st/cortex-alpr) · [`cortex-newspaper`](https://github.com/IEver3st/cortex-newspaper) · [`cortex-gunsmith`](https://github.com/IEver3st/cortex-gunsmith) · [`cortex-echo`](https://github.com/IEver3st/cortex-echo) · [`cortex-drone`](https://github.com/IEver3st/cortex-drone) · [`cortex-droneraces`](https://github.com/IEver3st/cortex-droneraces) · [`cortex-thrusters`](https://github.com/IEver3st/cortex-thrusters) · [`cortex-megaphone`](https://github.com/IEver3st/cortex-megaphone) · [`cortex-minigames`](https://github.com/IEver3st/cortex-minigames) · [`cortex-admin`](https://github.com/IEver3st/cortex-admin-releases) · [`cortex-atmrobbery`](https://github.com/IEver3st/cortex-atmrobbery) · [`cortex-vendrobbery`](https://github.com/IEver3st/cortex-vendrobbery) · [`cortex-lib`](https://github.com/IEver3st/cortex-lib)
