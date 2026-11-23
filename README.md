# CyberBane MADMAX - Nomad Expansion

An expansion for [Cyberbane](https://github.com/tfthushaar/CyberBane) that takes it out into the Badlands. The Nomad
Nations keep a standing with you, the raffen are everybody's enemy, and work comes to you on the road: corporate
convoys to stop, nomad camps under raid, downed AVs, trucks to ride with and outcasts to hunt. Say yes, and it is a
promise.

**Version 0.1.0**, the first release. Needs **Cyberbane 2.7.5** or later. Works on Cyberpunk 2077 **2.5** and **2.31**,
like Cyberbane. What changed in each version: [CHANGELOG.md](CHANGELOG.md).

## What it does

- **The Nations notice you.** The Snake Nation, MetaCorp, the Jodes and Thelas each keep a standing with you, shown on
  Cyberbane's Gangs page beside the gangs. They never send anybody after you. A nation that dislikes you stops giving
  you work, and one that trusts you brings you the big jobs.
- **Where you came from counts.** A Nomad starts out known to every nation. A Corpo starts a little cold.
- **Raffen are everybody's enemy.** Every Wraith you kill raises your standing a little with every nation, once the fight
  is over and word has gone round the fires. Every Aldecaldo you kill lowers it.
- **Work on the road.** While you are out in the Badlands, the Nations, the Aldecaldos and Dust (Cyberbane's Badlands
  broker) text you with work, one job at a time:
  - **Convoy raids.** Biotechnica, Militech, Arasaka and Kang Tao freight on the Badlands roads. Be where it sets off at
    the time you are given, stop it, and its cargo is yours.
  - **Fire at the camp.** Wraiths raid a nomad camp, and the Aldecaldos ask you to come. Their people fight beside you.
    Once your name carries, a second wave comes, led by one of the raffen's heavies.
  - **Falling stars.** A corporate AV comes down in the hills. Get there before the raffen picking at it and the
    corporation's recovery team, and take the black box. Then decide who gets it.
  - **Long hauls.** Ride with a nomad truck through raffen country and get it where it is going.
  - **Raffen hunts.** The Aldecaldos put a price on one of your Wraith Rivals, and tell you why the clan cast them out.
    Only your own kill is paid.
- **The Nomad Code.** Saying yes to a job is a promise. Keep it, and whoever asked thinks better of you. Try and fail, and
  they know you tried. Say yes and never come, and every nation hears about it.
- **The Share.** A nation that tips you off to a convoy wants a share of what it was worth. Pay it, and it goes on your
  name. Keep it for three days, and it counts as stealing from the clan.
- **Two nations, one job.** Sometimes another nation wanted the job you took, and says so. Carry it anyway and they cool
  towards you for a while, never further than neutral.
- **On the Hub.** Two cards on Cyberbane's Gangs page: **The Nations** shows where you stand with each nation and the
  work each one brings, and **The Road** shows the job you are on, what you have done so far and any Share you owe.

## Requirements

Install these first:

- [Cyberbane](https://www.nexusmods.com/cyberpunk2077/mods/35847) **2.7.5** or later, with everything it needs
  (RED4ext, redscript, Codeware). With Cyberbane 2.7.4 the Nations work, but no work comes on the road.

Recommended: [Mod Settings](https://www.nexusmods.com/cyberpunk2077/mods/4885), to change MADMAX's settings. Without it,
MADMAX runs on its defaults.

## Install

**Vortex:** add the zip with "Install From File", enable it and Deploy.

**By hand:** extract the zip into your Cyberpunk 2077 folder (the one with `bin` and `r6`). The scripts end up in
`r6\scripts\CyberbaneMadmax\`, beside Cyberbane's. To update, extract the new zip over the old one.

To uninstall, delete `r6\scripts\CyberbaneMadmax` or disable the mod in Vortex. Your Cyberbane progress is not touched.
MADMAX's own progress lives in your saves: a save made while MADMAX is removed loses it.

## How to play

- **Getting work.** Go out to the Badlands. The first offer comes after a while. Each one is a text from whoever is
  asking, with two answers in the thread: yes is a promise, no is just no. The time and the place are in the text, and
  the place goes on your map.
- **Convoys and hauls.** Be at the place where it sets off before the time in the text. When it rolls, it is on your map.
  Stop a convoy any way you like: shoot the tyres, take out the driver, hack it. Its people get out and fight when it
  stops, and its cargo is left on the ground where the lead truck stopped. A convoy you never meet carries on without
  you. For a haul, stay near the truck until it gets there.
- **Camp raids and downed AVs.** Get there by the time on your map. Turn up early and you will see it start.
- **Raffen hunts.** Find the Rival the way you find any Rival in Cyberbane: their file on the Hub, word on the street,
  buying where they are hiding.
- **Paying the Share.** Answer the nation's text, or pick **The Road** on the Hub's Gangs page and press
  **Pay the share**.
- If Cyberbane's **Where messages go** is not set to the phone, offers still come, but as plain messages with nothing to
  answer. The job goes ahead and you have promised nothing.

## Settings

Everything is under **Mod Settings > CyberBane MADMAX**.

- **General:** **MADMAX on**, and **Texts from the road** (turn it off and nothing changes except the texts).
- **The Nations:** **The Nations notice you**, **Raffen are everybody's enemy**, **Nomad blood**, and
  **How much the Nations care**, which makes their standing move further or less far.
- **Work on the road:** **Work on the road** on or off, **How often work comes**, and each kind of job on its own:
  **Convoy raids**, **Camp raids**, **Raids mostly at night**, **Downed AVs**, **Long hauls**, **Raffen hunts** and
  **The Share**.

Cyberbane's own switches apply to MADMAX as well: turn Cyberbane off and MADMAX stops too, and **Where messages go**,
**How much you hear** and **Freeze reputation** all reach it. Switch off the Aldecaldos or the Wraiths under Cyberbane's
**Factions** and the work that needs them stops coming.

## Compatibility

- **The story comes first.** Nobody and nothing is put in the world during a story mission, a scene or a job, near any
  objective, in safe areas, or while you have police stars; a job waits, or carries on without you. The story's own
  Aldecaldo camp and every nomad the story knows are never used.
- **They Will Remember and Night City Remembers:** when one of them decides how the Aldecaldos and the Wraiths feel about
  you, MADMAX goes by it, through Cyberbane.
- Everything Cyberbane works with, MADMAX works with: it places nobody itself. Every person, car and crate it puts in
  the world comes through Cyberbane, under Cyberbane's limits.

## Reporting a bug

Open an issue on this page with your game version, your Cyberbane and MADMAX versions, your list of mods, and what you
were doing. With Cyber Engine Tweaks installed, send `bin\x64\plugins\cyber_engine_tweaks\gamelog.log`: MADMAX's lines
start with `[MADMAX]`, and Cyberbane's are in the same file.

## Credits

Built on [Cyberbane](https://github.com/tfthushaar/CyberBane), RED4ext (WopsS), redscript (jac3km4), Codeware (psiberx)
and Mod Settings (jackhumbert).

## Legal

Free, non-commercial fan mod, never sold or paywalled. Not affiliated with or endorsed by CD PROJEKT RED; Cyberpunk 2077
is a trademark of CD PROJEKT S.A. The name is a nod to the Mad Max films; the mod has no connection to them or to their
owners, and nothing in it is taken from them. MIT License (see `LICENSE`). It bundles no game files and no files from
other mods.
