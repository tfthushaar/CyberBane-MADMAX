# Changelog

## 1.0.9 (22 December 2026)

**New**
- A chapter of its own in Cyberbane's new guide (Cyberbane 3.0.9).

**Fixes**
- **(Experimental)** **Convoys and trucks wait for you.** They stay where they set off from until you come, as long as the
  job is open, instead of leaving on the hour without you. Skipping time to the hour no longer loses the job, and one
  interrupted by loading a save starts again.
- A caravan's pin moves along with it. It stayed on an empty road after the caravan had left.
- If you came for a stranded family and nobody turned up, that no longer counts as a broken promise.

**Translators:** new lines: everything starting `CyberbaneMadmax-Guide-`. Lines ending `-How`, `-Do`, `-Tips` and
`-Settings` are lists with one point a line, so keep every `\n`.

## 1.0.8 (19 December 2026)

**New**
- **Titles that do something.** All seven of the road's titles now have their own effect while you wear them, shown on the
  Titles page. Kin of the Aldecaldos, for one: the family speaks for you, so each kill costs you less standing with that
  gang, and every job pays you a little more.

**Fixes**
- On setups where mod texts don't load, texts and the Hub now show real words instead of codes. The Mod Settings page itself
  can still show codes there (like CyberbaneMadmax-Settings-Enabled): that needs Codeware working.

**Translators:** `translate.py` now makes a file ready to translate, brings an old translation up to date and lists mistakes;
see "Translating" in the README. New lines: `CyberbaneMadmax-Title-Kin-Effect`, `RaffenBane-Effect`, `ConvoyBreaker-Effect`,
`StarCatcher-Effect`, `Fire-Effect`, `WordKept-Effect` and `Raffen-Effect`. `CyberbaneMadmax-Probe` stays as it is.

## 1.0.7 (15 December 2026)

**Fixes**
- Loading a save or quitting to the menu while a caravan, an ambush, a campfire or an escort was out no longer tries
  to remove them as the game unloads the world, a possible crash.

## 1.0.6 (12 December 2026)

**New**
- **Icarus, the road's fixer.** A wanderer nobody has met now brings you the road's work. Every job comes through him,
  with a word on whose it is, and you answer him. The people it's for still thank you, pay you and hold you to your
  word themselves. Work with nobody's name on it is his own. He takes over the Nomad Relay's texts, so they start in a
  thread of his. A ransom is still the camp's own plea.
- Icarus is inspired by **enome1**, one of Cyberbane's biggest supporters, whose ideas laid the foundation for the
  Nomad Expansion. Thank you.

**Fixes**
- The camp's blood price and its offer to ride with you no longer wait while Icarus asks you about one of their jobs.
  A ransom no longer pushes an open blood price out of your phone, and an offer to ride with you comes back after it.

## 1.0.5 (9 December 2026)

**Fixes**
- A convoy you're waiting at is no longer let go as not met before it could set off. With Cyberbane 2.9.8 it waits at
  its start while you're there.

## 1.0.4 (6 December 2026)

**Fixes**
- Paying a nation's Share by text pays that Share. Another convoy's share since the question came stays owed; paying
  the first used to wipe them all for free.
- A downed AV leaves one wreck. When its salvagers took a few tries to arrive, extra wrecks piled up on the spot and
  stayed there, and could stop later events from laying theirs.
- After Start over in the middle of a downed-AV event, the next one lays its wreck again.
- The Aldecaldos name you kin, and the Raffen title is given, only for standing you have really earned, never for a
  stance you set by hand under Cyberbane's **How gangs and corps see you**. Needs Cyberbane 2.9.6.
- A nation only says it is keeping you at arm's length when it really is.

## 1.0.3 (4 December 2026)

**Fixes**
- Raffen hunts, salvage claims and stranded families can be taken again. Their question was gone seconds after it came.
- The four nations can text you on every Cyberbane this works with. Their contacts have names of their own now.
- Waiting at an event nobody could reach, being held up by the story, or switching a job off no longer breaks your word.
- Convoys and caravans give you time to get there, and can be met on older versions of Cyberbane.
- Questions left open when you save are asked again: the Aldecaldo who wants to ride with you, and the black box.
- The Aldecaldo who joins your crew counts as family (with Cyberbane 2.9.4).
- Road pay follows "How much Cyberbane pays".
- Ransom rescues no longer fail for lack of room, and nomad fires have people at them while a job is on elsewhere.

