module CyberbaneMadmax

// The half of MADMAX that talks to Cyberbane (extension API level 1, module Cyberbane.Api).
//
// Every declaration here is guarded: without Cyberbane's API in the build, none of it exists and Core/Bridge.reds hands
// the session no core. Everything Cyberbane does for MADMAX goes through CyberbaneAPI, never Cyberbane's internals, which
// change between releases.
//
// This milestone (M1, nomad.md 18): the Nations as standing-only factions, the head start by lifepath, the word on the road
// (raffen put down, nomad blood spilled), each nation's first word to V as V climbs, and the Nations' card on the Hub.

// What Cyberbane tells MADMAX, on Cyberbane's own tick (never inside a game event).
@if(ModuleExists("Cyberbane.Api"))
public class MMListener extends CBListener {
  public let core: wref<MMCore>;

  public func OnNpcKilled(game: GameInstance, faction: CName, byV: Bool) -> Void {
    let c = this.core;
    if byV && IsDefined(c) {
      c.NoteKill(game, faction);
    }
  }

  public func OnPlaythroughReset(game: GameInstance, epoch: Int32) -> Void {
    let c = this.core;
    if IsDefined(c) {
      c.NoteReset(game, epoch);
    }
  }

  public func OnPlaythroughBorn(game: GameInstance, lifepath: Int32) -> Void {
    let c = this.core;
    if IsDefined(c) {
      c.ApplyHeadStart(game, lifepath);
    }
  }
}

@if(ModuleExists("Cyberbane.Api"))
public class MMCore extends MMCoreBase {
  private let m_listener: ref<MMListener>;
  private let m_jobs: ref<MMJobsBase>;
  private let m_card: ref<CBHubCardSpec>;
  private let m_ticks: Int32;
  // Ticks since the last kill that counts for the road; the word goes out once the fight has gone quiet.
  private let m_quiet: Int32;
  // The tick a nation last said its first word to V (0 for none yet this session).
  private let m_introTick: Int32;

  // ---- The session ----------------------------------------------------------------------------------

  public func Start(game: GameInstance) -> Void {
    this.RegisterNations();
    this.RegisterSenders(game);
    if !IsDefined(this.m_listener) {
      this.m_listener = new MMListener();
      this.m_listener.core = this;
    }
    // Cyberbane's registries live for a session, so everything is registered again each one.
    CyberbaneAPI.RegisterListener(game, this.m_listener);
    this.CheckPlaythrough(game);
    this.MakeCard(game);
    // The road's jobs, on API level 2 (Cyberbane 2.7.5 or later); without it there are none and the rest still works.
    if !IsDefined(this.m_jobs) {
      this.m_jobs = MMMakeJobs();
    }
    if IsDefined(this.m_jobs) {
      this.m_jobs.Start(game);
    } else {
      MMLog.Info("Cyberbane's API level 2 (Cyberbane 2.7.5 or later) is not installed: the road offers no jobs.");
    }
    MMLog.Info(s"MADMAX \(MMVersion()) started on Cyberbane's extension API level \(CyberbaneAPI.ApiLevel()) (built for \(MMApiLevelBuiltFor())).");
  }

  public func Stop(game: GameInstance) -> Void {
    if IsDefined(this.m_listener) {
      CyberbaneAPI.UnregisterListener(game, this.m_listener);
    }
    if IsDefined(this.m_jobs) {
      this.m_jobs.Stop(game);
    }
  }

  public func Tick(game: GameInstance) -> Void {
    let book = MMBook.Get(game);
    if !IsDefined(book) || !CyberbaneAPI.IsEnabled() {
      return;
    }
    this.m_ticks += 1;
    // A playthrough with no head start on record: MADMAX installed on a save Cyberbane already knew, or the birth call
    // came before MADMAX was listening. After Cyberbane's own first ticks, which may start the playthrough over.
    if !book.BornApplied() && this.m_ticks >= MMConfig.HeadStartWaitTicks() {
      this.ApplyHeadStart(game, MMLifePath(game));
    }
    if book.RaffenPending() > 0 || book.BloodPending() > 0 {
      this.m_quiet += 1;
      if this.m_quiet >= MMConfig.SettleQuietTicks() {
        this.SettleWord(game, book);
      }
    }
    if this.m_ticks % MMConfig.WatchEveryTicks() == 0 {
      this.WatchBands(game, book);
      this.RefreshCard(game, book);
    }
  }

