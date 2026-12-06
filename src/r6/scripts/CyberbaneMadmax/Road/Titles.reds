module CyberbaneMadmax

// The road's titles, on Cyberbane's Titles page beside its own.
// Registered once a launch (Cyberbane keeps them for as long as the game runs) and unlocked by Cyberbane when MADMAX's
// books say they are earned. None of them changes a number; they are what the road calls V.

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
    this.Add(n"MM_KIN_OF_THE_ALDECALDOS", n"CyberbaneMadmax-Title-Kin", n"CyberbaneMadmax-Title-Kin-How", 48, false);
    this.Add(n"MM_RAFFEN_BANE", n"CyberbaneMadmax-Title-RaffenBane", n"CyberbaneMadmax-Title-RaffenBane-How", 42, false);
    this.Add(n"MM_CONVOY_BREAKER", n"CyberbaneMadmax-Title-ConvoyBreaker", n"CyberbaneMadmax-Title-ConvoyBreaker-How", 40, false);
    this.Add(n"MM_STAR_CATCHER", n"CyberbaneMadmax-Title-StarCatcher", n"CyberbaneMadmax-Title-StarCatcher-How", 38, false);
    this.Add(n"MM_FRIEND_OF_THE_FIRE", n"CyberbaneMadmax-Title-Fire", n"CyberbaneMadmax-Title-Fire-How", 37, false);
    this.Add(n"MM_WORD_KEPT", n"CyberbaneMadmax-Title-WordKept", n"CyberbaneMadmax-Title-WordKept-How", 36, false);
    this.Add(n"MM_RAFFEN", n"CyberbaneMadmax-Title-Raffen", n"CyberbaneMadmax-Title-Raffen-How", 10, true);
    MMLog.Info("The road's titles are on Cyberbane's Titles page.");
  }

  // The name, and the line the Titles page shows for it until it is earned.
  private func Add(id: CName, key: CName, howKey: CName, priority: Int32, hidden: Bool) -> Void {
    let def = new CBTitleDef();
    def.id = id;
    def.display = MMT(key);
    def.priority = priority;
    def.hidden = hidden;
    def.conditionKey = howKey;
    CyberbaneAPI.RegisterTitle(def);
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