## 1.0.2 (2 December 2026)

**Fixes**
- A job can no longer be taken after it is too late to make. A convoy's or a haul's question closes once it sets off too
  soon for you to reach it, and an event's once there is too little of it left; a late yes is told so. Before, a yes to
  a convoy that had already left broke your word at once.
- A camp raid's and a downed AV's map pins now say who is there: Wraiths raiding an Aldecaldo camp, raffen at the wreck.
- The Badlands go back to the Nomad Nations after you load a save, once they have earned them, instead of standing
  unheld for the rest of the session.

## 1.0.1 (2 December 2026)

**Fixes**
- Convoys and trucks are met where they set off. One you are not at goes on without you, a promise to meet it broken;
  one you were there for but Cyberbane couldn't put on the road is nobody's fault. Before, a convoy chased along a hilly
  road could stay out of sight and still count against you. With Cyberbane 2.9.1 their cars start on the road, never on
  a footbridge or an overpass.

## 1.0.0

The full expansion. Everything from 0.1.0 still runs on Cyberbane 2.7.5; the rest switches on with newer Cyberbanes:
most of it with 2.8.1, an Aldecaldo joining your crew with 2.8.2, the Fire and dog-soldiers with 2.8.3, and the family in
your crew and road warlords with 2.9.0.

**The family and the long road**
- **Kin drive their own cars.** Aldecaldos in your crew lead in the nation's own Mackinaw; a Wraith turned kin keeps a
  raffen Colby.
- **The clan asks.** A nation that counts you as family sends errands for your crew: an escort, a scouting run, a rig
  stuck in the sand. The pay goes into your crew's fund, and the nation remembers how it went.
- **Pyres.** When kin in your crew fall, the next fire is for them. Stand at it and the family remembers; miss it and
  they, and the rest of your crew's Aldecaldos, remember that too.
- **The family's shame.** Corporations offer kin in your crew money to walk. Whoever takes it shames the clan; whoever
  turns it down is spoken of well.
- **Named at the fire.** Once you are kin, an elder says so out loud at the next fire, and the story goes round the clans.
- **Road warlords.** A raffen warlord sets up a toll on a Badlands road for a week, as a Rival in a stronghold. Break it
  and the road is free.
- **The Badlands held.** With a toll broken and no warlord on the road, the Badlands are the nations' until the next one
  comes, on Cyberbane's Streets page too.
- **The road knows you.** A nation that counts you as family says hello when you come out to the Badlands, and the
  Nations card shows what the Badlands think of you.
- **Salvage is goods.** A wreck you held is goods to sell through Cyberbane's own talk; the corporation that lost it buys
  it back cheap, and its enemies pay well.
- **Stories on the road.** Broken tolls, border runs, field crews and kinship become headlines the street tells.
- **Convoy law.** When the raiders who hit a truck or caravan you are with are down, every kill of yours the convoy's
  people saw counts with the clan. What nobody saw counts for nothing.
- **Storms.** In a sandstorm the raiders strike closer to a truck, and a family stranded in the dust may need bringing in
  and keeping alive until it blows over.

**New work on the road**
- **Border runs.** The Jodes need a truck taken to the SoCal crossing, past Militech's company cars on the last stretch.
  Offered while you are out near the crossing.
- **Biotechnica Flats.** Thelas pay you to break up a Biotechnica field crew and its hired guns. Offered while you are out
  at the flats.
- **Ways out.** Somebody needs out of Night City with people after them. Meet them at the truck and see them through to
  a camp far out. With Cyberbane 2.8.3 they walk with you, and the job fails if they fall.
- With Cyberbane 2.8.3, border runs and Biotechnica Flats can be offered from anywhere in the Badlands once you have been
  out there.

**The clans**
- **The Fire.** On some nights a nomad fire is lit near you, marked on your map. Talk to the Aldecaldos there for news
  from the nations, to pay the Share in person, or to take a rider along. A camp you held from a raid keeps a fire you
  are welcome at for a week.
- **Dog-soldiers.** Once the Aldecaldos trust you, pay at the fire and one of them rides with you until dawn, two once
  you are kin. Lose one while you are elsewhere and the clan holds it against you.