  private func S(game: GameInstance) -> ref<MMSettings> {
    let sys = MMSystem.Get(game);
    return IsDefined(sys) ? sys.Settings() : new MMSettings();
  }

  // ---- The Nations as Cyberbane factions -----------------------------------------------------------------

  // Standing-only: standing, decay and a posture with V, and nobody ever sent (CyberbaneAPI.MakeFactionProfile). Once a
  // launch: Cyberbane's content outlives a session, and RegisterFaction refuses an id it already has.
  private func RegisterNations() -> Void {
    let i = 0;
    while i < MMNationCount() {
      let p = CyberbaneAPI.MakeFactionProfile(MMNationAt(i), NameToString(MMNationNameKey(i)), false, true);
      if IsDefined(p) {
        // A nation, never a gang (nomad.md 5.1): the word Cyberbane uses for them, and the label on their card.
        p.nounKey = n"CyberbaneMadmax-Faction-NounNation";
        p.cardLabelKey = n"CyberbaneMadmax-Faction-CardNation";
      }
      if IsDefined(p) && IsDefined(p.code) {
        p.code.forgive = MMConfig.NationForgive();   // the nations remember
        p.code.respectKey = MMNationRespectKey(i);
      }
      if CyberbaneAPI.RegisterFaction(p) {
        MMLog.Info(s"Registered the nation \(NameToString(MMNationAt(i))) with Cyberbane.");
      }
      i += 1;
    }
  }

  private func RegisterSenders(game: GameInstance) -> Void {
    CyberbaneAPI.RegisterSender(game, MMDustSender(), n"CyberbaneMadmax-Sender-Dust");
    CyberbaneAPI.RegisterSender(game, MMAldecaldosSender(), n"CyberbaneMadmax-Sender-Aldecaldos");
    let i = 0;
    while i < MMNationCount() {
      CyberbaneAPI.RegisterSender(game, MMNationSender(i), MMNationNameKey(i));
      i += 1;
    }
  }

  // ---- Which playthrough this is ------------------------------------------------------------------------

  // MADMAX's books belong to the playthrough they were written in. Cyberbane counts its Start overs in the save; a book
  // written before a Start over MADMAX did not hear about (it was not installed, or not listening) starts over too.
  private func CheckPlaythrough(game: GameInstance) -> Void {
    let book = MMBook.Get(game);
    if !IsDefined(book) {
      return;
    }
    let epoch = CyberbaneAPI.PlaythroughEpoch(game);
    if book.Seen() && book.Epoch() != epoch {
      this.ClearBooks(game, epoch);
      MMLog.Info("Cyberbane was started over while MADMAX was not listening: MADMAX's books start over with it.");
      return;
    }
    book.MarkSeen(epoch);
  }

  public func NoteReset(game: GameInstance, epoch: Int32) -> Void {
    this.ClearBooks(game, epoch);
    MMLog.Info(s"Cyberbane started over (epoch \(epoch)): MADMAX's books start over with it.");
  }

  private func ClearBooks(game: GameInstance, epoch: Int32) -> Void {
    let book = MMBook.Get(game);
    let code = MMCodeBook.Get(game);
    let jobs = MMJobBook.Get(game);
    if IsDefined(book) {
      book.ResetFor(epoch);
    }
    if IsDefined(code) {
      code.Clear();
    }
    if IsDefined(this.m_jobs) {
      this.m_jobs.Reset(game);   // takes anything of a job out of the world before its book forgets it
    }
    if IsDefined(jobs) {
      jobs.Clear();
    }
    this.m_quiet = 0;
  }

  // ---- The head start (nomad.md 6.3) ------------------------------------------------------------------------

