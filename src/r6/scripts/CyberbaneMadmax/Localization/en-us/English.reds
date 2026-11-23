module CyberbaneMadmax

import Codeware.Localization.*

// CyberBane MADMAX - English, the language every other one falls back to.
//
// Every line MADMAX shows is here, by key (CyberbaneMadmax-<Area>-<Id>); the code asks for it with MMT and MMTf. Numbered
// slots ({0}, {1}) are filled in by the code. Log lines are not here: they are for bug reports.
//
// Voice (nomad.md 5 and 11): nomads are a family, a clan or a nation, never a gang; raffen is the worst word there is; no
// line speaks for a story character. A nation's "work" lines name the jobs MADMAX gives it (its own design); claims about a
// nation's history that nomad.md marks low confidence stay out of every line until checked in game (spike S-10).

public class MMLocalizationEnUs extends ModLocalizationPackage {
  protected func DefineTexts() -> Void {
    this.DefineNations();
    this.DefineHub();
    this.DefineWord();
    this.DefineJobs();
    this.DefineSettings();
  }

  private func DefineJobs() -> Void {
    this.Text("CyberbaneMadmax-Sender-Aldecaldos", "Aldecaldos");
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
    // Map pins and event captions.
    this.Text("CyberbaneMadmax-Pin-Convoy", "Convoy");
    this.Text("CyberbaneMadmax-Pin-Haul", "Jodes freight");
    this.Text("CyberbaneMadmax-Event-Camp", "Camp under raid");
    this.Text("CyberbaneMadmax-Event-Star", "Downed AV");
    // Offers. {0} corporation, {1} where it sets off, {2} the time, {3} where it is going
    this.Text("CyberbaneMadmax-Offer-Convoy", "{0} freight sets off from {1} at {2}, heading for {3}. Be at {1} when it rolls and stop it before it gets anywhere. We'll take our share of what's inside.");
    // {0} where the truck sets off, {1} the time, {2} where it is going
    this.Text("CyberbaneMadmax-Offer-Haul", "Our truck leaves {0} at {1} for {2}. Raffen country the whole way. Meet it at {0} and ride with it. We pay when it gets there.");
    // {0} the camp's place, {1} the time
    this.Text("CyberbaneMadmax-Offer-Camp", "Wraiths are coming for our fire near {0}. We think around {1}. There are kids here. If you're coming, come.");
    // {0} corporation, {1} the place, {2} the time
    this.Text("CyberbaneMadmax-Offer-Star", "A {0} AV came down hard near {1}. Black box is still pinging. Raffen will be picking at it by {2}, and a recovery team won't be far behind. Get to it first.");
    // {0} the Rival's name, {1} why they were cast out
    this.Text("CyberbaneMadmax-Offer-Hunt", "{0}. Cast out for {1}. Raffen now, and still breathing. The clan wants them gone, and pays for it.");
    // {0} the nation that made the offer
    this.Text("CyberbaneMadmax-Bid", "Heard {0} offered you a job. We wanted that one. Carry it for them and our work goes to other hands for a while.");
    this.Text("CyberbaneMadmax-Answer-In", "I'm in.");
    this.Text("CyberbaneMadmax-Answer-Out", "Not this one.");
    this.Text("CyberbaneMadmax-Answer-Ride", "I'll ride with it.");
    this.Text("CyberbaneMadmax-Answer-Coming", "On my way.");
    this.Text("CyberbaneMadmax-Answer-Cant", "Can't make it.");
    this.Text("CyberbaneMadmax-Answer-Hunt", "I'll find them.");
    this.Text("CyberbaneMadmax-Answer-NotMine", "Not my fight.");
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
    this.Text("CyberbaneMadmax-End-HaulKept", "Truck got there in one piece. So did you. The Jodes pay their debts.");
    this.Text("CyberbaneMadmax-End-HuntKept", "One less raffen breathing. The clan pays what it promised.");
    this.Text("CyberbaneMadmax-End-Failed", "Didn't go our way. You tried. That counts for something out here.");
    this.Text("CyberbaneMadmax-End-CampFailed", "You came. Not everybody would have. We'll bury ours.");
    this.Text("CyberbaneMadmax-End-Broken", "You said yes and never came. That gets around.");
    this.Text("CyberbaneMadmax-End-CampBroken", "You said you'd come. We waited. Don't come round the fire for a while.");
    // {0} the Rival's name
    this.Text("CyberbaneMadmax-Hunt-NotYou", "{0} is dead. Not by your hand. The job's done; the pay goes to whoever did it.");
    // The downed AV.
    // {0} corporation
    this.Text("CyberbaneMadmax-Star-Recovery", "{0} recovery team's on site. Move.");
    this.Text("CyberbaneMadmax-Star-Hired", "{0} recovery's there, and they brought raffen with them. Corps paying outcasts now. The clans won't forget it.");
    this.Text("CyberbaneMadmax-Box-Ask", "You have the box. Who gets it?");
    this.Text("CyberbaneMadmax-Box-Meta", "MetaCorp. It's yours.");
    this.Text("CyberbaneMadmax-Box-Aldecaldos", "The Aldecaldos need it more.");
    // {0} corporation
    this.Text("CyberbaneMadmax-Box-Corp", "Back to {0}, through Dust.");
    // The Share.
    // {0} eddies
    this.Text("CyberbaneMadmax-Share-Ask", "Our share of that haul comes to {0}. Nomads pay their debts.");
    this.Text("CyberbaneMadmax-Share-Pay", "Send it.");
    this.Text("CyberbaneMadmax-Share-Later", "Later.");
    this.Text("CyberbaneMadmax-Share-Thanks", "Paid in full. That's how it's done.");
    this.Text("CyberbaneMadmax-Share-Unpaid", "Three days and no share. Out here that's the same as stealing from the clan.");
    // {0} eddies
    this.Text("CyberbaneMadmax-Share-Short", "You owe the Nations {0} and you haven't got it. Come back when you do.");
    // History lines.
    this.Text("CyberbaneMadmax-History-JobKept", "You kept your word on a job for the Nations.");
    this.Text("CyberbaneMadmax-History-JobFailed", "A job for the Nations went wrong.");
    this.Text("CyberbaneMadmax-History-JobBroken", "You broke your word to the Nations.");
    this.Text("CyberbaneMadmax-History-PassedOver", "A nation saw you carry a job it wanted for somebody else.");
    this.Text("CyberbaneMadmax-History-SharePaid", "You paid a nation its share.");
    this.Text("CyberbaneMadmax-History-ShareUnpaid", "You kept a nation's share past the time it was owed.");
    this.Text("CyberbaneMadmax-History-BoxMeta", "You gave MetaCorp the black box.");
    this.Text("CyberbaneMadmax-History-BoxAldecaldos", "You gave the Aldecaldos the black box.");
    this.Text("CyberbaneMadmax-History-BoxCorp", "You sold the black box back to the corporation that lost it.");
    // The Road's card on the Hub.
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
    // {0} convoys, {1} camps, {2} AVs, {3} hauls, {4} raffen
    this.Text("CyberbaneMadmax-Hub-DoneLine", "Done so far: {0} convoys stopped, {1} camps held, {2} black boxes, {3} hauls, {4} raffen hunted.");
    // {0} eddies
    this.Text("CyberbaneMadmax-Hub-OwedLine", "You owe the Nations {0} in shares.");
    this.Text("CyberbaneMadmax-Hub-PayShare", "Pay the share ({0})");
  }

