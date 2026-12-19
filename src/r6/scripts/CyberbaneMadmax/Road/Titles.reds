module CyberbaneMadmax

// The road's titles, on Cyberbane's Titles page beside its own.
// Registered once a launch (Cyberbane keeps them for as long as the game runs) and unlocked by Cyberbane when MADMAX's
// books say they are earned. Each does something while V goes by it, as Cyberbane's own do, with the numbers every
// Cyberbane since 2.7.5 reads.

@if(ModuleExists("Cyberbane.Api3"))
public class MMTitles extends MMTitlesBase {
  // A title's name is handed to Cyberbane as text, in the player's language. Before the game's text has loaded, a key
  // reads back as itself: then nothing is registered yet, and Check asks again.
  public func Register(game: GameInstance) -> Void {
    let launch = MMLaunch.Get();
    let probe = n"CyberbaneMadmax-Title-Kin";
    if !IsDefined(launch) || launch.titlesGiven || Equals(MMT(probe), NameToString(probe)) {
      return;
    }
    launch.titlesGiven = true;
    let t: ref<CBTitleDef>;
    t = this.Title(n"MM_KIN_OF_THE_ALDECALDOS", n"CyberbaneMadmax-Title-Kin", n"CyberbaneMadmax-Title-Kin-How", n"CyberbaneMadmax-Title-Kin-Effect", 48, false);
    t.standingLossMult = 0.75;
    t.gigBonus = 0.05;
    CyberbaneAPI.RegisterTitle(t);
    t = this.Title(n"MM_RAFFEN_BANE", n"CyberbaneMadmax-Title-RaffenBane", n"CyberbaneMadmax-Title-RaffenBane-How", n"CyberbaneMadmax-Title-RaffenBane-Effect", 42, false);
    t.breakMult = 1.15;
    t.bountyMult = 1.1;
    CyberbaneAPI.RegisterTitle(t);
    t = this.Title(n"MM_CONVOY_BREAKER", n"CyberbaneMadmax-Title-ConvoyBreaker", n"CyberbaneMadmax-Title-ConvoyBreaker-How", n"CyberbaneMadmax-Title-ConvoyBreaker-Effect", 40, false);
    t.lootMult = 1.2;
    t.recognitionAdd = 0.05;
    CyberbaneAPI.RegisterTitle(t);
    t = this.Title(n"MM_STAR_CATCHER", n"CyberbaneMadmax-Title-StarCatcher", n"CyberbaneMadmax-Title-StarCatcher-How", n"CyberbaneMadmax-Title-StarCatcher-Effect", 38, false);
    t.priceMod = -0.04;
    t.lootMult = 1.1;
    CyberbaneAPI.RegisterTitle(t);
    t = this.Title(n"MM_FRIEND_OF_THE_FIRE", n"CyberbaneMadmax-Title-Fire", n"CyberbaneMadmax-Title-Fire-How", n"CyberbaneMadmax-Title-Fire-Effect", 37, false);
    t.mercyMult = 1.5;
    t.crowdMult = 0.9;
    CyberbaneAPI.RegisterTitle(t);
    t = this.Title(n"MM_WORD_KEPT", n"CyberbaneMadmax-Title-WordKept", n"CyberbaneMadmax-Title-WordKept-How", n"CyberbaneMadmax-Title-WordKept-Effect", 36, false);
    t.gigBonus = 0.08;
    t.peaceMult = 0.85;
    CyberbaneAPI.RegisterTitle(t);
    t = this.Title(n"MM_RAFFEN", n"CyberbaneMadmax-Title-Raffen", n"CyberbaneMadmax-Title-Raffen-How", n"CyberbaneMadmax-Title-Raffen-Effect", 10, true);
    t.crowdMult = 1.15;
    t.lootMult = 1.1;
    t.priceMod = 0.05;
    CyberbaneAPI.RegisterTitle(t);
    MMLog.Info("The road's titles are on Cyberbane's Titles page.");
  }

  // The name, the line the Titles page shows for it until it is earned, and what it does in words. The numbers set on it
  // in Register are the ones the words name: one changed is changed in both.
  private func Title(id: CName, key: CName, howKey: CName, effectKey: CName, priority: Int32, hidden: Bool) -> ref<CBTitleDef> {
    let def = new CBTitleDef();
    def.id = id;
    def.display = MMT(key);
    def.priority = priority;
    def.hidden = hidden;
    def.conditionKey = howKey;
    def.effect = MMT(effectKey);
    return def;
  }

  public func Check(game: GameInstance) -> Void {
    this.Register(game);
    let jobs = MMJobBook.Get(game);
    let code = MMCodeBook.Get(game);
    let clan = MMClanBook.Get(game);
    if !IsDefined(jobs) || !IsDefined(code) || !IsDefined(clan) || !CyberbaneAPI.IsEnabled() {
      return;
    }
    this.Earn(game, n"MM_KIN_OF_THE_ALDECALDOS", clan.Kin());
    this.Earn(game, n"MM_RAFFEN_BANE", clan.RaffenEnded() >= MMConfig.TitleRaffen());
    this.Earn(game, n"MM_CONVOY_BREAKER", jobs.Done(MMJobConvoy()) >= MMConfig.TitleConvoys());
    this.Earn(game, n"MM_STAR_CATCHER", jobs.Done(MMJobStar()) >= MMConfig.TitleStars());
    this.Earn(game, n"MM_FRIEND_OF_THE_FIRE", jobs.Done(MMJobCamp()) >= MMConfig.TitleCamps());
    this.Earn(game, n"MM_WORD_KEPT", code.Kept() >= MMConfig.TitleWordKept() && code.Broken() == 0);
    // With the raffen and against the clans: a title nobody wants.
    this.Earn(game, n"MM_RAFFEN", MMEarnedStanding(game, n"Wraiths", CyberbaneAPI.GetStanding(game, n"Wraiths")) >= MMConfig.TitleRaffenWraiths()
                                  && MMEarnedStanding(game, n"Aldecaldos", CyberbaneAPI.GetStanding(game, n"Aldecaldos")) <= MMConfig.TitleRaffenClans());
  }

  private func Earn(game: GameInstance, id: CName, earned: Bool) -> Void {
    if earned && CyberbaneAPI.UnlockTitle(game, id) {
      MMLog.Info(s"Title earned: \(NameToString(id)).");
    }
  }
}
