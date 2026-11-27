# CyberBane MADMAX - Nomad Expansion

An expansion for [Cyberbane](https://github.com/tfthushaar/CyberBane) that takes it out into the Badlands. The Nomad
Nations keep a standing with you, the raffen are everybody's enemy, and work comes to you on the road: corporate
convoys to stop, nomad camps under raid, downed AVs, trucks to ride with, people taken by the raffen and outcasts to
hunt. Saying yes to a job is a promise.

**Version 0.1.0**, the first release. Needs **Cyberbane 2.7.5** or later; border runs, Biotechnica Flats, ways out,
kinship, titles and the multi-car caravans need **Cyberbane 2.8.1**, and a crew member from the Aldecaldos needs **2.8.2**.
Works on Cyberpunk 2077 **2.5** and **2.31**, like Cyberbane. What changed in each version: [CHANGELOG.md](CHANGELOG.md).

## What it does

- **The Nations notice you.** The Snake Nation, MetaCorp, the Jodes and Thelas each keep a standing with you, shown on
  Cyberbane's Gangs page beside the gangs. They never send anybody after you. A nation that dislikes you stops giving
  you work, and one that trusts you brings you the big jobs.
- **Where you came from counts.** A Nomad starts out known to every nation, and hears now and then from a cousin of the
  old clan. A Corpo starts a little cold, and is told so.
- **Raffen are everybody's enemy.** Every Wraith you kill raises your standing a little with every nation, once the fight
  is over and word has gone round the fires. Every Aldecaldo you kill lowers it.
- **A blood price.** Kill Aldecaldos and the family may take money instead of the grudge, once a month. Pay within two
  days and your standing with them and the Nations comes back.
- **Work on the road.** While you are out in the Badlands, the Nations, the Aldecaldo Camp and the Nomad Relay text you
  with work, one job at a time:
  - **Convoy raids.** Biotechnica, Militech, Arasaka and Kang Tao freight on the Badlands roads. Be where it sets off at
    the time you are given, stop it, and its cargo is yours. Sometimes the nation that sent you then asks you to hold
    the wreck until their truck comes, with the raffen on the way.
  - **Fire at the camp.** Wraiths raid a nomad camp, and the Aldecaldos ask you to come. Their people fight beside you.
    Once your name carries, a second wave comes, led by one of the raffen's heavies.
  - **Falling stars.** A corporate AV comes down in the hills. Get there before the raffen picking at it and the
    corporation's recovery team, take the black box, then decide who gets it.
  - **Long hauls.** Ride with a nomad truck through raffen country and get it where it is going.
  - **Ransoms.** The raffen take somebody from a camp. Pay what they ask, or go to where they are holding them and bring
    them back.
  - **Raffen hunts.** The Aldecaldos put a price on one of your Wraith Rivals, and tell you why the clan cast them out.
    Only your own kill is paid.
  - **Border runs.** While you are out near the SoCal crossing, the Jodes need a truck taken over the line, past
    Militech's company cars on the last stretch. The guards at the crossing are paid, and nobody sets you against them.
  - **Biotechnica Flats.** While you are out at the flats, Thelas pay you to break up a Biotechnica field crew and its
    hired guns.
  - **Ways out.** Somebody needs out of Night City with people after them. Ride with the truck to a camp far out.
- **Sandstorms.** In a storm the raffen raid more, corporate freight crawls, and a nation sometimes needs a truck taken
  through it.
- **Caravans.** Now and then an Aldecaldo caravan, two or three of the clan's cars, drives between camps near you. Ride
  along for a stretch, or see off the raffen who jump it, and the clan notices. It is never a job and never a promise.
- **Kin of the Aldecaldos.** At Family with the Aldecaldos they name you kin. With Cyberbane 2.8.2, one of them can join
  your crew.
- **Titles.** Seven of them on Cyberbane's Titles page, from Friend of the Fire to Word Kept. The page says what each one
  takes.
- **The Nomad Code.** Keep a promise and whoever asked thinks better of you. Try and fail, and they know you tried. Say
  yes and never come, and every nation hears about it.
- **The Share.** A nation that tips you off to a convoy wants a share of what it was worth. Pay it, and it goes on your
  name. Keep it for three days, and it counts as stealing from the clan.
- **Two nations, one job.** Sometimes another nation wanted the job you took, and says so. Carry it anyway and they cool
  towards you for a while, never further than neutral.
- **On the Hub.** Two cards on Cyberbane's Gangs page: **The Nations** shows where you stand with each nation and the
  work each one brings, and **The Road** shows the job you are on, what you have done so far and any Share you owe.
- **The Nomad Relay.** With the Browser Extension Framework installed, MADMAX moves off the Hub and onto a site of its
  own on any computer's browser, so the Hub stays uncluttered. The site has three pages: **The Nations**, **The Road**
  (with what you have done, and a button to pay the Share) and **The Clans** (the blood price with a button to pay it,
  kinship, ransoms, and how far you are from each title). The Hub keeps a short Road card: the job you are on, any Share
  you owe, and its button.

## Requirements

Install these first:

- [Cyberbane](https://www.nexusmods.com/cyberpunk2077/mods/35847) **2.7.5** or later, with everything it needs
  (RED4ext, redscript, Codeware). With Cyberbane 2.7.4 the Nations work, but no work comes on the road. Cyberbane 2.8.2
  or later gives you everything.

Recommended: [Browser Extension Framework](https://www.nexusmods.com/cyberpunk2077/mods/10038), which moves MADMAX's
pages from the Hub to the Nomad Relay site on in-game computers. Without it, everything stays on the Hub.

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
  asking, with answers in the thread: yes is a promise, no is just no. The time and the place are in the text, and the
  place goes on your map.
- **Convoys, hauls, border runs and ways out.** Be at the place where it sets off before the time in the text. When it rolls, it is on your map.
  Stop a convoy any way you like: shoot the tyres, take out the driver, hack it. Its people get out and fight when it
  stops, and its cargo is left on the ground where the lead truck stopped. A convoy you never meet carries on without
  you. For a haul, stay near the truck until it gets there.
- **Holding a wreck.** Say yes and stay close to it until the nation's truck comes, about an hour of game time. Walk
  away and the claim is lost.
- **Camp raids, downed AVs, field crews and ransoms.** Get there by the time on your map. Turn up early and you will see
  it start.
  For a ransom, the first answer in the thread pays it on the spot.
- **Raffen hunts.** Find the Rival the way you find any Rival in Cyberbane: their file on the Hub, word on the street,
  buying where they are hiding.
- **Paying the Share.** Answer the nation's text, or pick **The Road** on the Hub's Gangs page (or open the Nomad Relay's
  Road page on a computer) and press **Pay the share**. Pay one way and then answer the old text anyway, and the money
  comes straight back.
- If Cyberbane's **Where messages go** is not set to the phone, offers still come, but as plain messages with nothing to
  answer. The job goes ahead and you have promised nothing.

## Settings

Everything is under **Mod Settings > CyberBane MADMAX**.

- **General:** **MADMAX on**, and **Texts from the road** (turn it off and nothing changes except the texts).
- **The Nations:** **The Nations notice you**, **Raffen are everybody's enemy**, **Nomad blood**, **Blood price**,
  **Caravans**, and **How much the Nations care**, which makes their standing move further or less far.
- **Work on the road:** **Work on the road** on or off, **How often work comes**, and each kind of work on its own:
  **Convoy raids**, **Camp raids**, **Raids mostly at night**, **Downed AVs**, **Long hauls**, **Raffen hunts**,
  **The Share**, **Salvage claims**, **Ransoms**, **Sandstorms**, **Border runs**, **Ways out** and **Biotechnica Flats**.

Cyberbane's own switches apply to MADMAX as well: turn Cyberbane off and MADMAX stops too, and **Where messages go**,
**How much you hear** and **Freeze reputation** all reach it. Switch off the Aldecaldos or the Wraiths under Cyberbane's
**Factions** and the work that needs them stops coming.

## Compatibility

- **The story comes first.** Nobody and nothing is put in the world during a story mission, a scene or a job, near any
  objective, in safe areas, or while you have police stars; a job waits, or carries on without you. The story's own
  Aldecaldo camp and every nomad the story knows are never used.
- **They Will Remember and Night City Remembers:** when one of them decides how the Aldecaldos and the Wraiths feel about
  you, MADMAX goes by it, through Cyberbane.
- **The Corpo Expansion** is a sister mod for the corporations inside the city. Neither needs the other. With Cyberbane
  2.8.1 or later the two hear each other: what you do to a corporation's convoy, black box, border run or fields reaches
  its file, and a corporation that has your file high, or that you work for, changes the road's work. While you work for
  one, the nations treat you a band colder and give you no work. Somebody you let go from a corporation can need a way
  out.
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