  // Once a playthrough: a Nomad is known to every nation, a Corpo starts a little cold, a Street Kid as a stranger.
  public func ApplyHeadStart(game: GameInstance, lifepath: Int32) -> Void {
    let book = MMBook.Get(game);
    if !IsDefined(book) || book.BornApplied() || lifepath < 0 {
      return;
    }
    book.SetBornApplied();
    let delta = 0.0;
    let reason = n"";
    if lifepath == EnumInt(gamedataLifePath.Nomad) {
      delta = MMConfig.HeadStartNomad();
      reason = n"CyberbaneMadmax-History-NomadBorn";
    }
    if lifepath == EnumInt(gamedataLifePath.Corporate) {
      delta = MMConfig.HeadStartCorpo();
      reason = n"CyberbaneMadmax-History-CorpoBorn";
    }
    if delta == 0.0 {
      MMLog.Info("Head start: none for this lifepath; every nation starts as a stranger.");
      return;
    }
    this.AllNations(game, delta, reason);
    // The bands the head start reaches are known from the start: no hello from each nation in turn, one word from the road.
    let band = MMBandOf(delta);
    let i = 0;
    while i < MMNationCount() {
      let b = MMBandKnown();
      while b <= band {
        book.SetBand(i, MMBandBit(b));
        b += 1;
      }
      i += 1;
    }
    if lifepath == EnumInt(gamedataLifePath.Nomad) && this.S(game).texts {
      CyberbaneAPI.SendAside(game, MMDustSender(), MMT(n"CyberbaneMadmax-Word-NomadHome"));
    }
    MMLog.Info(s"Head start for lifepath \(lifepath): \(delta) with every nation.");
  }

  // One change for every nation. The History gets one line for all of them, on the first nation that took it.
  private func AllNations(game: GameInstance, delta: Float, reason: CName) -> Void {
    let filed = false;
    let i = 0;
    while i < MMNationCount() {
      let ok = CyberbaneAPI.AdjustStanding(game, MMNationAt(i), delta, filed ? n"" : reason);
      if ok {
        filed = true;
      }
      i += 1;
    }
  }

  // ---- The word on the road (nomad.md 6.2: raffen are everybody's enemy) ----------------------------------------

  // Written down as it happens; turned into standing once the fight is over (SettleWord), so a fight is one piece of news.
  public func NoteKill(game: GameInstance, faction: CName) -> Void {
    let s = this.S(game);
    let book = MMBook.Get(game);
    if !s.enabled || !s.nations || !IsDefined(book) {
      return;
    }
    if Equals(faction, n"Wraiths") && s.raffenWord {
      book.AddRaffen();
      this.m_quiet = 0;
    }
    if Equals(faction, n"Aldecaldos") && s.nomadBlood {
      book.AddBlood();
      this.m_quiet = 0;
    }
  }

  private func SettleWord(game: GameInstance, book: ref<MMBook>) -> Void {
    let scale = this.S(game).nationScale;
    let raffen = book.RaffenPending();
    let blood = book.BloodPending();
    book.ClearPending();
    this.m_quiet = 0;
    if raffen > 0 {
      let up = MinF(Cast<Float>(raffen) * MMConfig.RaffenWordPerKill(), MMConfig.RaffenWordCap()) * scale;
      this.AllNations(game, up, n"CyberbaneMadmax-History-RaffenWord");
      if raffen >= MMConfig.RaffenWordTextMin() {
        this.RaffenText(game, book);
      }
      MMLog.Info(s"Word on the road: \(raffen) raffen put down, \(up) with every nation.");
    }
    if blood > 0 {
      let down = -MinF(Cast<Float>(blood) * MMConfig.NomadBloodPerKill(), MMConfig.NomadBloodCap()) * scale;
      this.AllNations(game, down, n"CyberbaneMadmax-History-NomadBlood");
      this.BloodText(game, book);
      MMLog.Info(s"Word on the road: \(blood) nomads killed, \(down) with every nation.");
    }
  }

  // How long the road waits before talking about the same kind of thing again, by How much you hear.
  private func TextGap() -> Float {
    let amount = CyberbaneAPI.HowMuchYouHear();
    if amount >= 2 {
      return 4.0 * MMConfig.SecondsPerDay();
    }
    if amount == 1 {
      return 2.0 * MMConfig.SecondsPerDay();
    }
    return MMConfig.SecondsPerDay();
  }

  private func RaffenText(game: GameInstance, book: ref<MMBook>) -> Void {
    let now = MMGameSeconds(game);
    if !this.S(game).texts || (book.RaffenTextAt() > 0.0 && now - book.RaffenTextAt() < this.TextGap()) {
      return;
    }
    let text = MMPick([n"CyberbaneMadmax-Word-Raffen0", n"CyberbaneMadmax-Word-Raffen1", n"CyberbaneMadmax-Word-Raffen2"]);
    if CyberbaneAPI.SendAside(game, MMDustSender(), text) {
      book.SetRaffenTextAt(now);
    }
  }

