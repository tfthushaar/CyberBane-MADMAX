module CyberbaneMadmax

// The half of MADMAX that talks to Cyberbane's API.
// The nations, the head start, the word on the road, the blood price, each nation's first word as V climbs, and the
// Nations card. Every declaration is guarded, so without the API none of it exists.

@if(ModuleExists("Cyberbane.Api"))
public class MMListener extends CBListener {
  public let core: wref<MMCore>;

  public func OnNpcKilled(game: GameInstance, faction: CName, byV: Bool) -> Void {
    let c = this.core;
    if byV && IsDefined(c) {
      c.NoteKill(game, faction);
    }
  }

  public func OnSettled(game: GameInstance) -> Void {
    let c = this.core;
    if IsDefined(c) {
      c.NoteSettled(game);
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
      c.NoteBorn(game, lifepath);
    }
  }
}

@if(ModuleExists("Cyberbane.Api"))
public class MMCoreAnswers extends CBApiAnswerListener {
  public let core: wref<MMCore>;

  public func OnAnswer(game: GameInstance, token: Int32, choice: Int32, paid: Bool) -> Void {
    let c = this.core;
    if !IsDefined(c) || token != MMTokenBlood() {
      return;
    }
    let clan = MMClanBook.Get(game);
    let price = IsDefined(clan) ? clan.TakeAsk(token) : 0;
    if !c.BloodAnswered(game, choice, paid) && paid {
      MMRefund(game, price, MMAldecaldosSender());
    }
  }
}

// Something a question was open for is settled another way: the question is taken back, so a late answer neither shows
// nor costs anything. Where it can't be (no level 5, or a newer question in the thread), its price stays kept and pays V
// back if V answers anyway.
@if(ModuleExists("Cyberbane.Api"))
public func MMSettleAsk(game: GameInstance, sender: CName, token: Int32) -> Void {
  if MMWithdrawAsk(game, sender, token) {
    let clan = MMClanBook.Get(game);
    if IsDefined(clan) {
      clan.TakeAsk(token);
    }
  }
}

// A job's question taken back: from whoever asks about jobs (MMJobAsker), and from the client's own thread, where a
// game saved before Icarus carried the work (1.0.5 and older) still has it open.
@if(ModuleExists("Cyberbane.Api"))
public func MMSettleJobAsk(game: GameInstance, kind: Int32, offerer: Int32, token: Int32) -> Void {
  let asker = MMJobAsker(kind);
  MMSettleAsk(game, asker, token);
  let before = kind == MMJobRansom() ? MMAldecaldosSender() : MMOffererSender(offerer);
  if NotEquals(before, asker) {
    MMSettleAsk(game, before, token);
  }
}

// Cyberbane took the price of an answer for something already settled (paid another way, lapsed, or over): it goes
// back to V, with a word in the same thread.
@if(ModuleExists("Cyberbane.Api"))
public func MMRefund(game: GameInstance, price: Int32, sender: CName) -> Void {
  if price <= 0 {
    return;
  }
  MMPay(game, price);
  CyberbaneAPI.SendAside(game, sender, MMTf(n"CyberbaneMadmax-Refund", [IntToString(price)]));
  MMLog.Info(s"Paid back \(price) taken for an answer to something already settled.");
}

@if(ModuleExists("Cyberbane.Api"))
public class MMCore extends MMCoreBase {
  private let m_listener: ref<MMListener>;
  private let m_answers: ref<MMCoreAnswers>;
  private let m_bloodAsked: Bool;   // the open blood price has been put this session
  private let m_jobs: ref<MMJobsBase>;
  private let m_card: ref<CBHubCardSpec>;
  private let m_ticks: Int32;
  private let m_quiet: Int32;
  private let m_introTick: Int32;
  // Cyberbane has settled this session, so a birth it was going to announce has been told by now.
  private let m_settled: Bool;
  // The head start was given in this session: a late birth call for the same playthrough is not a second one.
  private let m_startedHere: Bool;
  // The nations that count V as family have been told to the rest of the family this session.
  private let m_kinSaid: Bool;
  // The Nations card is on the Hub this session (with the Nomad Relay site it lives there instead).
  private let m_cardOn: Bool;

