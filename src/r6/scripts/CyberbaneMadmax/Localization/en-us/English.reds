module CyberbaneMadmax

import Codeware.Localization.*

// CyberBane MADMAX in English, the language every other one falls back to.
//
// Every line MADMAX shows the player is in this one file: one class, one method per part of the mod. The code asks for a
// line by its key (MMT and MMTf, in Core/Base.reds). Log lines are not here: they are for bug reports.
//
// The easy way: tools/translate.py (github.com/tfthushaar/CyberBane-MADMAX), run from the game folder with Python 3.8+.
//   python translate.py new de-de madmax     makes your file, every line ready to translate, steps 1 to 3 below done
//   python translate.py check <your file>   lists what the game would show wrong
//   python translate.py update <your file>  after an update: keeps your work, marks the new and changed lines
// When your translation loads, the game's log says how much of it is translated and what is still in English.
//
// To translate MADMAX:
//   1. Copy this file into a folder of your own beside MADMAX's, for example r6/scripts/CyberbaneMadmax_de/German.reds.
//      Your own folder, so updating MADMAX never overwrites your work.
//   2. In your copy, replace MMLocalizationEnUs with CyberbaneMadmaxText_ and your language with its dash as an
//      underscore: CyberbaneMadmaxText_de_de, CyberbaneMadmaxText_fr_fr, CyberbaneMadmaxText_es_es,
//      CyberbaneMadmaxText_pt_br, CyberbaneMadmaxText_ru_ru, CyberbaneMadmaxText_zh_cn and so on, the codes the game uses
//      for its interface languages. MADMAX finds your package by that name.
//   3. Replace the module line at the top with one of your own, for example: module CyberbaneMadmaxDe
//      Keep the import line under it as it is.
//   4. Translate the second text in each this.Text(...) line and leave the first one, the key, exactly as it is.
//      Numbered slots like {0} and {1} are filled in by the game (a place, a time, a name, a number): put them wherever
//      your language needs them, in any order. A line you have not translated yet can be deleted, and the English shows
//      there instead. Keep every method, even an empty one.
//   5. A line can have a female and a male form, for a female or a male V: this.Text(key, "female", "male").
//   6. The comment above a line says what fills its slots.
//   7. Keep a line's leading space and any \n line break where it has one.
// Words that carry the setting: nomads are a family, a clan or a nation, never a gang; the raffen are the Wraiths, the
// clans' outcasts; "the Share" is a nation's part of what a tip was worth. No line speaks for a story character.
// When MADMAX adds or changes lines, they show in English until your file has them; each release's changelog says which
// parts of this file changed, and tools/check_loc.py --changed-since lists the keys.

public class MMLocalizationEnUs extends ModLocalizationPackage {
  protected func DefineTexts() -> Void {
    // Keep this line in every language, translated or not: MADMAX asks the game for it to learn whether mod texts load
    // on this setup at all.
    this.Text("CyberbaneMadmax-Probe", "ok");
    this.DefineNations();
    this.DefineHub();
    this.DefineWord();
    this.DefineClans();
    this.DefineJobs();
    this.DefineSettings();
    this.DefineGuide();
  }

  private func DefineNations() -> Void {
    this.Text("CyberbaneMadmax-Sender-SnakeNation", "Snake Nation camp");
    this.Text("CyberbaneMadmax-Sender-MetaCorp", "MetaCorp desk");
    this.Text("CyberbaneMadmax-Sender-Jodes", "Jodes camp");
    this.Text("CyberbaneMadmax-Sender-Thelas", "Thelas camp");
    this.Text("CyberbaneMadmax-Nation-SnakeNation", "Snake Nation");
    this.Text("CyberbaneMadmax-Nation-MetaCorp", "MetaCorp");
    this.Text("CyberbaneMadmax-Nation-Jodes", "Jodes");
    this.Text("CyberbaneMadmax-Nation-Thelas", "Thelas");
    // Icarus, the road's fixer: nobody has met him, and he works the Nomad Relay. Inspired by enome1.
    this.Text("CyberbaneMadmax-Sender-Relay", "Icarus");
    this.Text("CyberbaneMadmax-Sender-Aldecaldos", "Aldecaldo Camp");
    this.Text("CyberbaneMadmax-Sender-Bakker", "Bakker cousin");
    this.Text("CyberbaneMadmax-Faction-NounNation", "nation");
    this.Text("CyberbaneMadmax-Faction-CardNation", "Nation");
    // What each nation respects, after "Their code: they respect" (Cyberbane's own line).
    this.Text("CyberbaneMadmax-Code-SnakeRespect", "standing on your own, and a word kept");
    this.Text("CyberbaneMadmax-Code-MetaRespect", "a clean job and a contract honoured");
    this.Text("CyberbaneMadmax-Code-JodesRespect", "patience, and freight that gets where it's going");
    this.Text("CyberbaneMadmax-Code-ThelasRespect", "quiet hands and a closed mouth");
    this.Text("CyberbaneMadmax-Work-Snake", "freight on the rails, and the border");
    this.Text("CyberbaneMadmax-Work-Meta", "salvage, black boxes and corp prototypes");
    this.Text("CyberbaneMadmax-Work-Jodes", "long hauls through raffen country");
    this.Text("CyberbaneMadmax-Work-Thelas", "what comes in off the coast");
    this.Text("CyberbaneMadmax-Band-ShutOut", "Shut out");
    this.Text("CyberbaneMadmax-Band-Stranger", "Stranger");
    this.Text("CyberbaneMadmax-Band-Known", "Known");
    this.Text("CyberbaneMadmax-Band-Trusted", "Trusted");
    this.Text("CyberbaneMadmax-Band-Family", "Family");
    this.Text("CyberbaneMadmax-Band-ShutOutMeans", "no work, and nobody of theirs will talk to you");
    this.Text("CyberbaneMadmax-Band-StrangerMeans", "small jobs, and only through Icarus");
    this.Text("CyberbaneMadmax-Band-KnownMeans", "their own people text you with work");
    this.Text("CyberbaneMadmax-Band-TrustedMeans", "the big jobs");
    this.Text("CyberbaneMadmax-Band-FamilyMeans", "you're one of theirs now");
    this.Text("CyberbaneMadmax-Intro-KnownSnake", "We know your name now. Snake Nation doesn't ask much. Keep your word and we'll keep ours.");
    this.Text("CyberbaneMadmax-Intro-KnownMeta", "MetaCorp. Where the corps drop things, we pick them up. You've been noticed. Expect work.");
    this.Text("CyberbaneMadmax-Intro-KnownJodes", "The Jodes have heard of you. Long roads, slow trucks, and the raffen love both. We'll be in touch.");
    this.Text("CyberbaneMadmax-Intro-KnownThelas", "Thelas. Quiet people. If you can be quiet, we'll talk.");
    this.Text("CyberbaneMadmax-Intro-Trusted", "You've done right by us. The real work comes to you now.");
    this.Text("CyberbaneMadmax-Intro-Family", "There's a place at our fire with your name on it. You're family. Don't make us regret it.");
    this.Text("CyberbaneMadmax-Intro-CorpoCold", "You smell like a tower, merc. Show us you're something else and the work will come.");
  }