  private func DefineNations() -> Void {
    this.Text("CyberbaneMadmax-Nation-SnakeNation", "Snake Nation");
    this.Text("CyberbaneMadmax-Nation-MetaCorp", "MetaCorp");
    this.Text("CyberbaneMadmax-Nation-Jodes", "Jodes");
    this.Text("CyberbaneMadmax-Nation-Thelas", "Thelas");
    this.Text("CyberbaneMadmax-Sender-Dust", "Dust");
    this.Text("CyberbaneMadmax-Faction-NounNation", "nation");
    this.Text("CyberbaneMadmax-Faction-CardNation", "Nation");
    // What each nation respects, after "Their code: they respect" (Cyberbane's own line).
    this.Text("CyberbaneMadmax-Code-SnakeRespect", "standing on your own, and a word kept");
    this.Text("CyberbaneMadmax-Code-MetaRespect", "a clean job and a contract honoured");
    this.Text("CyberbaneMadmax-Code-JodesRespect", "patience, and freight that gets where it's going");
    this.Text("CyberbaneMadmax-Code-ThelasRespect", "quiet hands and a closed mouth");
    // The work each nation brings, as the Hub says it.
    this.Text("CyberbaneMadmax-Work-Snake", "freight on the rails, and the border");
    this.Text("CyberbaneMadmax-Work-Meta", "salvage, black boxes and corp prototypes");
    this.Text("CyberbaneMadmax-Work-Jodes", "long hauls through raffen country");
    this.Text("CyberbaneMadmax-Work-Thelas", "what comes in off the coast");
    // Bands of standing with a nation.
    this.Text("CyberbaneMadmax-Band-ShutOut", "Shut out");
    this.Text("CyberbaneMadmax-Band-Stranger", "Stranger");
    this.Text("CyberbaneMadmax-Band-Known", "Known");
    this.Text("CyberbaneMadmax-Band-Trusted", "Trusted");
    this.Text("CyberbaneMadmax-Band-Family", "Family");
    this.Text("CyberbaneMadmax-Band-ShutOutMeans", "no work, and nobody of theirs will talk to you");
    this.Text("CyberbaneMadmax-Band-StrangerMeans", "small jobs, and only through Dust");
    this.Text("CyberbaneMadmax-Band-KnownMeans", "their own people text you with work");
    this.Text("CyberbaneMadmax-Band-TrustedMeans", "the big jobs, and somebody to ride with you");
    this.Text("CyberbaneMadmax-Band-FamilyMeans", "you're one of theirs now");
    // A nation's first word on reaching a band.
    this.Text("CyberbaneMadmax-Intro-KnownSnake", "We know your name now. Snake Nation doesn't ask much. Keep your word and we'll keep ours.");
    this.Text("CyberbaneMadmax-Intro-KnownMeta", "MetaCorp. Where the corps drop things, we pick them up. You've been noticed. Expect work.");
    this.Text("CyberbaneMadmax-Intro-KnownJodes", "The Jodes have heard of you. Long roads, slow trucks, and the raffen love both. We'll be in touch.");
    this.Text("CyberbaneMadmax-Intro-KnownThelas", "Thelas. Quiet people. If you can be quiet, we'll talk.");
    this.Text("CyberbaneMadmax-Intro-Trusted", "You've done right by us. The real work comes to you now.");
    this.Text("CyberbaneMadmax-Intro-Family", "There's a place at our fire with your name on it. You're family. Don't make us regret it.");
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
    // History lines (Cyberbane's History page, with a standing change).
    this.Text("CyberbaneMadmax-History-NomadBorn", "The Nations know a nomad when they see one.");
    this.Text("CyberbaneMadmax-History-CorpoBorn", "Word reached the Nations that a corpo is driving their roads.");
    this.Text("CyberbaneMadmax-History-RaffenWord", "Word went round the fires: you put raffen in the dirt.");
    this.Text("CyberbaneMadmax-History-NomadBlood", "Word went round the fires: you spilled nomad blood.");
  }

