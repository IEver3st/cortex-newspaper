# Changelog

## 1.0.0 (2026-11-11)

First release.

- Take the Los Santos Meteor from any newspaper stand in the city. Carry it, read it, throw it at someone, or put it in your pocket and take it out later with `/newspaper`.
- Aim a throw with right click and the paper lands where the crosshair points.
- Page turns use GTA's own paper sounds, at the game's SFX volume. `Config.Reading.sound = false` turns them off.
- A six-page tabloid with 3D page turns, corner dragging and zoom: front page, City, People, Business, Weather & Stars and Classifieds.
- A new seeded edition every day at the server hour you choose. Every copy keeps the edition it was taken with.
- A "Spotted" halftone photo of your character on the People page.
- Classified ads written by players, with a clip-out coupon to place one.
- Letters to the editor. Players write in from the People page; staff print or spike each one.
- Stop Press: staff replace the lead story from inside the paper, and every player gets a notice with the headline.
- Wire desk exports (`fileBlotter`, `fileStory`, `fileNotice`, `unfile`) and a server event, so other resources can put arrests, stories and wanted or missing notices in the paper.
- Today's circulation on the front page.
- `/newsroom` for staff, in game or from the server console.
- No framework, database or other resource required. Character names from Qbox when it runs; prompts, notices and the accent colour from cortex-lib when it runs.