  private func DefineHub() -> Void {
    this.Text("CyberbaneMadmax-Hub-NationsTitle", "The Nations");
    // {0} the best band V has with any nation
    this.Text("CyberbaneMadmax-Hub-NationsSubtitle", "Best standing: {0}");
    // {0} nation, {1} band, {2} the work they bring
    this.Text("CyberbaneMadmax-Hub-NationLine", "{0}: {1}. Work: {2}.");
    // {0} band, {1} what it means
    this.Text("CyberbaneMadmax-Hub-BestMeans", "{0} means {1}.");
    // {0} raffen V has put down, {1} nomads V has killed
    this.Text("CyberbaneMadmax-Hub-RoadLine", "Raffen you've put in the dirt: {0}. Nomad blood you've spilled: {1}.");
    // {0} promises kept, {1} failed (tried and lost), {2} broken
    this.Text("CyberbaneMadmax-Hub-CodeLine", "The Nomad Code: {0} promises kept, {1} failed, {2} broken.");
    this.Text("CyberbaneMadmax-Hub-RoadTitle", "The Road");
    this.Text("CyberbaneMadmax-Hub-RoadQuiet", "No work on the road right now");
    // {0} job, {1} who offered it
    this.Text("CyberbaneMadmax-Hub-RoadJob", "{0}, for {1}");
    // {0} job, {1} who offered it, {2} where it stands
    this.Text("CyberbaneMadmax-Hub-JobLine", "{0} for {1}: {2}.");
    this.Text("CyberbaneMadmax-Hub-Asked", "waiting for your answer");
    this.Text("CyberbaneMadmax-Hub-Promised", "you gave your word");
    this.Text("CyberbaneMadmax-Hub-Unpromised", "on, but you made no promise");
    // {0} the time
    this.Text("CyberbaneMadmax-Hub-JobWhen", "It starts at {0}.");
    // {0} the Rival's name, {1} why they were cast out
    this.Text("CyberbaneMadmax-Hub-HuntLine", "The target: {0}, cast out for {1}.");
    // {0} convoys, {1} camps, {2} black boxes, {3} hauls, {4} raffen, {5} wrecks held, {6} captives
    this.Text("CyberbaneMadmax-Hub-DoneLine", "Done so far: {0} convoys stopped, {1} camps held, {2} black boxes, {3} hauls, {4} raffen hunted, {5} wrecks held, {6} captives brought home, {7} field crews broken up.");
    // {0} eddies
    this.Text("CyberbaneMadmax-Hub-OwedLine", "You owe the Nations {0} in shares.");
    // {0} the eddies owed
    this.Text("CyberbaneMadmax-Hub-PayShare", "Pay the share ({0})");
    // History lines.
    this.Text("CyberbaneMadmax-History-NomadBorn", "The Nations know a nomad when they see one.");
    this.Text("CyberbaneMadmax-History-CorpoBorn", "Word reached the Nations that a corpo is driving their roads.");
    this.Text("CyberbaneMadmax-History-RaffenWord", "Word went round the fires: you put raffen in the dirt.");
    this.Text("CyberbaneMadmax-History-NomadBlood", "Word went round the fires: you spilled nomad blood.");
    this.Text("CyberbaneMadmax-History-BloodPaid", "You paid the Aldecaldos a blood price.");
    this.Text("CyberbaneMadmax-History-CaravanRode", "You rode a stretch with an Aldecaldo caravan.");
    this.Text("CyberbaneMadmax-History-CaravanSaved", "You saw the raffen off an Aldecaldo caravan.");
    this.Text("CyberbaneMadmax-History-JobKept", "You kept your word on a job for the Nations.");
    this.Text("CyberbaneMadmax-History-JobFailed", "A job for the Nations went wrong.");
    this.Text("CyberbaneMadmax-History-JobBroken", "You broke your word to the Nations.");
    this.Text("CyberbaneMadmax-History-PassedOver", "A nation saw you carry a job it wanted for somebody else.");
    this.Text("CyberbaneMadmax-History-SharePaid", "You paid a nation its share.");
    this.Text("CyberbaneMadmax-History-ShareUnpaid", "You kept a nation's share past the time it was owed.");
    this.Text("CyberbaneMadmax-History-BoxMeta", "You gave MetaCorp the black box.");
    this.Text("CyberbaneMadmax-History-BiotechConvoy", "You broke up a Biotechnica convoy in the Badlands.");
    this.Text("CyberbaneMadmax-History-BoxAldecaldos", "You gave the Aldecaldos the black box.");
    this.Text("CyberbaneMadmax-History-BoxCorp", "You sold the black box back to the corporation that lost it.");
    this.Text("CyberbaneMadmax-Hub-SiteHint", "The rest is on the Nomad Relay, on any computer's browser.");
    // {0} the eddies paid back
    this.Text("CyberbaneMadmax-Refund", "That was already settled. Sending your {0} back.");
    // {0} the blood price in eddies
    this.Text("CyberbaneMadmax-Blood-Short", "You're short. The price is {0}.");
    this.Text("CyberbaneMadmax-Site-Name", "Nomad Relay");
    this.Text("CyberbaneMadmax-Site-Tagline", "Word from the road, for those who know where to look. Icarus keeps it. Nobody keeps Icarus.");
    this.Text("CyberbaneMadmax-Site-NavNations", "THE NATIONS");
    this.Text("CyberbaneMadmax-Site-NavRoad", "THE ROAD");
    this.Text("CyberbaneMadmax-Site-NavClans", "THE CLANS");
    this.Text("CyberbaneMadmax-Site-Off", "Nothing on the relay right now. MADMAX is switched off, or Cyberbane isn't running.");
    this.Text("CyberbaneMadmax-Site-NoRoad", "No work comes on the road without Cyberbane 2.7.5 or later.");
    this.Text("CyberbaneMadmax-Site-ClansTitle", "The Clans");
    this.Text("CyberbaneMadmax-Site-ClansSubtitle", "What the families say about you");
    this.Text("CyberbaneMadmax-Site-ClansKin", "Kin of the Aldecaldos");
    // {0} how many lives, {1} the price in eddies, {2} hours left
    this.Text("CyberbaneMadmax-Site-BloodOpen", "{0} Aldecaldo lives stand between you and the family. They will take {1} instead of the grudge for {2} more hours.");
    // {0} the price in eddies
    this.Text("CyberbaneMadmax-Site-PayBlood", "Pay the blood price ({0})");
    this.Text("CyberbaneMadmax-Site-BloodNone", "No blood price is open with the Aldecaldos.");
    this.Text("CyberbaneMadmax-Site-Kin", "The Aldecaldos count you as kin.");
    this.Text("CyberbaneMadmax-Site-NotKin", "The Aldecaldos name kin once they count you as family.");
    this.Text("CyberbaneMadmax-Site-Cold", "While you work for a corporation, every nation keeps you at arm's length.");
    // {0} how many ransoms
    this.Text("CyberbaneMadmax-Site-Ransoms", "Ransoms you've paid the raffen: {0}.");
    this.Text("CyberbaneMadmax-Site-PyreDue", "Kin from your crew are owed a pyre. The next fire is for them.");
    this.Text("CyberbaneMadmax-Site-TollHeld", "A raffen warlord holds a toll on the road. It's on your map.");
    // {0} how many tolls
    this.Text("CyberbaneMadmax-Site-TollsBroken", "Raffen tolls you've broken: {0}.");
    this.Text("CyberbaneMadmax-Site-TitlesHead", "Toward the road's titles:");
    // {0} camps held so far, {1} how many the title takes
    this.Text("CyberbaneMadmax-Site-TitleCamps", "Camps held: {0} of {1}.");
    // {0} convoys stopped so far, {1} how many the title takes
    this.Text("CyberbaneMadmax-Site-TitleConvoys", "Convoys stopped: {0} of {1}.");
    // {0} raffen Rivals ended so far, {1} how many the title takes
    this.Text("CyberbaneMadmax-Site-TitleRaffen", "Raffen Rivals ended by your own hand: {0} of {1}.");
    // {0} black boxes so far, {1} how many the title takes
    this.Text("CyberbaneMadmax-Site-TitleStars", "Black boxes recovered: {0} of {1}.");
    // {0} promises kept so far, {1} how many the title takes, {2} promises broken
    this.Text("CyberbaneMadmax-Site-TitleWord", "Promises kept: {0} of {1}, with {2} broken.");
    // {0} a corporation's name
    this.Text("CyberbaneMadmax-Site-PartnerLink", "{0} on Partner Net");
    // {0} what the button does ("Pay the share (3000)")
    this.Text("CyberbaneMadmax-Site-Button", "[ {0} ]");
    // {0} a number from 0 to 100
    this.Text("CyberbaneMadmax-Hub-EsteemLine", "Your name out here: {0} of 100.");
  }