  private func DefineWord() -> Void {
    this.Text("CyberbaneMadmax-Word-NomadHome", "Heard a nomad's back on the roads. The Nations heard it too.");
    this.Text("CyberbaneMadmax-Word-Raffen0", "Word round the fires: somebody's been putting Wraiths in the dirt. The clans like the sound of it.");
    this.Text("CyberbaneMadmax-Word-Raffen1", "Raffen down, out on the roads. The Nations are asking who did it. I told them.");
    this.Text("CyberbaneMadmax-Word-Raffen2", "Fewer Wraiths on the road tonight. Every clan out there's drinking to whoever did that.");
    this.Text("CyberbaneMadmax-Word-Blood0", "You put nomads in the ground. Every nation hears about that.");
    this.Text("CyberbaneMadmax-Word-Blood1", "That was family you killed. Not ours, but family. We remember.");
  }

  private func DefineSettings() -> Void {
    this.Text("CyberbaneMadmax-Settings-Category-General", "General");
    this.Text("CyberbaneMadmax-Settings-Category-Nations", "The Nations");
    this.Text("CyberbaneMadmax-Settings-Enabled", "MADMAX on");
    this.Text("CyberbaneMadmax-Settings-Enabled-Desc", "The nomad expansion for Cyberbane. Needs Cyberbane 2.7.4 or later; without it, MADMAX does nothing. Cyberbane's own switches still apply: turn Cyberbane off and MADMAX stops too.");
    this.Text("CyberbaneMadmax-Settings-Texts", "Texts from the road");
    this.Text("CyberbaneMadmax-Settings-Texts-Desc", "The Nations and Dust text you when something happens out in the Badlands. Off, nothing changes except the texts. Cyberbane's Where messages go and How much you hear apply as well.");
    this.Text("CyberbaneMadmax-Settings-Nations", "The Nations notice you");
    this.Text("CyberbaneMadmax-Settings-Nations-Desc", "The Snake Nation, MetaCorp, the Jodes and Thelas keep a standing with you, shown on Cyberbane's Gangs page. They never send anybody after you: a nation that dislikes you stops giving you work. Off, their standing stays where it is.");
    this.Text("CyberbaneMadmax-Settings-RaffenWord", "Raffen are everybody's enemy");
    this.Text("CyberbaneMadmax-Settings-RaffenWord-Desc", "Every Wraith you kill raises your standing a little with every nation, once the fight is over.");
    this.Text("CyberbaneMadmax-Settings-NomadBlood", "Nomad blood");
    this.Text("CyberbaneMadmax-Settings-NomadBlood-Desc", "Every Aldecaldo you kill lowers your standing with every nation, once the fight is over.");
    this.Text("CyberbaneMadmax-Settings-NationScale", "How much the Nations care");
    this.Text("CyberbaneMadmax-Settings-NationScale-Desc", "Multiplies how far your standing with the Nations moves for the raffen you kill and the nomads you hurt.");
    this.Text("CyberbaneMadmax-Settings-Category-Road", "Work on the road");
    this.Text("CyberbaneMadmax-Settings-Jobs", "Work on the road");
    this.Text("CyberbaneMadmax-Settings-Jobs-Desc", "While you are out in the Badlands, the Nations, the Aldecaldos and Dust text you with work, one job at a time. Saying yes is a promise: keep it and they think better of you, break it and every nation hears. Needs Cyberbane 2.7.5 or later.");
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
  }
}