  public func Start(game: GameInstance) -> Void {
    this.m_bloodAsked = false;
    this.RegisterNations();
    this.RegisterSenders(game);
    if !IsDefined(this.m_listener) {
      this.m_listener = new MMListener();
      this.m_listener.core = this;
      this.m_answers = new MMCoreAnswers();
      this.m_answers.core = this;
    }
    // Cyberbane's registries live for a session, so everything is registered again each one.
    CyberbaneAPI.RegisterListener(game, this.m_listener);
    this.CheckPlaythrough(game);
    this.MakeCard(game);
    this.ListNations(game);
    if !IsDefined(this.m_jobs) {
      this.m_jobs = MMMakeJobs();
    }
    if IsDefined(this.m_jobs) {
      this.m_jobs.Start(game);
    } else {
      MMLog.Info("Cyberbane's API level 2 (Cyberbane 2.7.5 or later) is not installed: the road offers no work.");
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
    // No head start on record: MADMAX was added to a save Cyberbane already knew, or the birth came before MADMAX
    // listened. Waits until Cyberbane has settled (or long enough), so a birth still on its way comes first.
    if !book.BornApplied() && (this.m_settled || this.m_ticks >= MMConfig.HeadStartWaitTicks() * 6)
       && this.m_ticks >= MMConfig.HeadStartWaitTicks() {
      this.ApplyHeadStart(game, MMLifePath(game));
    }
    // While the story has the stage the word waits, as Cyberbane's own news does.
    let quiet = MMStoryHolds(game);
    if (book.RaffenPending() > 0 || book.BloodPending() > 0) && !quiet {
      this.m_quiet += 1;
      if this.m_quiet >= MMConfig.SettleQuietTicks() {
        this.SettleWord(game, book);
      }
    }
    if this.m_ticks % MMConfig.WatchEveryTicks() == 0 {
      if !quiet {
        this.WatchBands(game, book);
      }
      this.RefreshCard(game, book);
      this.BloodExpiry(game);
      this.BloodAgain(game);
      if !this.m_cardOn && !MMSiteOn(game) {
        this.MakeCard(game);   // the browser's extension was switched off: the card comes back to the Hub
        this.ListNations(game);
      }
    }
  }

  private func S(game: GameInstance) -> ref<MMSettings> {
    let sys = MMSystem.Get(game);
    return IsDefined(sys) ? sys.Settings() : new MMSettings();
  }

  // ---- The nations as Cyberbane factions ----------------------------------------------------------------------

  // Once a launch: Cyberbane's content outlives a session, and an id already taken is refused.
  private func RegisterNations() -> Void {
    let i = 0;
    while i < MMNationCount() {
      let p = CyberbaneAPI.MakeFactionProfile(MMNationAt(i), NameToString(MMNationNameKey(i)), false, true);
      if IsDefined(p) {
        p.nounKey = n"CyberbaneMadmax-Faction-NounNation";
        p.cardLabelKey = n"CyberbaneMadmax-Faction-CardNation";
      }
      if IsDefined(p) && IsDefined(p.code) {
        p.code.forgive = MMConfig.NationForgive();
        p.code.respectKey = MMNationRespectKey(i);
      }
      if CyberbaneAPI.RegisterFaction(p) {
        MMLog.Info(s"Registered the nation \(NameToString(MMNationAt(i))) with Cyberbane.");
      }
      i += 1;
    }
  }

  // MADMAX's own contacts, each a thread of its own.
  private func RegisterSenders(game: GameInstance) -> Void {
    CyberbaneAPI.RegisterSender(game, MMRelaySender(), n"CyberbaneMadmax-Sender-Relay");
    CyberbaneAPI.RegisterSender(game, MMAldecaldosSender(), n"CyberbaneMadmax-Sender-Aldecaldos");
    CyberbaneAPI.RegisterSender(game, MMBakkerSender(), n"CyberbaneMadmax-Sender-Bakker");
    let i = 0;
    while i < MMNationCount() {
      // A name of their own: Cyberbane before 2.9.1 turns down a contact called what a faction is, and the nations never
      // got a word through.
      CyberbaneAPI.RegisterSender(game, MMNationSender(i), MMNationSenderKey(i));
      i += 1;
    }
  }

  // ---- Which playthrough this is ------------------------------------------------------------------------------

  // A book written before a Start over MADMAX didn't hear about belongs to the old playthrough.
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

  public func NoteSettled(game: GameInstance) -> Void {
    this.m_settled = true;
    this.ListNations(game);
  }

  // With the Nomad Relay site on computers' browsers the nations are shown there, so they stay off the Gangs list.
  // Cyberbane keeps that for the session only: said again whenever the world settles.
  private func ListNations(game: GameInstance) -> Void {
    let listed = !MMSiteOn(game);
    let i = 0;
    while i < MMNationCount() {
      MMSetListed(game, MMNationAt(i), listed);
      i += 1;
    }
  }

  public func NoteReset(game: GameInstance, epoch: Int32) -> Void {
    this.ClearBooks(game, epoch);
    this.m_startedHere = false;
    MMLog.Info(s"Cyberbane started over (epoch \(epoch)): MADMAX's books start over with it.");
  }

  // A playthrough Cyberbane had never seen: MADMAX's books are for it from now on, unless MADMAX already started it
  // itself this session (the call came late), when its head start is already given.
  public func NoteBorn(game: GameInstance, lifepath: Int32) -> Void {
    if this.m_startedHere {
      return;
    }
    this.ClearBooks(game, CyberbaneAPI.PlaythroughEpoch(game));
    this.ApplyHeadStart(game, lifepath);
  }

  private func ClearBooks(game: GameInstance, epoch: Int32) -> Void {
    let book = MMBook.Get(game);
    let code = MMCodeBook.Get(game);
    let jobs = MMJobBook.Get(game);
    let clan = MMClanBook.Get(game);
    if IsDefined(book) {
      book.ResetFor(epoch);
    }
    if IsDefined(code) {
      code.Clear();
    }
    if IsDefined(this.m_jobs) {
      this.m_jobs.Reset(game);   // anything of a job leaves the world before its book forgets it
    }
    if IsDefined(jobs) {
      jobs.Clear();
    }
    if IsDefined(clan) {
      clan.Clear();
    }
    let family = MMFamilyBook.Get(game);
    if IsDefined(family) {
      family.Clear();
    }
    this.m_quiet = 0;
  }

  // ---- The head start, once a playthrough --------------------------------------------------------------------

  public func ApplyHeadStart(game: GameInstance, lifepath: Int32) -> Void {
    let book = MMBook.Get(game);
    if !IsDefined(book) || book.BornApplied() || lifepath < 0 {
      return;
    }
    book.SetBornApplied();
    this.m_startedHere = true;
    let texts = this.S(game).texts;
    let clan = MMClanBook.Get(game);
    if lifepath == EnumInt(gamedataLifePath.Nomad) {
      this.AllNations(game, MMConfig.HeadStartNomad(), n"CyberbaneMadmax-History-NomadBorn");
      // Reached by the head start, so no nation says hello in turn: one word from the relay, and V's old clan.
      let band = MMBandOf(MMConfig.HeadStartNomad());
      let i = 0;
      while i < MMNationCount() {
        let b = MMBandKnown();
        while b <= band {
          book.SetBand(i, MMBandBit(b));
          b += 1;
        }
        i += 1;
      }
      if texts {
        CyberbaneAPI.SendAside(game, MMRelaySender(), MMT(n"CyberbaneMadmax-Word-NomadHome"));
        if IsDefined(clan) && clan.BakkerStep() == 0 && CyberbaneAPI.SendAside(game, MMBakkerSender(), MMT(n"CyberbaneMadmax-Bakker-0")) {
          clan.SetBakkerStep(1);
        }
      }
    }
    if lifepath == EnumInt(gamedataLifePath.Corporate) {
      this.AllNations(game, MMConfig.HeadStartCorpo(), n"CyberbaneMadmax-History-CorpoBorn");
      if texts && IsDefined(clan) && !clan.ColdSent()
         && CyberbaneAPI.SendAside(game, MMNationSender(RandRange(0, MMNationCount())), MMT(n"CyberbaneMadmax-Intro-CorpoCold")) {
        clan.SetColdSent();
      }
    }
    MMLog.Info(s"Head start for lifepath \(lifepath).");
  }

  // One change for every nation, with one History line for all of them.
  private func AllNations(game: GameInstance, delta: Float, reason: CName) -> Void {
    let filed = false;
    let i = 0;
    while i < MMNationCount() {
      if CyberbaneAPI.AdjustStanding(game, MMNationAt(i), delta, filed ? n"" : reason) {
        filed = true;
      }
      i += 1;
    }
  }

  // ---- The word on the road ------------------------------------------------------------------------------------

  // Written down as it happens and settled once the fight is over, so a fight is one piece of news.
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
      if !this.OpenBloodPrice(game, blood) {
        this.BloodText(game, book);
      }
      MMLog.Info(s"Word on the road: \(blood) nomads killed, \(down) with every nation.");
    }
  }

  // How long the road waits before talking about the same thing again, by How much you hear.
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
    let now = MMRoadNow(game);
    if !this.S(game).texts || (book.RaffenTextAt() > 0.0 && now - book.RaffenTextAt() < this.TextGap()) {
      return;
    }
    let text = MMPick([n"CyberbaneMadmax-Word-Raffen0", n"CyberbaneMadmax-Word-Raffen1", n"CyberbaneMadmax-Word-Raffen2"]);
    if CyberbaneAPI.SendAside(game, MMRelaySender(), text) {
      book.SetRaffenTextAt(now);
    }
  }

  private func BloodText(game: GameInstance, book: ref<MMBook>) -> Void {
    let now = MMRoadNow(game);
    if !this.S(game).texts || (book.BloodTextAt() > 0.0 && now - book.BloodTextAt() < this.TextGap()) {
      return;
    }
    let text = MMPick([n"CyberbaneMadmax-Word-Blood0", n"CyberbaneMadmax-Word-Blood1"]);
    if CyberbaneAPI.SendAside(game, MMNationSender(RandRange(0, MMNationCount())), text) {
      book.SetBloodTextAt(now);
    }
  }

  // ---- The blood price ------------------------------------------------------------------------------------

  // The clan takes money instead of the grudge, once a month. A second killing inside the month gets no price, and
  // Cyberbane's own Aldecaldo grudge runs as it always does. True when a price was asked.
  private func OpenBloodPrice(game: GameInstance, blood: Int32) -> Bool {
    let clan = MMClanBook.Get(game);
    let jobs = MMJobBook.Get(game);
    let s = this.S(game);
    if !s.bloodPrice || !IsDefined(clan) || clan.BloodOpen() || !CyberbaneAPI.FactionOn(n"Aldecaldos") {
      return false;
    }
    // A thread holds one question: never over a job the Aldecaldos are still waiting to hear back on.
    if IsDefined(jobs) && jobs.State() == MMJobOffered() && jobs.Offerer() == MMOffererAldecaldos() {
      return false;
    }
    MMKinQuestionGone(game);   // it takes the place of theirs, which is put again later
    let now = MMRoadNow(game);
    if clan.BloodSince(now - MMConfig.BloodMonthDays() * MMConfig.SecondsPerDay()) > 0 {
      if s.texts {
        CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMT(n"CyberbaneMadmax-Blood-NoPrice"));
      }
      return true;
    }
    let lives = Min(blood, MMConfig.BloodLivesMax());
    let price = lives * MMConfig.BloodPricePerLife();
    let options: array<String>;
    ArrayPush(options, MMT(n"CyberbaneMadmax-Blood-Pay"));
    ArrayPush(options, MMT(n"CyberbaneMadmax-Blood-Refuse"));
    if !CyberbaneAPI.AskPriced(game, MMAldecaldosSender(), MMTf(n"CyberbaneMadmax-Blood-Ask", [IntToString(price)]),
                               options, price, MMTokenBlood(), this.m_answers) {
      return false;
    }
    clan.OpenBlood(lives, price, now);
    this.m_bloodAsked = true;
    clan.NoteAsk(MMTokenBlood(), price);
    return true;
  }

  // A blood price still open when V loaded: its question went with the session, and is put again.
  private func BloodAgain(game: GameInstance) -> Void {
    let clan = MMClanBook.Get(game);
    let jobs = MMJobBook.Get(game);
    if this.m_bloodAsked || !IsDefined(clan) || !clan.BloodOpen() || MMStoryHolds(game)
       || (IsDefined(jobs) && jobs.State() == MMJobOffered() && jobs.Offerer() == MMOffererAldecaldos()) {
      return;
    }
    this.m_bloodAsked = true;
    MMKinQuestionGone(game);
    let price = clan.BloodPriceOpen();
    let options: array<String>;
    ArrayPush(options, MMT(n"CyberbaneMadmax-Blood-Pay"));
    ArrayPush(options, MMT(n"CyberbaneMadmax-Blood-Refuse"));
    if CyberbaneAPI.AskPriced(game, MMAldecaldosSender(), MMTf(n"CyberbaneMadmax-Blood-Ask", [IntToString(price)]),
                              options, price, MMTokenBlood(), this.m_answers) {
      clan.NoteAsk(MMTokenBlood(), price);
    }
  }

  // True when a price paid for it was used.
  public func BloodAnswered(game: GameInstance, choice: Int32, paid: Bool) -> Bool {
    let clan = MMClanBook.Get(game);
    if !IsDefined(clan) || !clan.BloodOpen() {
      return false;
    }
    let lives = clan.BloodLives();
    clan.CloseBlood();
    let texts = this.S(game).texts;
    if choice == 0 && paid {
      CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", MMConfig.BloodRestorePerLife() * Cast<Float>(lives), n"CyberbaneMadmax-History-BloodPaid");
      this.AllNations(game, MMConfig.NomadBloodPerKill() * Cast<Float>(lives) * this.S(game).nationScale, n"");
      if texts {
        CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMT(n"CyberbaneMadmax-Blood-Paid"));
      }
      return true;
    }
    if texts {
      CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMT(n"CyberbaneMadmax-Blood-Refused"));
    }
    return false;
  }

  // Paid from the Nomad Relay site instead of the phone.
  private func PayBlood(game: GameInstance) -> Void {
    let clan = MMClanBook.Get(game);
    if !IsDefined(clan) || !clan.BloodOpen() {
      return;
    }
    let price = clan.BloodPriceOpen();
    if !MMTake(game, price) {
      CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMTf(n"CyberbaneMadmax-Blood-Short", [IntToString(price)]));
      return;
    }
    this.BloodAnswered(game, 0, true);
    MMSettleAsk(game, MMAldecaldosSender(), MMTokenBlood());
  }

  private func BloodExpiry(game: GameInstance) -> Void {
    let clan = MMClanBook.Get(game);
    if !IsDefined(clan) || !clan.BloodOpen() {
      return;
    }
    if MMRoadNow(game) - clan.BloodAt() > MMConfig.BloodDays() * MMConfig.SecondsPerDay() {
      clan.CloseBlood();
      MMSettleAsk(game, MMAldecaldosSender(), MMTokenBlood());
      if this.S(game).texts {
        CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMT(n"CyberbaneMadmax-Blood-Lapsed"));
      }
    }
  }

  // ---- A nation's first word as V climbs -----------------------------------------------------------------

  // Each band once per playthrough, one nation at a time.
  private func WatchBands(game: GameInstance, book: ref<MMBook>) -> Void {
    if !this.m_kinSaid {
      this.m_kinSaid = true;
      this.SayKin(game, book);
    }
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
            if b == MMBandFamily() {
              MMEmit(game, n"Madmax/Adopted", MMNationAt(i), 1);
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

  // Madmax/Adopted for every nation that already counts V as family, once a session, so the Corpo Expansion keeps no
  // save data of its own for it.
  private func SayKin(game: GameInstance, book: ref<MMBook>) -> Void {
    let bit = MMBandBit(MMBandFamily());
    let i = 0;
    while i < MMNationCount() {
      if book.HasBand(i, bit) {
        MMEmit(game, n"Madmax/Adopted", MMNationAt(i), 1);
      }
      i += 1;
    }
  }

  // ---- The Nations card on the Hub's Gangs page ------------------------------------------------------------

  // With the Nomad Relay site on computers' browsers, the card lives there and the Hub is spared it.
  private func MakeCard(game: GameInstance) -> Void {
    if !IsDefined(this.m_card) {
      this.m_card = new CBHubCardSpec();
      this.m_card.id = n"MMNations";
      this.m_card.titleKey = n"CyberbaneMadmax-Hub-NationsTitle";
      MMCardOrder(this.m_card, MMConfig.CardOrderNations());
    }
    this.RefreshCard(game, MMBook.Get(game));
    if MMSiteOn(game) {
      MMLog.Info("The Nations are on the Nomad Relay site, on any computer, and off the Hub.");
      return;
    }
    this.m_cardOn = true;
    CyberbaneAPI.RegisterGangsRow(game, this.m_card, null);
  }

  // ---- The Nomad Relay site ----------------------------------------------------------------------------------

  public func SitePage(game: GameInstance, page: Int32) -> ref<MMPage> {
    if page == MMPageRoad() {
      let road = IsDefined(this.m_jobs) ? this.m_jobs.RoadPage(game) : null;
      if !IsDefined(road) {
        road = new MMPage();
        road.title = MMT(n"CyberbaneMadmax-Hub-RoadTitle");
        road.subtitle = MMT(n"CyberbaneMadmax-Site-NoRoad");
      }
      return road;
    }
    if page == MMPageClans() {
      return this.ClansPage(game);
    }
    if !IsDefined(this.m_card) {
      return null;
    }
    let book = MMBook.Get(game);
    this.RefreshCard(game, book);
    let p = new MMPage();
    p.title = MMT(this.m_card.titleKey);
    p.subtitle = this.m_card.subtitle;
    p.lines = this.m_card.lines;
    return p;
  }

  public func SiteAction(game: GameInstance, page: Int32, action: Int32) -> Void {
    if page == MMPageRoad() && IsDefined(this.m_jobs) {
      this.m_jobs.SiteAction(game, action);
    }
    if page == MMPageClans() && action == 0 {
      this.PayBlood(game);
    }
  }

  // The clans: the blood price, kinship, the cold shoulder, and how far V is from each of the road's titles.
  private func ClansPage(game: GameInstance) -> ref<MMPage> {
    let p = new MMPage();
    p.title = MMT(n"CyberbaneMadmax-Site-ClansTitle");
    let clan = MMClanBook.Get(game);
    let jobs = MMJobBook.Get(game);
    let code = MMCodeBook.Get(game);
    if !IsDefined(clan) || !IsDefined(jobs) || !IsDefined(code) {
      return p;
    }
    let lines: array<String>;
    let actions: array<String>;
    if clan.BloodOpen() {
      let left = MaxF(MMConfig.BloodDays() * MMConfig.SecondsPerDay() - (MMRoadNow(game) - clan.BloodAt()), 0.0);
      let hours = Max(1, CeilF(left / 3600.0));
      ArrayPush(lines, MMTf(n"CyberbaneMadmax-Site-BloodOpen", [IntToString(clan.BloodLives()), IntToString(clan.BloodPriceOpen()),
                                                                  IntToString(hours)]));
      ArrayPush(actions, MMTf(n"CyberbaneMadmax-Site-PayBlood", [IntToString(clan.BloodPriceOpen())]));
    } else {
      ArrayPush(lines, MMT(n"CyberbaneMadmax-Site-BloodNone"));
    }
    ArrayPush(lines, MMT(clan.Kin() ? n"CyberbaneMadmax-Site-Kin" : n"CyberbaneMadmax-Site-NotKin"));
    if clan.ColdUntil() > 0.0 {
      ArrayPush(lines, MMT(n"CyberbaneMadmax-Site-Cold"));
    }
    ArrayPush(lines, MMTf(n"CyberbaneMadmax-Site-Ransoms", [IntToString(clan.RansomsPaid())]));
    let family = MMFamilyBook.Get(game);
    if IsDefined(family) {
      if family.PyreDue() > 0.0 {
        ArrayPush(lines, MMT(n"CyberbaneMadmax-Site-PyreDue"));
      }
      if family.Warlord() > 0 {
        ArrayPush(lines, MMT(n"CyberbaneMadmax-Site-TollHeld"));
      }
      if family.TollsBroken() > 0 {
        ArrayPush(lines, MMTf(n"CyberbaneMadmax-Site-TollsBroken", [IntToString(family.TollsBroken())]));
      }
    }
    ArrayPush(lines, MMT(n"CyberbaneMadmax-Site-TitlesHead"));
    ArrayPush(lines, MMTf(n"CyberbaneMadmax-Site-TitleCamps", [IntToString(jobs.Done(MMJobCamp())), IntToString(MMConfig.TitleCamps())]));
    ArrayPush(lines, MMTf(n"CyberbaneMadmax-Site-TitleConvoys", [IntToString(jobs.Done(MMJobConvoy())), IntToString(MMConfig.TitleConvoys())]));
    ArrayPush(lines, MMTf(n"CyberbaneMadmax-Site-TitleRaffen", [IntToString(clan.RaffenEnded()), IntToString(MMConfig.TitleRaffen())]));
    ArrayPush(lines, MMTf(n"CyberbaneMadmax-Site-TitleStars", [IntToString(jobs.Done(MMJobStar())), IntToString(MMConfig.TitleStars())]));
    ArrayPush(lines, MMTf(n"CyberbaneMadmax-Site-TitleWord", [IntToString(code.Kept()), IntToString(MMConfig.TitleWordKept()),
                                                                IntToString(code.Broken())]));
    p.subtitle = MMT(clan.Kin() ? n"CyberbaneMadmax-Site-ClansKin" : n"CyberbaneMadmax-Site-ClansSubtitle");
    p.lines = lines;
    p.actions = actions;
    return p;
  }

  // The Hub reads the card each time it draws.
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
    let esteem = MMEsteem(game, n"Badlands");
    if esteem >= 0.0 {
      ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-EsteemLine", [IntToString(RoundF(esteem))]));
    }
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