  private func DefineWord() -> Void {
    this.Text("CyberbaneMadmax-Word-NomadHome", "Heard a nomad's back on the roads. I hear most things. The Nations heard this one too.");
    this.Text("CyberbaneMadmax-Word-Raffen0", "Word round the fires: somebody's been putting Wraiths in the dirt. The clans like the sound of it. So do I.");
    this.Text("CyberbaneMadmax-Word-Raffen1", "Raffen down, out on the roads. The Nations asked me who did it. I told them. Don't ask how I knew.");
    this.Text("CyberbaneMadmax-Word-Raffen2", "Fewer Wraiths on the road tonight. Every clan out there's drinking to whoever did that. I raised one too, somewhere you'll never find.");
    this.Text("CyberbaneMadmax-Word-Blood0", "You put nomads in the ground. Every nation hears about that.");
    this.Text("CyberbaneMadmax-Word-Blood1", "That was family you killed. Not ours, but family. We remember.");
  }

  private func DefineClans() -> Void {
    // A Nomad V's old clan.
    this.Text("CyberbaneMadmax-Bakker-0", "Heard you're out on the roads again. Some of the old Bakker faces still ask after you at the fires.");
    this.Text("CyberbaneMadmax-Bakker-1", "Word reached us you kept your word to the clans. Nobody who rode with the Bakkers is surprised.");
    this.Text("CyberbaneMadmax-Bakker-2", "A nation trusts you now. Whatever happened back then, you've come a long way from it.");
    // The blood price. {0} eddies
    this.Text("CyberbaneMadmax-Blood-Ask", "That was one of ours you put in the ground. The family will take {0} for it instead of the grudge. You have two days.");
    this.Text("CyberbaneMadmax-Blood-Pay", "Pay the blood price.");
    this.Text("CyberbaneMadmax-Blood-Refuse", "No.");
    this.Text("CyberbaneMadmax-Blood-Paid", "Paid. The family takes it, and the matter's closed.");
    this.Text("CyberbaneMadmax-Blood-Refused", "Then the grudge stands.");
    this.Text("CyberbaneMadmax-Blood-Lapsed", "Two days and nothing. The price is off the table now.");
    this.Text("CyberbaneMadmax-Blood-NoPrice", "Again, inside a month. There's no price this time.");
  }