  private func BloodText(game: GameInstance, book: ref<MMBook>) -> Void {
    let now = MMGameSeconds(game);
    if !this.S(game).texts || (book.BloodTextAt() > 0.0 && now - book.BloodTextAt() < this.TextGap()) {
      return;
    }
    let nation = RandRange(0, MMNationCount());
    let text = MMPick([n"CyberbaneMadmax-Word-Blood0", n"CyberbaneMadmax-Word-Blood1"]);
    if CyberbaneAPI.SendAside(game, MMNationSender(nation), text) {
      book.SetBloodTextAt(now);
    }
  }

  // ---- A nation's first word as V climbs ---------------------------------------------------------------------

  // Each band once per playthrough (MMBook bits), one nation at a time, a minute apart at least.
  private func WatchBands(game: GameInstance, book: ref<MMBook>) -> Void {
    let i = 0;
    while i < MMNationCount() {
      let band = MMBandOf(CyberbaneAPI.GetStanding(game, MMNationAt(i)));
      let b = MMBandKnown();
      while b <= band {
        let bit = MMBandBit(b);
        if bit != 0 && !book.HasBand(i, bit) {
          if this.m_introTick == 0 || this.m_ticks - this.m_introTick >= MMConfig.IntroGapTicks() {
            book.SetBand(i, bit);
            this.m_introTick = this.m_ticks;
            if this.S(game).texts {
              CyberbaneAPI.SendAside(game, MMNationSender(i), MMT(MMBandIntroKey(i, b)));
            }
            MMLog.Info(s"\(NameToString(MMNationAt(i))) now counts V as band \(b).");
          }
          return;
        }
        b += 1;
      }
      i += 1;
    }
  }

  // ---- The Nations' card on the Hub (Gangs page) -----------------------------------------------------------

  private func MakeCard(game: GameInstance) -> Void {
    if !IsDefined(this.m_card) {
      this.m_card = new CBHubCardSpec();
      this.m_card.id = n"MMNations";
      this.m_card.titleKey = n"CyberbaneMadmax-Hub-NationsTitle";
    }
    this.RefreshCard(game, MMBook.Get(game));
    CyberbaneAPI.RegisterGangsRow(game, this.m_card, null);
  }

  // The Hub reads the card each time it draws, so changing it here is all it takes.
  private func RefreshCard(game: GameInstance, book: ref<MMBook>) -> Void {
    if !IsDefined(this.m_card) || !IsDefined(book) {
      return;
    }
    let code = MMCodeBook.Get(game);
    let kept = IsDefined(code) ? code.Kept() : 0;
    let failed = IsDefined(code) ? code.Failed() : 0;
    let broken = IsDefined(code) ? code.Broken() : 0;
    let lines: array<String>;
    let best = MMBandShutOut();
    let worst = MMBandFamily();
    let total = 0.0;
    let i = 0;
    while i < MMNationCount() {
      let standing = CyberbaneAPI.GetStanding(game, MMNationAt(i));
      let band = MMBandOf(standing);
      best = Max(best, band);
      worst = Min(worst, band);
      total += standing;
      ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-NationLine",
                            [MMT(MMNationNameKey(i)), MMT(MMBandKey(band)), MMT(MMNationWorkKey(i))]));
      i += 1;
    }
    ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-BestMeans", [MMT(MMBandKey(best)), MMT(MMBandMeansKey(best))]));
    ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-RoadLine", [IntToString(book.RaffenTotal()), IntToString(book.BloodTotal())]));
    ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-CodeLine", [IntToString(kept), IntToString(failed), IntToString(broken)]));
    this.m_card.lines = lines;
    this.m_card.subtitle = MMTf(n"CyberbaneMadmax-Hub-NationsSubtitle", [MMT(MMBandKey(best))]);
    let colour = CBHubCardDim();
    if best >= MMBandKnown() {
      colour = CBHubCardCyan();
    }
    if best >= MMBandTrusted() {
      colour = CBHubCardGreen();
    }
    if worst == MMBandShutOut() {
      colour = CBHubCardRed();
    }
    this.m_card.colour = colour;
    let average = total / Cast<Float>(MMNationCount());
    this.m_card.pips = Clamp(RoundF((average + 100.0) / 40.0), 0, 5);
  }
}