- **Kin of the Aldecaldos.** At Family with the Aldecaldos they name you kin, and one of them can join your crew.
- **Seven titles** on Cyberbane's Titles page: Friend of the Fire, Convoy-Breaker, Raffen-Bane, Star-Catcher, Kin of the
  Aldecaldos, Word Kept, and one nobody wants.
- **Caravans** now drive in two or three of the clan's cars, and a long haul can have an escort car. Both fight beside
  you.

**Less on the Hub**
- **The Nomad Relay.** With the Browser Extension Framework installed, the Nations, the Road and a new Clans page move
  to a site of their own on any computer's browser, with buttons to pay the Share and the blood price. The Hub keeps a
  short Road card, and with Cyberbane 2.8.3 the nations leave the Gangs list too. Without the framework, everything stays
  on the Hub as before.

**Translations**
- MADMAX can now be translated: every line is in one English file, a translation is a mod of its own that MADMAX finds
  by name, and lines not yet translated show in English. The README's Translating section says how.

**Fitting into Cyberbane**
- MADMAX starts nothing new while the story has the stage (a quest scene, or while you are down), as Cyberbane keeps
  quiet in quests. What is already under way goes on.
- At most one offer or question an in-game hour from all of MADMAX, whoever is asking.
- Its map pins say what they are and why they are there, like Cyberbane's own.
- The heavy leading a camp raid's second wave shows on Cyberbane's health bar.
- The Badlands are never held for the Nations while your own crew holds any part of them.

**Fixes**
- Answering an old text that asked for money (a Share you had already paid from the Hub, a blood price that had lapsed,
  a ransom for a job already over) took the money for nothing. With Cyberbane 2.8.3 the old question is taken back;
  before that, the money comes straight back.
- Switching MADMAX off now sends home everything it has out in the world (a fire, riders, a caravan) instead of
  leaving them standing.
- A downed AV whose recovery team Cyberbane couldn't send no longer keeps asking for one.

**Smaller changes**
- The road's clocks stop when Cyberbane's do: during the story, a scene, or while you are down.
- A ransom you pay ends the raffen's hold-out at once, and each kind of event stays open for its own length of time.
- Road work that needs an event waits while somebody else's event is running.
- MADMAX's cards keep their place on the Gangs page, after Cyberbane's gangs and before the Corpo Expansion's.
- **Raffen hunts** pay out only for your own kill, now known for certain instead of guessed.

**With the Corpo Expansion**
- A corporation that has your file high sends its convoys out heavier.
- While you work for any corporation, the nations give you no road work and treat you a band colder, without what you
  earned with them moving. Sit on a corporation's board and the nation that hates it most does the same, and MetaCorp
  pays more for that corporation's black boxes.
- The Nomad Relay links to a corporation's page on the Corpo Expansion's Partner Net when the job is against it.
- Settle with a corporation and MetaCorp pays less for its next black box.
- Somebody you let go from a corporation can need a way out.
- What you do to a corporation's convoy, black box, border run or fields reaches its file, and so does a nation taking you
  in.
- **Biotechnica convoys** and field crews cost you with Biotechnica once the Corpo Expansion has made it a corporation.

## 0.1.0

The first release. Needs Cyberbane 2.7.5 or later.

**The Nations**
- The Snake Nation, MetaCorp, the Jodes and Thelas keep a standing with you, on Cyberbane's Gangs page. They never send
  anybody after you.
- A Nomad starts out known to every nation and hears from the old clan now and then; a Corpo starts a little cold.
- Every Wraith you kill raises your standing with every nation once the fight is over, and every Aldecaldo you kill
  lowers it. The family may take a blood price instead of the grudge, once a month.
- Each nation gets in touch the first time it knows you, trusts you, and counts you as family.

**Work on the road**
- While you are in the Badlands, work comes by text, one job at a time: convoy raids, camp raids, downed AVs, long
  hauls, ransoms and raffen hunts, with a wreck to hold now and then after a convoy.
- Saying yes is a promise. Keep it, fail it or break it, and your standing shows it; a broken promise reaches every
  nation.
- A nation that tips you off to a convoy wants a share of its worth, paid by text or from the Hub.
- Sometimes two nations want the same job.
- Sandstorms bring more raids, slower freight and storm runs.
- Aldecaldo caravans drive between camps near you.

**On the Hub**
- **The Nations** and **The Road** cards on the Gangs page.

**Settings**
- A page of its own under Mod Settings, **CyberBane MADMAX**.