  private func DefineJobs() -> Void {
    this.Text("CyberbaneMadmax-Corp-Militech", "Militech");
    this.Text("CyberbaneMadmax-Corp-Biotechnica", "Biotechnica");
    this.Text("CyberbaneMadmax-Corp-Arasaka", "Arasaka");
    this.Text("CyberbaneMadmax-Corp-KangTao", "Kang Tao");
    this.Text("CyberbaneMadmax-Job-None", "Nothing");
    this.Text("CyberbaneMadmax-Job-Convoy", "Convoy raid");
    this.Text("CyberbaneMadmax-Job-Camp", "Fire at the camp");
    this.Text("CyberbaneMadmax-Job-Star", "Falling star");
    this.Text("CyberbaneMadmax-Job-Haul", "Long haul");
    this.Text("CyberbaneMadmax-Job-Hunt", "Raffen hunt");
    this.Text("CyberbaneMadmax-Job-Claim", "Salvage claim");
    this.Text("CyberbaneMadmax-Job-Ransom", "Ransom");
    this.Text("CyberbaneMadmax-Job-Storm", "Storm run");
    this.Text("CyberbaneMadmax-Pin-Convoy", "Convoy");
    this.Text("CyberbaneMadmax-Pin-Haul", "Nomad freight");
    this.Text("CyberbaneMadmax-Pin-Claim", "Salvage claim");
    this.Text("CyberbaneMadmax-Pin-Caravan", "Aldecaldo caravan");
    this.Text("CyberbaneMadmax-Event-Camp", "Wraiths raiding an Aldecaldo camp");
    this.Text("CyberbaneMadmax-Event-Star", "Downed AV, raffen at it");
    this.Text("CyberbaneMadmax-Event-Ransom", "Raffen hold-out");
    // The offers below come from Icarus, the road's fixer: a wanderer nobody has met, who carries other people's work and
    // never says where he is. Few words, the road in all of them.
    // Ahead of every offer: {0} who it is for (Icarus-From or Icarus-FromNobody), {1} the offer.
    this.Text("CyberbaneMadmax-Icarus-Pitch", "{0} {1}");
    // {0} a contact's name, such as "Jodes camp"
    this.Text("CyberbaneMadmax-Icarus-From", "Word from the {0}.");
    this.Text("CyberbaneMadmax-Icarus-FromNobody", "No name on this one. Not even mine.");
    // {0} corporation, {1} where it sets off, {2} the time, {3} where it is going
    this.Text("CyberbaneMadmax-Offer-Convoy", "{0} freight leaves {1} at {2}, bound for {3}. It never gets there if you're waiting at {1} when it rolls. What's inside belongs to whoever stops it, less a share for whoever whispered. Don't ask me how I know the route.");
    // {0} where the truck sets off, {1} the time, {2} where it is going
    this.Text("CyberbaneMadmax-Offer-Haul", "Their truck leaves {0} at {1} for {2}, raffen country the whole way. Meet it at {0} and ride with it. They pay when it gets there. I'd ride it myself, but I'm already somewhere else.");
    // {0} where the truck sets off, {1} the time, {2} where it is going
    this.Text("CyberbaneMadmax-Offer-Storm", "The storm's on them and a truck still has to move. It leaves {0} at {1} for {2}. Nobody sees past their hood out there, and the Wraiths know the ground by feel. Ride with it. Storms forget. The road doesn't.");
    // {0} the camp's place, {1} the time
    this.Text("CyberbaneMadmax-Offer-Camp", "Wraiths are circling a fire near {0}. Around {1}, I'd say. I know that engine note. There are kids at that fire. If you're going, go.");
    // {0} corporation, {1} the place, {2} the time
    this.Text("CyberbaneMadmax-Offer-Star", "Something fell out of the sky near {1}. A {0} AV, its black box still crying for its owners. Raffen will be picking at it by {2}, and a recovery team won't be far behind. Get there first. I'll know if you did.");
    // {0} the Rival's name, {1} why they were cast out
    this.Text("CyberbaneMadmax-Offer-Hunt", "{0}. Cast out for {1}. Raffen now, and still breathing. The clan wants the name finished, and pays for it. I only carry the message.");
    this.Text("CyberbaneMadmax-Offer-Claim", "That wreck you stopped is worth something to them. Hold it until their truck comes, an hour, maybe less. Raffen can smell scrap from miles off.");
    // {0} where they are held, {1} eddies, {2} the time
    this.Text("CyberbaneMadmax-Offer-Ransom", "Raffen took one of ours from the fire. They want {1} for them: answer here. Or go and get them: they're holding them near {0}, from about {2}.");
    // {0} the nation that made the offer
    this.Text("CyberbaneMadmax-Bid", "Heard {0} offered you a job. We wanted that one. Carry it for them and our work goes to other hands for a while.");
    this.Text("CyberbaneMadmax-Answer-In", "I'm in.");
    this.Text("CyberbaneMadmax-Answer-Out", "Not this one.");
    this.Text("CyberbaneMadmax-Answer-Ride", "I'll ride with it.");
    this.Text("CyberbaneMadmax-Answer-Coming", "On my way.");
    this.Text("CyberbaneMadmax-Answer-Cant", "Can't make it.");
    this.Text("CyberbaneMadmax-Job-TooLate", "Too late. It's already rolling. The road doesn't wait, and neither do I.");
    this.Text("CyberbaneMadmax-Job-TooLateEvent", "Too late to count on you. They're going without you. Go anyway, if you can.");
    this.Text("CyberbaneMadmax-Answer-Hunt", "I'll find them.");
    this.Text("CyberbaneMadmax-Answer-NotMine", "Not my fight.");
    this.Text("CyberbaneMadmax-Answer-Hold", "I'll hold it.");
    this.Text("CyberbaneMadmax-Answer-CantStay", "Can't stay.");
    this.Text("CyberbaneMadmax-Answer-PayRansom", "Pay it.");
    this.Text("CyberbaneMadmax-Answer-Rescue", "I'll bring them back.");
    // Why a raffen was cast out, after "Cast out for".
    this.Text("CyberbaneMadmax-Crime-Kin", "killing their own kin");
    this.Text("CyberbaneMadmax-Crime-Caravan", "selling out a caravan");
    this.Text("CyberbaneMadmax-Crime-Water", "stealing the clan's water");
    this.Text("CyberbaneMadmax-Crime-Truce", "breaking a truce");
    this.Text("CyberbaneMadmax-Crime-Ran", "running from a fight and leaving family to die");
    // How a job ended, from whoever offered it.
    this.Text("CyberbaneMadmax-End-ConvoyKept", "Clean work. What's in those containers is yours. We'll want our share.");
    this.Text("CyberbaneMadmax-End-CampKept", "The fire's still burning because of you. Take something from the stores. You've earned it.");
    this.Text("CyberbaneMadmax-End-StarKept", "You got to it first. That's worth more than you know.");
    this.Text("CyberbaneMadmax-End-HaulKept", "Truck got there in one piece, and so did you. Here's your pay.");
    this.Text("CyberbaneMadmax-End-HuntKept", "One less raffen breathing. The clan pays what it promised.");
    this.Text("CyberbaneMadmax-End-ClaimKept", "Truck's here and the wreck is ours. Take what you want from the pile first.");
    this.Text("CyberbaneMadmax-End-RansomKept", "They're home. Thank you.");
    this.Text("CyberbaneMadmax-End-RansomFailed", "We lost them. You tried.");
    this.Text("CyberbaneMadmax-End-Failed", "Didn't go our way. You tried, and we saw it.");
    this.Text("CyberbaneMadmax-End-CampFailed", "You came. Not everybody would have. We'll bury ours.");
    this.Text("CyberbaneMadmax-End-Broken", "You said yes and never came. Every nation will hear about it.");
    // Icarus closing work nobody put a name to.
    this.Text("CyberbaneMadmax-Icarus-EndKept", "Clean. The containers are yours. I was never there, and neither were you.");
    this.Text("CyberbaneMadmax-Icarus-EndFailed", "It went the other way. It does, out here. I'll find you again when the wind turns.");
    this.Text("CyberbaneMadmax-Icarus-EndBroken", "You gave your word and never came. Words travel this road faster than trucks. Everyone heard.");
    this.Text("CyberbaneMadmax-End-CampBroken", "You said you'd come. We waited. Don't come round the fire for a while.");
    // {0} the Rival's name
    this.Text("CyberbaneMadmax-Hunt-NotYou", "{0} is dead. Not by your hand. The job's done; the pay goes to whoever did it.");
    this.Text("CyberbaneMadmax-Corpo-ColdShoulder", "Heard you're punching a corp clock now. Fine. Just don't come asking us for road work till you're done.");
    // {0} a corporation's name
    this.Text("CyberbaneMadmax-Corpo-Settled", "So you squared it with {0}. Can't blame you. Can't pay you as much for their boxes either.");
    // {0} corporation
    this.Text("CyberbaneMadmax-Star-Recovery", "{0} recovery team's on site. Move.");
    // {0} a corporation's name
    this.Text("CyberbaneMadmax-Star-Hired", "{0} recovery's there, and they brought raffen with them. Corps paying outcasts now. The clans won't forget it.");
    this.Text("CyberbaneMadmax-Box-Ask", "You have the box. Who gets it?");
    this.Text("CyberbaneMadmax-Box-Meta", "MetaCorp. It's yours.");
    this.Text("CyberbaneMadmax-Box-Aldecaldos", "The Aldecaldos need it more.");
    // {0} corporation
    this.Text("CyberbaneMadmax-Box-Corp", "Back to {0}, through a fence.");
    // {0} eddies
    this.Text("CyberbaneMadmax-Share-Ask", "Our share of that haul comes to {0}.");
    this.Text("CyberbaneMadmax-Share-Pay", "Send it.");
    this.Text("CyberbaneMadmax-Share-Later", "Later.");
    this.Text("CyberbaneMadmax-Share-Thanks", "Paid in full. Thank you.");
    this.Text("CyberbaneMadmax-Share-Unpaid", "Three days and no share. We count that as stealing from the clan.");
    // {0} eddies
    this.Text("CyberbaneMadmax-Share-Short", "You owe the Nations {0} and you haven't got it. I can't carry what you don't have. Come back when you do.");
    this.Text("CyberbaneMadmax-Job-Fields", "Biotechnica field crew");
    this.Text("CyberbaneMadmax-Job-Border", "Border run");
    this.Text("CyberbaneMadmax-Job-Exodus", "Way out");
    this.Text("CyberbaneMadmax-Event-Fields", "Biotechnica field crew");
    // {0} where the truck leaves from, {1} a time of day, {2} the place by the border crossing
    this.Text("CyberbaneMadmax-Offer-Border", "A truck runs for the SoCal crossing. It leaves {0} at {1} and makes for {2}. The guards at the line are paid. Militech's company cars on the last stretch are not. Ride with it and get it over. I've crossed that line more often than anyone's crossed me.");
    // {0} where the truck leaves from, {1} a time of day, {2} where it is going
    this.Text("CyberbaneMadmax-Offer-Exodus", "A family needs out of the city before Militech finds them. Ask me how I know them and I won't answer. The truck leaves {0} at {1} for a camp past {2}. Meet them at the truck and see them through.");
    // {0} a corporation's name, {1} where the truck leaves from, {2} a time of day, {3} where it is going
    this.Text("CyberbaneMadmax-Offer-ExodusCorpo", "Somebody who crossed {0} needs out of the city, and {0} wants them back. The truck leaves {1} at {2} for a camp past {3}. Meet them at the truck and see them through. People who run need somebody who doesn't.");
    // {0} a place name, {1} a time of day
    this.Text("CyberbaneMadmax-Offer-Fields", "Biotechnica has a field crew working the flats near {0}, hired guns standing over them. They start around {1}. That was clan land before it was anybody's. Break them up.");
    this.Text("CyberbaneMadmax-End-BorderKept", "Truck's over the line. The Jodes will remember who rode with it. Here's your pay.");
    this.Text("CyberbaneMadmax-End-ExodusKept", "They're with us now, far enough out that nobody's coming for them. Here's your pay.");
    this.Text("CyberbaneMadmax-End-FieldsKept", "The field crew's gone. Whatever they left behind is yours.");
    this.Text("CyberbaneMadmax-History-Fields", "You broke up a Biotechnica field crew in the flats.");
    this.Text("CyberbaneMadmax-History-FieldsPetrochem", "You broke up a Biotechnica field crew, which suited Petrochem.");
    this.Text("CyberbaneMadmax-History-ColdShoulder", "You work for a corporation now.");
    this.Text("CyberbaneMadmax-Kin-Named", "The family talked about you at the fire last night. You're kin now. You eat with us, and when you need us, we come.");
    this.Text("CyberbaneMadmax-Kin-Ask", "One of ours wants to ride with you. Say the word and they'll pack tonight.");
    this.Text("CyberbaneMadmax-Answer-KinYes", "Send them.");
    this.Text("CyberbaneMadmax-Answer-KinNo", "Keep them home.");
    // {0} the new crew member's name
    this.Text("CyberbaneMadmax-Kin-Joined", "{0} is on the way. Look after each other.");
    this.Text("CyberbaneMadmax-Kin-NoRoom", "Couldn't get them to you. Your crew's full, or something else is in the way. We'll ask again when there's room.");
    this.Text("CyberbaneMadmax-Kin-NameA", "Rafe");
    this.Text("CyberbaneMadmax-Kin-NameB", "Tomás");
    this.Text("CyberbaneMadmax-Kin-NameC", "Cody");
    this.Text("CyberbaneMadmax-Kin-NameD", "Marisol");
    this.Text("CyberbaneMadmax-Kin-NameE", "June");
    this.Text("CyberbaneMadmax-Kin-NameF", "Inés");
    this.Text("CyberbaneMadmax-Title-Kin", "Kin of the Aldecaldos");
    this.Text("CyberbaneMadmax-Title-Kin-Effect", "The family speaks for you: each kill costs you 25% less standing with that gang, and you earn an extra 5% on every job.");
    this.Text("CyberbaneMadmax-Title-Kin-How", "Be counted as family by the Aldecaldos.");
    this.Text("CyberbaneMadmax-Title-RaffenBane", "Raffen-Bane");
    this.Text("CyberbaneMadmax-Title-RaffenBane-Effect", "Enemies are 15% more likely to break, and rewards for kills pay 10% more.");
    this.Text("CyberbaneMadmax-Title-RaffenBane-How", "End three of the raffen's named Rivals with your own hand.");
    this.Text("CyberbaneMadmax-Title-ConvoyBreaker", "Convoy-Breaker");
    this.Text("CyberbaneMadmax-Title-ConvoyBreaker-Effect", "Crews, Rivals and apex squads leave 20% more loot, and 5% more people recognise you.");
    this.Text("CyberbaneMadmax-Title-ConvoyBreaker-How", "Stop ten corporate convoys on the Badlands roads.");
    this.Text("CyberbaneMadmax-Title-StarCatcher", "Star-Catcher");
    this.Text("CyberbaneMadmax-Title-StarCatcher-Effect", "Vendors charge 4% less, and crews, Rivals and apex squads leave 10% more loot.");
    this.Text("CyberbaneMadmax-Title-StarCatcher-How", "Recover five black boxes from downed AVs.");
    this.Text("CyberbaneMadmax-Title-Fire", "Friend of the Fire");
    this.Text("CyberbaneMadmax-Title-Fire-Effect", "Sparing people earns 50% more goodwill with their gang, and people find you 10% less frightening.");
    this.Text("CyberbaneMadmax-Title-Fire-How", "Hold five nomad camps against the raffen.");
    this.Text("CyberbaneMadmax-Title-WordKept", "Word Kept");
    this.Text("CyberbaneMadmax-Title-WordKept-Effect", "You earn an extra 8% on every job, and paying a gang off costs 15% less.");
    this.Text("CyberbaneMadmax-Title-WordKept-How", "Keep twenty promises on the road without breaking one.");
    this.Text("CyberbaneMadmax-Title-Raffen", "Raffen");
    this.Text("CyberbaneMadmax-Title-Raffen-Effect", "People read you as 15% more frightening, and crews, Rivals and apex squads leave 10% more loot. Vendors charge 5% more.");
    this.Text("CyberbaneMadmax-Title-Raffen-How", "Stand with the Wraiths against the clans.");
    this.Text("CyberbaneMadmax-Pin-Fire", "Nomad fire");
    this.Text("CyberbaneMadmax-PinWhy-Convoy", "Corporate freight on the road. Stop it and the cargo is yours.");
    this.Text("CyberbaneMadmax-PinWhy-Haul", "A nomad truck you said you'd ride with. Stay close until it gets there.");
    this.Text("CyberbaneMadmax-PinWhy-Claim", "A wreck to hold for the nation until its truck comes.");
    this.Text("CyberbaneMadmax-PinWhy-Caravan", "Aldecaldo cars between camps. Ride along if you like.");
    this.Text("CyberbaneMadmax-PinWhy-Fire", "Aldecaldos around a fire. Come and talk.");
    this.Text("CyberbaneMadmax-Pin-Stranded", "Stranded family");
    this.Text("CyberbaneMadmax-PinWhy-Stranded", "Their car died in the storm. Reach them and keep them with you until it blows over.");
    this.Text("CyberbaneMadmax-Job-Stranded", "Stranded family");
    // {0} a place name
    this.Text("CyberbaneMadmax-Offer-Stranded", "A family's car died in the storm near {0}. They won't last out there on their own. Get to them and keep them with you until it blows over. I'd go, but storms and I have an understanding: I stay out of them.");
    this.Text("CyberbaneMadmax-End-StrandedKept", "They're in out of the dust. The family remembers who came for them. Here's something for your trouble.");
    this.Text("CyberbaneMadmax-History-ConvoyLaw", "The convoy's people saw you put the raiders down.");
    this.Text("CyberbaneMadmax-Fire-AskNews", "What's the word from the nations?");
    this.Text("CyberbaneMadmax-Fire-AskShare", "I've come to pay the Share.");
    this.Text("CyberbaneMadmax-Fire-AskDogs", "Anybody riding out tonight?");
    // {0} a nation's name, {1} what that nation says of V (one of the Fire-Rumour lines)
    this.Text("CyberbaneMadmax-Fire-News", "Word from the {0}: {1}.");
    this.Text("CyberbaneMadmax-Fire-Rumour0", "they won't say your name out loud");
    this.Text("CyberbaneMadmax-Fire-Rumour1", "they don't know you yet");
    this.Text("CyberbaneMadmax-Fire-Rumour2", "they know your name, and that's a start");
    this.Text("CyberbaneMadmax-Fire-Rumour3", "they'd trust you with a truck");
    this.Text("CyberbaneMadmax-Fire-Rumour4", "they count you as one of their own");
    // {0} the eddies owed
    this.Text("CyberbaneMadmax-Fire-ShareTaken", "{0}. We'll see it gets where it's owed. The nations will hear you paid in person.");
    // {0} the eddies owed
    this.Text("CyberbaneMadmax-Fire-ShareShort", "It's {0}, and you haven't got it on you. Come back when you do.");
    this.Text("CyberbaneMadmax-Fire-DogsOne", "One of ours will ride with you till sunup. Keep them alive.");
    this.Text("CyberbaneMadmax-Fire-DogsTwo", "Two of ours will ride with you till sunup. Family looks after family.");
    // {0} the price in eddies
    this.Text("CyberbaneMadmax-Fire-DogsShort", "Riders eat and drink. It's {0} for the night, and you're short.");
    this.Text("CyberbaneMadmax-Fire-Cold", "Not tonight. Come back when you're not wearing a company's colours.");
    this.Text("CyberbaneMadmax-Fire-DogLost", "We lost one of ours riding with you, and you weren't there when it happened. There'll be a fire for them tonight.");
    this.Text("CyberbaneMadmax-Fire-DogFell", "One of ours fell riding beside you. You were there. There'll be a fire for them tonight, and a place for you at it.");
    this.Text("CyberbaneMadmax-History-DogLost", "A dog-soldier riding with you died while you were elsewhere.");
    // {0} a corporation's name
    this.Text("CyberbaneMadmax-Corpo-BoardCold", "Heard you sit on {0}'s board now. We don't sit at that table, and we don't hand work to people who do.");
    this.Text("CyberbaneMadmax-Corp-Petrochem", "Petrochem");
    this.Text("CyberbaneMadmax-Answer-SendCrew", "I'll send one of mine.");
    this.Text("CyberbaneMadmax-Answer-NotNow", "Not this time.");
    // {0} the errand (one of the CrewAsk0 to CrewAsk2 lines), {1} the pay in eddies
    this.Text("CyberbaneMadmax-CrewAsk", "{0} One of your crew could handle it. {1} to your crew's fund when it's done.");
    this.Text("CyberbaneMadmax-CrewAsk0", "A water hauler needs an escort past raffen country.");
    this.Text("CyberbaneMadmax-CrewAsk1", "We need eyes on a raffen camp before we move the herd.");
    this.Text("CyberbaneMadmax-CrewAsk2", "A rig's stuck in the sand off the old highway and the light's going.");
    this.Text("CyberbaneMadmax-CrewNobody", "Nobody of yours is free. Another time.");
    this.Text("CyberbaneMadmax-CrewJobDone", "Your people did right by us. The family remembers.");
    this.Text("CyberbaneMadmax-CrewJobMissed", "Your people didn't get it done. The elders noticed.");
    this.Text("CyberbaneMadmax-History-CrewJobDone", "One of your crew ran an errand for the clans and got it done.");
    this.Text("CyberbaneMadmax-History-CrewJobMissed", "One of your crew ran an errand for the clans and missed it.");
    this.Text("CyberbaneMadmax-Pyre-Called", "One of ours fell riding in your crew. There's a fire for them in the next two nights. Be there.");
    this.Text("CyberbaneMadmax-Pyre-Said", "We send them down the road. The family remembers who stood at the fire.");
    this.Text("CyberbaneMadmax-Pyre-Missed", "We lit the fire and you weren't at it. The family remembers that too.");
    this.Text("CyberbaneMadmax-History-PyreKept", "You stood at the pyre for kin who fell in your crew.");
    this.Text("CyberbaneMadmax-History-PyreMissed", "You missed the pyre for kin who fell in your crew.");
    this.Text("CyberbaneMadmax-Kin-NamedAloud", "This one stood with us when it counted. From tonight, they're family.");
    // {0} the crew member's name, {1} a corporation's name
    this.Text("CyberbaneMadmax-Kin-Sold", "{0} took {1}'s money and walked out on you. That shames all of us.");
    // {0} the crew member's name, {1} a corporation's name
    this.Text("CyberbaneMadmax-Kin-Stayed", "We heard {0} told {1} where to put their money. The family remembers.");
    this.Text("CyberbaneMadmax-History-KinSold", "Kin in your crew took corporate money and left.");
    this.Text("CyberbaneMadmax-History-KinStayed", "Kin in your crew turned down corporate money.");
    this.Text("CyberbaneMadmax-RoadKnows0", "Word is you're out on the road. Drive safe, and wave if you pass a fire.");
    this.Text("CyberbaneMadmax-RoadKnows1", "The kids saw your car on the highway. Good to have you out here.");
    this.Text("CyberbaneMadmax-Toll-Name", "Raffen toll");
    // {0} the warlord's name, {1} a place name
    this.Text("CyberbaneMadmax-Toll-Set", "{0} has set up a raffen toll near {1}, and is bleeding every truck that passes. Nobody of ours can drive it now.");
    this.Text("CyberbaneMadmax-Toll-Broken", "The toll is down. The kids will drive that road tomorrow.");
    this.Text("CyberbaneMadmax-History-TollBroken", "You broke a raffen warlord's toll on the road.");
    this.Text("CyberbaneMadmax-Holder-Nations", "the Nations");
    this.Text("CyberbaneMadmax-Headline-Toll", "The merc who broke a raffen toll is the talk of every fire in the Badlands.");
    this.Text("CyberbaneMadmax-Headline-Border", "A Jodes truck went over the border right under Militech's nose, and everybody knows who rode with it.");
    this.Text("CyberbaneMadmax-Headline-Fields", "A Biotechnica field crew went home early, and Thelas are telling everybody why.");
    this.Text("CyberbaneMadmax-Headline-Kin", "The Aldecaldos have named the merc kin, and the word is going round the clans.");
  }

  private func DefineSettings() -> Void {
    this.Text("CyberbaneMadmax-Settings-Category-General", "General");
    this.Text("CyberbaneMadmax-Settings-Category-Nations", "The Nations");
    this.Text("CyberbaneMadmax-Settings-Category-Road", "Work on the road");
    this.Text("CyberbaneMadmax-Settings-Enabled", "MADMAX on");
    this.Text("CyberbaneMadmax-Settings-Enabled-Desc", "The nomad expansion for Cyberbane. Needs Cyberbane 2.7.4 or later; without it, MADMAX does nothing. Cyberbane's own switches still apply: turn Cyberbane off and MADMAX stops too.");
    this.Text("CyberbaneMadmax-Settings-Texts", "Texts from the road");
    this.Text("CyberbaneMadmax-Settings-Texts-Desc", "The Nations, the Aldecaldo Camp and Icarus, the road's fixer, text you when something happens out in the Badlands. Off, nothing changes except the texts. Cyberbane's Where messages go and How much you hear apply as well.");
    this.Text("CyberbaneMadmax-Settings-Nations", "The Nations notice you");
    this.Text("CyberbaneMadmax-Settings-Nations-Desc", "The Snake Nation, MetaCorp, the Jodes and Thelas keep a standing with you, shown on Cyberbane's Gangs page. They never send anybody after you: a nation that dislikes you stops giving you work. Off, their standing stays where it is.");
    this.Text("CyberbaneMadmax-Settings-RaffenWord", "Raffen are everybody's enemy");
    this.Text("CyberbaneMadmax-Settings-RaffenWord-Desc", "Every Wraith you kill raises your standing a little with every nation, once the fight is over.");
    this.Text("CyberbaneMadmax-Settings-NomadBlood", "Nomad blood");
    this.Text("CyberbaneMadmax-Settings-NomadBlood-Desc", "Every Aldecaldo you kill lowers your standing with every nation, once the fight is over.");
    this.Text("CyberbaneMadmax-Settings-BloodPrice", "Blood price");
    this.Text("CyberbaneMadmax-Settings-BloodPrice-Desc", "After you kill Aldecaldos, the family can take a price instead of the grudge, once a month. Pay it within two days and your standing with them and the Nations comes back.");
    this.Text("CyberbaneMadmax-Settings-Caravans", "Caravans");
    this.Text("CyberbaneMadmax-Settings-Caravans-Desc", "Now and then an Aldecaldo caravan drives between camps near you. Ride along for a stretch, or see off the raffen who jump it, and the clan notices.");
    this.Text("CyberbaneMadmax-Settings-NationScale", "How much the Nations care");
    this.Text("CyberbaneMadmax-Settings-NationScale-Desc", "Multiplies how far your standing with the Nations moves for the raffen you kill and the nomads you hurt.");
    this.Text("CyberbaneMadmax-Settings-Jobs", "Work on the road");
    this.Text("CyberbaneMadmax-Settings-Jobs-Desc", "While you are out in the Badlands, Icarus, a wandering fixer nobody has met, brings you work from the Nations and the Aldecaldo Camp, one job at a time. Saying yes is a promise: keep it and they think better of you, break it and every nation hears. Needs Cyberbane 2.7.5 or later.");
    this.Text("CyberbaneMadmax-Settings-JobOften", "How often work comes");
    this.Text("CyberbaneMadmax-Settings-JobOften-Desc", "Higher, and the next job comes sooner after the last one ends.");
    this.Text("CyberbaneMadmax-Settings-JobConvoys", "Convoy raids");
    this.Text("CyberbaneMadmax-Settings-JobConvoys-Desc", "Corporate freight on the Badlands roads: Biotechnica, Militech, Arasaka and Kang Tao. Be where it sets off at the time you are given, stop it, and its cargo is yours. The nation that tipped you off wants a share.");
    this.Text("CyberbaneMadmax-Settings-JobCamps", "Camp raids");
    this.Text("CyberbaneMadmax-Settings-JobCamps-Desc", "Wraiths raid a nomad camp. The Aldecaldos ask you to come; the raid happens whether you do or not.");
    this.Text("CyberbaneMadmax-Settings-NightRaids", "Raids mostly at night");
    this.Text("CyberbaneMadmax-Settings-NightRaids-Desc", "Camp raids come far more often after dark, the way the raffen work.");
    this.Text("CyberbaneMadmax-Settings-JobStars", "Downed AVs");
    this.Text("CyberbaneMadmax-Settings-JobStars-Desc", "A corporate AV comes down in the hills. Get there before the raffen and the recovery team, and take the black box. MetaCorp asks once they know you.");
    this.Text("CyberbaneMadmax-Settings-JobHauls", "Long hauls");
    this.Text("CyberbaneMadmax-Settings-JobHauls-Desc", "Ride with a nomad truck through raffen country and get it where it is going. The Jodes ask once they know you.");
    this.Text("CyberbaneMadmax-Settings-JobHunts", "Raffen hunts");
    this.Text("CyberbaneMadmax-Settings-JobHunts-Desc", "The Aldecaldos put a price on one of your Wraith Rivals. Only your own kill is paid.");
    this.Text("CyberbaneMadmax-Settings-Share", "The Share");
    this.Text("CyberbaneMadmax-Settings-Share-Desc", "A nation that tips you off to a convoy wants a share of what it was worth. Pay it by text or from the Road's card on the Hub. Leave it unpaid for three days and it counts as a broken promise. Off, no shares are owed.");
    this.Text("CyberbaneMadmax-Settings-Claims", "Salvage claims");
    this.Text("CyberbaneMadmax-Settings-Claims-Desc", "After you stop a convoy, the nation that sent you sometimes asks you to hold the wreck until their truck comes. Stay near it, and see off the raffen who come for it.");
    this.Text("CyberbaneMadmax-Settings-Ransoms", "Ransoms");
    this.Text("CyberbaneMadmax-Settings-Ransoms-Desc", "The raffen take somebody from a nomad camp. Pay what they ask, or go where they are holding them and bring them back. Pay once and they come back sooner.");
    this.Text("CyberbaneMadmax-Settings-Storms", "Sandstorms");
    this.Text("CyberbaneMadmax-Settings-Storms-Desc", "In a sandstorm, camp raids come more often, corporate freight moves slower, raiders strike closer to a truck, and the Nations sometimes need a truck taken through it. With Cyberbane 2.8.3, a family stranded in the storm may need bringing in.");
    this.Text("CyberbaneMadmax-Settings-JobBorder", "Border runs");
    this.Text("CyberbaneMadmax-Settings-JobBorder-Desc", "The Jodes need a truck taken to the SoCal crossing, past Militech's company cars. Offered near the crossing, and with Cyberbane 2.8.3 from anywhere in the Badlands once you have been out there.");
    this.Text("CyberbaneMadmax-Settings-JobExodus", "Ways out");
    this.Text("CyberbaneMadmax-Settings-JobExodus-Desc", "Somebody needs out of Night City with people after them. Ride with the truck to a camp far out. With the Corpo Expansion, it can be somebody you let go.");
    this.Text("CyberbaneMadmax-Settings-JobFields", "Biotechnica Flats");
    this.Text("CyberbaneMadmax-Settings-JobFields-Desc", "Thelas pay you to break up a Biotechnica field crew and its hired guns. Offered at the flats, and with Cyberbane 2.8.3 from anywhere in the Badlands once you have been out there.");
    this.Text("CyberbaneMadmax-Settings-Fire", "The Fire");
    this.Text("CyberbaneMadmax-Settings-Fire-Desc", "On some nights a nomad fire is lit near you in the Badlands, marked on your map. Talk to the Aldecaldos there for news from the nations, to pay the Share in person, or to take a rider along. Needs Cyberbane 2.8.3 or later.");
    this.Text("CyberbaneMadmax-Settings-DogSoldiers", "Dog-soldiers");
    this.Text("CyberbaneMadmax-Settings-DogSoldiers-Desc", "Once the Aldecaldos trust you, one of them rides with you for the night if you pay at the fire, two once you are kin. They leave at dawn or when you go back to the city.");
    this.Text("CyberbaneMadmax-Settings-CrewKin", "The family and your crew");
    this.Text("CyberbaneMadmax-Settings-CrewKin-Desc", "Aldecaldos in your crew drive the nation's own cars, the nations send errands for your crew, kin who fall get a pyre at the next fire, and corporations try to buy them away. Needs Cyberbane 2.9.0 or later.");
    this.Text("CyberbaneMadmax-Settings-Warlords", "Road warlords");
    this.Text("CyberbaneMadmax-Settings-Warlords-Desc", "A raffen warlord sets up a toll on a Badlands road for a week, as a Rival in a stronghold. Break it and the road is free, and the Badlands are the nations' until the next one comes. Needs Cyberbane 2.9.0 or later.");
  }

  // The guide on Cyberbane's Hub (Cyberbane 3.0.9): this mod's chapter, then its pages. A page has a name for the list, a
  // short opening text (-Text), and up to four parts (-How, -Do, -Tips, -Settings), which Cyberbane shows under its own
  // headings in that order. A part is a list of points, one to a line: keep every \n between them. Words in quotes are a
  // button, screen or setting, so give them the words you gave those. A page longer than the English is drawn a little
  // smaller to fit.
  private func DefineGuide() -> Void {
    this.Text("CyberbaneMadmax-Guide-Chapter", "The open road");
    this.Text("CyberbaneMadmax-Guide-Nations", "The Nomad Nations");
    this.Text("CyberbaneMadmax-Guide-Nations-Text", "Four nations travel the roads out here: the Snake Nation, MetaCorp, the Jodes and Thelas. They hear about you and make up their own minds.");
    this.Text("CyberbaneMadmax-Guide-Nations-How", "They never send anybody after you. One that dislikes you stops calling, and one that trusts you brings you the big jobs.\nEvery Wraith you kill sounds good to all four nations, and every Aldecaldo sounds bad.\nOnce a month the family may take a blood price instead of a grudge.\nIf you were a nomad before Night City, they know your name already. If you were a corpo, they've heard that too.");
    this.Text("CyberbaneMadmax-Guide-Nations-Do", "See where you stand with each of them on the Gangs screen, or on the Nomad Relay with the Browser Extension Framework.\nWhen the family names a blood price you have two days. Pay it in the thread or on the clan's page.");
    this.Text("CyberbaneMadmax-Guide-Nations-Settings", "\"How much the Nations care\" sets how much what you do moves them.");
    this.Text("CyberbaneMadmax-Guide-Icarus", "Icarus");
    this.Text("CyberbaneMadmax-Guide-Icarus-Text", "Work in the Badlands comes through Icarus, whom nobody has ever met.");
    this.Text("CyberbaneMadmax-Guide-Icarus-How", "Drive out past the city and stay a while. When there's something, he texts you what it is, who it's for, where and when.\nIt's one job at a time.\nA convoy or a truck waits where it sets off, and rolls once you're there and the hour has come.\nAt a camp, a crash site or a ransom, be there before the time runs out.\nIf \"Where messages go\" isn't your phone, his offers still come, but you can't answer and you've promised nothing.");
    this.Text("CyberbaneMadmax-Guide-Icarus-Do", "Answer him in the thread. Say no and nobody minds. Yes is a promise, and people out here take that seriously.");
    this.Text("CyberbaneMadmax-Guide-Icarus-Settings", "\"Work on the road\" turns his work off, and \"How often work comes\" sets the pace.");
    this.Text("CyberbaneMadmax-Guide-Work", "Work on the road");
    this.Text("CyberbaneMadmax-Guide-Work-Text", "Icarus has a few kinds of work, and each pays in its own way.");
    this.Text("CyberbaneMadmax-Guide-Work-How", "Corporate freight crosses the Badlands, and what you stop is yours. A nation may then ask you to hold the wreck until its own truck comes.\nThe Wraiths raid camps, and the Aldecaldos fight beside whoever turns up. They take people too, so pay the ransom or go and get them.\nSometimes a corporate AV comes down in the hills. Get to the black box first, then decide who gets it.\nSome trucks need riding with, on a long haul, through a sandstorm, past Militech to the SoCal crossing, or out of Night City for good. Stay near the truck until it arrives.\nSome work is hunting, a Biotechnica field crew out on the flats or one of your own Wraith Rivals. Only your own kill is paid.");
    this.Text("CyberbaneMadmax-Guide-Work-Settings", "\"Convoy raids\", \"Camp raids\", \"Ransoms\", \"Downed AVs\", \"Long hauls\", \"Border runs\", \"Ways out\", \"Raffen hunts\" and \"Biotechnica Flats\" each switch one off.\n\"Raids mostly at night\" decides when the raffen ride.");
    this.Text("CyberbaneMadmax-Guide-Code", "Your word and the Share");
    this.Text("CyberbaneMadmax-Guide-Code-Text", "The Nomad Code is simple. Keep your word.");
    this.Text("CyberbaneMadmax-Guide-Code-How", "Keep a promise and whoever asked thinks better of you. Try and fail, and they know you tried.\nSay yes and never come, and every nation hears about it.\nWhen a nation tips you off to a convoy, part of what it carried is theirs. That part is the Share.\nPay it and you're good for the next tip. Leave it for three days and it counts as a broken promise.");
    this.Text("CyberbaneMadmax-Guide-Code-Do", "Pay the Share whichever way suits you. Answer the text, press \"Pay the share\" on the Hub or the Nomad Relay, or hand it over at a fire.\nYou're never charged twice.");
    this.Text("CyberbaneMadmax-Guide-Code-Settings", "\"The Share\" and \"Salvage claims\" each switch one off.");
    this.Text("CyberbaneMadmax-Guide-Fire", "Fires, riders and kin");
    this.Text("CyberbaneMadmax-Guide-Fire-Text", "Some nights a nomad fire is lit near you and marked on your map.");
    this.Text("CyberbaneMadmax-Guide-Fire-How", "Kin is as close as it gets. When the family counts you as its own they tell you, and one of them can join your crew for good.\nAldecaldos on your crew drive the nation's own cars, run errands for the clans, and get a pyre at the next fire if they fall.\nThe corporations will try to buy them away.");
    this.Text("CyberbaneMadmax-Guide-Fire-Do", "Go and talk to the Aldecaldos around it. Ask \"What's the word from the nations?\", or say \"I've come to pay the Share.\"\nOnce the Aldecaldos trust you, ask \"Anybody riding out tonight?\" Pay their keep and one of them rides with you until dawn, two once you're kin.");
    this.Text("CyberbaneMadmax-Guide-Fire-Settings", "\"The Fire\", \"Dog-soldiers\" and \"The family and your crew\" each switch one off.");
    this.Text("CyberbaneMadmax-Guide-Road", "Caravans, warlords, storms");
    this.Text("CyberbaneMadmax-Guide-Road-Text", "The road itself has its own trouble.");
    this.Text("CyberbaneMadmax-Guide-Road-How", "Aldecaldo caravans drive between camps near you. Ride along for a stretch, or see off the raffen who jump one, and the clan notices.\nNext to a truck or a caravan, the kills its people see you make count with them.\nNow and then a raffen warlord sets up a toll on a stretch of road and holds it for a week. That's a Rival in a stronghold.\nBreak the stronghold and the Badlands belong to the nations until the next warlord comes.\nIn a sandstorm you can't see raiders until they're close, and they know it.");
    this.Text("CyberbaneMadmax-Guide-Road-Do", "Read your texts when the dust comes up. A family stranded out there may need bringing in.");
    this.Text("CyberbaneMadmax-Guide-Road-Settings", "\"Caravans\", \"Road warlords\" and \"Sandstorms\" each switch one off.");
    this.Text("CyberbaneMadmax-Guide-Relay", "The Nomad Relay");
    this.Text("CyberbaneMadmax-Guide-Relay-Text", "With the Browser Extension Framework installed, any computer's browser has the Nomad Relay.");
    this.Text("CyberbaneMadmax-Guide-Relay-How", "The Nations, the Road and the Clans each have a page there, with buttons to pay the Share and the blood price.\nThe Hub then keeps one short card for the job you're on.\nWithout the framework, all of that is on the Hub's Gangs screen.");
    this.Text("CyberbaneMadmax-Guide-Relay-Settings", "MADMAX has its own page in Mod Settings, and every kind of work can be switched off there.\n\"Texts from the road\" off keeps the road quiet.");
  }
}
