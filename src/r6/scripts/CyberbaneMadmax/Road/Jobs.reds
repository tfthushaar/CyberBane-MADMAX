module CyberbaneMadmax

// The road's jobs (nomad.md 7 and 8), on Cyberbane's extension API level 2 (module Cyberbane.Api2, Cyberbane 2.7.5).
//
// One job at a time, offered by text while V is out in the Badlands: a corporate convoy to stop, a camp under raid, a
// downed AV, a nomad haul to ride with, a raffen to hunt. Accepting is a promise (the Nomad Code); how it ends moves V's
// standing with whoever offered it, and a broken promise reaches every nation. Everything in the world (cars, people,
// pins, loot) is asked of Cyberbane, which places it out of V's sight, keeps it under its 18-spawn ceiling and removes it
// the safe way; nothing here touches an NPC or a vehicle itself.
//
// Clocks run on Cyberbane's settled tick (CBListener.OnTick), never inside a game event. A question's answer arrives on the
// same tick (2.7.5). The job's book is saved; Cyberbane's registries are not, so after a load a job that had not started
// yet is asked for again and one under way ends as lost, nobody's fault.

@if(ModuleExists("Cyberbane.Api2"))
public class MMJobListener extends CBListener {
  public let jobs: wref<MMJobs>;

  public func OnTick(game: GameInstance) -> Void {
    let j = this.jobs;
    if IsDefined(j) {
      j.Tick(game);
    }
  }

  public func OnNpcKilled(game: GameInstance, faction: CName, byV: Bool) -> Void {
    let j = this.jobs;
    if IsDefined(j) && byV && Equals(faction, n"Wraiths") {
      j.NoteWraithKill();
    }
  }

  public func OnRivalEvent(game: GameInstance, rivalId: Int32, kind: CName) -> Void {
    let j = this.jobs;
    if IsDefined(j) {
      j.NoteRival(game, rivalId, kind);
    }
  }
}

@if(ModuleExists("Cyberbane.Api2"))
public class MMAnswers extends CBApiAnswerListener {
  public let jobs: wref<MMJobs>;

  public func OnAnswer(game: GameInstance, token: Int32, choice: Int32, paid: Bool) -> Void {
    let j = this.jobs;
    if IsDefined(j) {
      j.OnAnswer(game, token, choice, paid);
    }
  }
}

@if(ModuleExists("Cyberbane.Api2"))
public class MMHubActions extends CBHubActionListener {
  public let jobs: wref<MMJobs>;

  public func OnHubAction(game: GameInstance, cardId: CName, action: Int32) -> Void {
    let j = this.jobs;
    if IsDefined(j) && Equals(cardId, n"MMRoad") && action == 0 {
      j.PayShares(game);
    }
  }
}

// Tokens for questions by text: a job's own serial, a downed AV's black box, and a nation's Share.
public func MMTokenBox() -> Int32 = 900000
public func MMTokenShare() -> Int32 = 910000

@if(ModuleExists("Cyberbane.Api2"))
public class MMJobs extends MMJobsBase {
  private let m_listener: ref<MMJobListener>;
  private let m_answers: ref<MMAnswers>;
  private let m_actions: ref<MMHubActions>;
  private let m_camp: ref<MMCampHandler>;
  private let m_star: ref<MMStarHandler>;
  private let m_card: ref<CBHubCardSpec>;
  private let m_ticks: Int32;
  // This session's part of the current job: whether its world part was asked for, and the handles Cyberbane gave.
  private let m_started: Bool;
  private let m_convoy: Int32;
  private let m_ambush: Int32;
  private let m_pin: Int32;
  private let m_nearTicks: Int32;
  // A broken convoy's loot, waiting for V to be near enough for Cyberbane to lay it.
  private let m_lootAt: Vector4;
  private let m_lootTier: Int32;
  private let m_lootTries: Int32;
  // The tick V last put a Wraith down, to tell V's kill of a hunted raffen from somebody else's.
  private let m_wraithTick: Int32;
  // An event's start as Cyberbane set it (on the quarter hour), handed back by a handler's Announce.
  public let eventFrom: Float;
  // The black box question: the corporation whose AV it was, while it waits for V's answer.
  private let m_boxCorp: Int32;
  private let m_boxOpen: Bool;
  private let m_whyAt: Float;

  // ---- The session ----------------------------------------------------------------------------------------------

  public func Start(game: GameInstance) -> Void {
    if !IsDefined(this.m_listener) {
      this.m_listener = new MMJobListener();
      this.m_listener.jobs = this;
      this.m_answers = new MMAnswers();
      this.m_answers.jobs = this;
      this.m_actions = new MMHubActions();
      this.m_actions.jobs = this;
      this.m_camp = new MMCampHandler();
      this.m_camp.jobs = this;
      this.m_star = new MMStarHandler();
      this.m_star.jobs = this;
    }
    CyberbaneAPI.RegisterListener(game, this.m_listener);
    CyberbaneAPI.RegisterEventKind(game, MMEventCamp(), this.m_camp, n"CyberbaneMadmax-Event-Camp");
    CyberbaneAPI.RegisterEventKind(game, MMEventStar(), this.m_star, n"CyberbaneMadmax-Event-Star");
    this.MakeCard(game);
    MMLog.Info("The road's jobs are on (Cyberbane API level 2).");
  }

  public func Stop(game: GameInstance) -> Void {
    this.ReleaseWorld(game);
    CyberbaneAPI.UnregisterListener(game, this.m_listener);
  }

  // Start over: anything of the job in the world goes; the book is cleared by the core.
  public func Reset(game: GameInstance) -> Void {
    this.ReleaseWorld(game);
    this.m_boxOpen = false;
  }

  private func S(game: GameInstance) -> ref<MMSettings> {
    let sys = MMSystem.Get(game);
    return IsDefined(sys) ? sys.Settings() : new MMSettings();
  }

  public func Tick(game: GameInstance) -> Void {
    let book = MMJobBook.Get(game);
    let s = this.S(game);
    if !IsDefined(book) {
      return;
    }
    this.m_ticks += 1;
    CyberbaneAPI.SetEventKindOn(game, MMEventCamp(), s.enabled && s.jobs && s.jobCamps);
    CyberbaneAPI.SetEventKindOn(game, MMEventStar(), s.enabled && s.jobs && s.jobStars);
    this.LootTick(game);
    if !s.enabled || !CyberbaneAPI.IsEnabled() {
      return;
    }
    if book.Kind() == MMJobNone() {
      this.MaybeOffer(game, book, s);
    } else {
      this.Run(game, book);
    }
    if s.share && this.m_ticks % 15 == 7 {
      this.SharesTick(game, book);
    }
    if this.m_ticks % 5 == 0 {
      this.RefreshCard(game, book);
    }
  }

  // ---- Who is where, and who stands where with V ----------------------------------------------------------------

  private func InBadlands(game: GameInstance) -> Bool {
    return Equals(CyberbaneAPI.CurrentDistrict(game), n"Badlands");
  }

  private func Band(game: GameInstance, nation: Int32) -> Int32 {
    return MMBandOf(CyberbaneAPI.GetStanding(game, MMNationAt(nation)));
  }

  // A nation at this band or better, picked at random among those that are; -1 for none.
  private func NationAtLeast(game: GameInstance, band: Int32) -> Int32 {
    let fit: array<Int32>;
    let i = 0;
    while i < MMNationCount() {
      if this.Band(game, i) >= band {
        ArrayPush(fit, i);
      }
      i += 1;
    }
    let n = ArraySize(fit);
    return n > 0 ? fit[RandRange(0, n)] : -1;
  }

  private func AldecaldosWelcome(game: GameInstance) -> Bool {
    return CyberbaneAPI.FactionOn(n"Aldecaldos") && CyberbaneAPI.GetStanding(game, n"Aldecaldos") > -20.0;
  }

  // Every faction a job puts people of in the world must be switched on under Cyberbane's Factions, or Cyberbane refuses
  // them (RequestGroup, RequestConvoy) and the job could only fail. Asked before a job is offered, never after.
  private func WraithsOn() -> Bool {
    return CyberbaneAPI.FactionOn(n"Wraiths");
  }

  private func CorpOn(corp: Int32) -> Bool {
    let f = MMCorpFaction(corp);
    return !IsNameValid(f) || CyberbaneAPI.FactionOn(f);
  }

  private func IsNight(game: GameInstance) -> Bool {
    let ts = GameInstance.GetTimeSystem(game);
    if !IsDefined(ts) {
      return false;
    }
    let h = GameTime.Hours(ts.GetGameTime());
    return h >= 21 || h < 5;
  }

  private func VPos(game: GameInstance) -> Vector4 {
    let player = GetPlayer(game);
    return IsDefined(player) ? player.GetWorldPosition() : new Vector4(0.0, 0.0, 0.0, 1.0);
  }

  // ---- Offering a job ---------------------------------------------------------------------------------------------

  private func MaybeOffer(game: GameInstance, book: ref<MMJobBook>, s: ref<MMSettings>) -> Void {
    if !s.jobs || !this.InBadlands(game) {
      return;
    }
    let now = MMGameSeconds(game);
    if book.NextAt() <= 0.0 {
      book.SetNextAt(now + MMConfig.JobFirstDelay());
      return;
    }
    if now < book.NextAt() || this.m_ticks % MMConfig.JobLookEveryTicks() != 0 {
      return;
    }
    let early = CyberbaneAPI.BeforeYoureKnownHolds(game);
    let kinds: array<Int32>;
    if s.jobConvoys {
      ArrayPush(kinds, MMJobConvoy());
      ArrayPush(kinds, MMJobConvoy());
      ArrayPush(kinds, MMJobConvoy());
    }
    if s.jobCamps && this.AldecaldosWelcome(game) && this.WraithsOn() {
      ArrayPush(kinds, MMJobCamp());
      if !s.nightRaids || this.IsNight(game) {
        ArrayPush(kinds, MMJobCamp());
        ArrayPush(kinds, MMJobCamp());
      }
    }
    if s.jobStars && !early && this.WraithsOn() && this.Band(game, MMNationIndex(n"MetaCorp")) >= MMBandKnown() {
      ArrayPush(kinds, MMJobStar());
      ArrayPush(kinds, MMJobStar());
    }
    if s.jobHauls && !early && this.Band(game, MMNationIndex(n"Jodes")) >= MMBandKnown() {
      ArrayPush(kinds, MMJobHaul());
      ArrayPush(kinds, MMJobHaul());
    }
    if s.jobHunts && this.AldecaldosWelcome(game) && this.WraithsOn() && this.HuntTarget(game) > 0 {
      ArrayPush(kinds, MMJobHunt());
      ArrayPush(kinds, MMJobHunt());
    }
    // Each kind tried once, in a random order weighted by how often it is listed.
    while ArraySize(kinds) > 0 {
      let k = RandRange(0, ArraySize(kinds));
      let kind = kinds[k];
      if this.Offer(game, book, kind) {
        return;
      }
      let i = ArraySize(kinds) - 1;
      while i >= 0 {
        if kinds[i] == kind {
          ArrayErase(kinds, i);
        }
        i -= 1;
      }
    }
    book.SetNextAt(now + MMConfig.JobRetryGap());
    this.Why(game, "no job fits right now (no place, no nation that knows V well enough, or the event slot is taken)");
  }

  private func Offer(game: GameInstance, book: ref<MMJobBook>, kind: Int32) -> Bool {
    if kind == MMJobConvoy() { return this.OfferConvoy(game, book); }
    if kind == MMJobCamp() { return this.OfferCamp(game, book); }
    if kind == MMJobStar() { return this.OfferStar(game, book); }
    if kind == MMJobHaul() { return this.OfferHaul(game, book); }
    if kind == MMJobHunt() { return this.OfferHunt(game, book); }
    return false;
  }

  // A route: a start V can reach by the time it sets off, and an end well beyond it. Fast-travel points of the Badlands,
  // where somebody can stand (CyberbaneAPI.FindPlaces).
  private func PickRoute(game: GameInstance, out start: Vector4, out startName: String, out end: Vector4, out endName: String) -> Bool {
    let positions: array<Vector4>;
    let names: array<String>;
    let n = CyberbaneAPI.FindPlaces(game, n"Badlands", 100.0, MMConfig.PlacesMax(), positions, names);
    if n < 2 {
      return false;
    }
    let v = this.VPos(game);
    let best = -1;
    let bestGap = 100000.0;
    let i = 0;
    while i < Min(ArraySize(positions), ArraySize(names)) {
      let d = Vector4.Distance(v, positions[i]);
      if d >= MMConfig.RouteStartMin() && d <= MMConfig.RouteStartMax() && AbsF(d - 500.0) < bestGap {
        best = i;
        bestGap = AbsF(d - 500.0);
      }
      i += 1;
    }
    if best < 0 {
      return false;
    }
    let far = -1;
    let farD = 0.0;
    let j = 0;
    while j < Min(ArraySize(positions), ArraySize(names)) {
      let d = Vector4.Distance(positions[best], positions[j]);
      if j != best && d >= MMConfig.RouteEndMin() && d > farD {
        far = j;
        farD = d;
      }
      j += 1;
    }
    if far < 0 {
      return false;
    }
    start = positions[best];
    startName = names[best];
    end = positions[far];
    endName = names[far];
    return true;
  }

  private func PickPlace(game: GameInstance, minD: Float, maxD: Float, out at: Vector4, out name: String) -> Bool {
    let positions: array<Vector4>;
    let names: array<String>;
    let n = CyberbaneAPI.FindPlaces(game, n"Badlands", minD, maxD, positions, names);
    let count = Min(n, Min(ArraySize(positions), ArraySize(names)));
    if count <= 0 {
      return false;
    }
    let k = RandRange(0, count);
    at = positions[k];
    name = names[k];
    return true;
  }

  private func OfferConvoy(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let early = CyberbaneAPI.BeforeYoureKnownHolds(game);
    let corps: array<Int32>;
    ArrayPush(corps, MMCorpBiotechnica());
    if !early && this.NationAtLeast(game, MMBandKnown()) >= 0 {
      if this.CorpOn(MMCorpMilitech()) {
        ArrayPush(corps, MMCorpMilitech());
      }
      if this.CorpOn(MMCorpArasaka()) {
        ArrayPush(corps, MMCorpArasaka());
      }
    }
    if !early && this.CorpOn(MMCorpKangTao()) && this.NationAtLeast(game, MMBandTrusted()) >= 0 {
      ArrayPush(corps, MMCorpKangTao());
    }
    let corp = corps[RandRange(0, ArraySize(corps))];
    let need = MMCorpBandNeeded(corp);
    let offerer = MMOffererDust();
    let nation = this.NationAtLeast(game, Max(need, MMBandKnown()));
    if nation >= 0 && (need > MMBandStranger() || RandF() < 0.5) {
      offerer = MMOffererOfNation(nation);
    }
    if need > MMBandStranger() && offerer == MMOffererDust() {
      return false;
    }
    let start: Vector4;
    let end: Vector4;
    let startName: String;
    let endName: String;
    if !this.PickRoute(game, start, startName, end, endName) {
      return false;
    }
    let now = MMGameSeconds(game);
    let from = now + MMConfig.ConvoyLeadSeconds();
    book.Begin(MMJobConvoy(), offerer, now, from, from + MMConfig.ConvoyWindowSeconds());
    book.SetCorp(corp);
    book.SetHeavy(nation >= 0 && this.Band(game, nation) >= MMBandTrusted());
    book.AddPoint(start);
    book.AddPoint(end);
    this.MaybeBid(game, book);
    let text = MMTf(n"CyberbaneMadmax-Offer-Convoy", [MMT(MMCorpNameKey(corp)), startName, CyberbaneAPI.ClockWord(from), endName]);
    this.Ask(game, book, text, n"CyberbaneMadmax-Answer-In", n"CyberbaneMadmax-Answer-Out");
    MMLog.Info(s"Offered a convoy job (corp \(corp), offerer \(offerer)).");
    return true;
  }

  private func OfferHaul(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let start: Vector4;
    let end: Vector4;
    let startName: String;
    let endName: String;
    if !CyberbaneAPI.FactionOn(n"Aldecaldos") || !this.PickRoute(game, start, startName, end, endName) {
      return false;
    }
    let now = MMGameSeconds(game);
    let from = now + MMConfig.ConvoyLeadSeconds();
    book.Begin(MMJobHaul(), MMOffererOfNation(MMNationIndex(n"Jodes")), now, from, from + MMConfig.ConvoyWindowSeconds());
    book.AddPoint(start);
    book.AddPoint(end);
    let text = MMTf(n"CyberbaneMadmax-Offer-Haul", [startName, CyberbaneAPI.ClockWord(from), endName]);
    this.Ask(game, book, text, n"CyberbaneMadmax-Answer-Ride", n"CyberbaneMadmax-Answer-Out");
    MMLog.Info("Offered a haul to ride with.");
    return true;
  }

  // A camp raid and a downed AV are events in Cyberbane's one slot (its pin, its clock, its holds). The event is the
  // world's: it goes ahead whether V says yes or not, and only a yes is a promise.
  private func OfferCamp(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let at: Vector4;
    let name: String;
    if !this.PickPlace(game, MMConfig.CampPlaceMin(), MMConfig.CampPlaceMax(), at, name) {
      return false;
    }
    let now = MMGameSeconds(game);
    this.eventFrom = 0.0;
    if !CyberbaneAPI.StartEventFrom(game, MMEventCamp(), n"Aldecaldos", at, MMConfig.CampLeadSeconds(), MMAldecaldosSender()) {
      return false;
    }
    let from = this.eventFrom > 0.0 ? this.eventFrom : now + MMConfig.CampLeadSeconds();
    book.Begin(MMJobCamp(), MMOffererAldecaldos(), now, from, from + 5400.0);
    book.AddPoint(at);
    this.m_started = true;
    let text = MMTf(n"CyberbaneMadmax-Offer-Camp", [name, CyberbaneAPI.ClockWord(from)]);
    this.Ask(game, book, text, n"CyberbaneMadmax-Answer-Coming", n"CyberbaneMadmax-Answer-Cant");
    MMLog.Info("Offered a camp to defend.");
    return true;
  }

  private func OfferStar(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let at: Vector4;
    let name: String;
    if !this.PickPlace(game, MMConfig.StarPlaceMin(), MMConfig.StarPlaceMax(), at, name) {
      return false;
    }
    // The recovery team's corporation: switched on under Factions, or the box is had from the raffen alone.
    let corp = RandF() < 0.6 ? MMCorpMilitech() : MMCorpArasaka();
    if !this.CorpOn(corp) {
      corp = corp == MMCorpMilitech() ? MMCorpArasaka() : MMCorpMilitech();
    }
    this.m_star.corp = corp;
    this.m_star.hired = RandF() < MMConfig.StarHiredChance();
    let now = MMGameSeconds(game);
    this.eventFrom = 0.0;
    let meta = MMNationIndex(n"MetaCorp");
    if !CyberbaneAPI.StartEventFrom(game, MMEventStar(), n"MetaCorp", at, MMConfig.StarLeadSeconds(), MMNationSender(meta)) {
      return false;
    }
    let from = this.eventFrom > 0.0 ? this.eventFrom : now + MMConfig.StarLeadSeconds();
    book.Begin(MMJobStar(), MMOffererOfNation(meta), now, from, from + 5400.0);
    book.SetCorp(corp);
    book.AddPoint(at);
    this.m_started = true;
    this.MaybeBid(game, book);
    let text = MMTf(n"CyberbaneMadmax-Offer-Star", [MMT(MMCorpNameKey(corp)), name, CyberbaneAPI.ClockWord(from)]);
    this.Ask(game, book, text, n"CyberbaneMadmax-Answer-In", n"CyberbaneMadmax-Answer-Out");
    MMLog.Info("Offered a downed AV.");
    return true;
  }

  // The Wraith Rival the clans most want gone: the highest rank still alive. 0 for none.
  private func HuntTarget(game: GameInstance) -> Int32 {
    let ids = CyberbaneAPI.RivalIds(game);
    let best = 0;
    let bestRank = -1;
    for id in ids {
      if Equals(CyberbaneAPI.RivalFaction(game, id), n"Wraiths") && CyberbaneAPI.RivalAlive(game, id) {
        let rank = CyberbaneAPI.RivalRank(game, id);
        if rank > bestRank {
          best = id;
          bestRank = rank;
        }
      }
    }
    return best;
  }

  private func OfferHunt(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let id = this.HuntTarget(game);
    if id <= 0 {
      return false;
    }
    let now = MMGameSeconds(game);
    book.Begin(MMJobHunt(), MMOffererAldecaldos(), now, now, now + MMConfig.HuntDays() * MMConfig.SecondsPerDay());
    book.SetRival(id);
    let text = MMTf(n"CyberbaneMadmax-Offer-Hunt", [CyberbaneAPI.RivalName(game, id), MMT(MMCrimeKey(MMCrimeOf(id)))]);
    this.Ask(game, book, text, n"CyberbaneMadmax-Answer-Hunt", n"CyberbaneMadmax-Answer-NotMine");
    MMLog.Info(s"Offered a raffen hunt (Rival \(id)).");
    return true;
  }

  // Two Bids (nomad.md 8.9): another nation wanted the same job. Taking it cools them, never below neutral.
  private func MaybeBid(game: GameInstance, book: ref<MMJobBook>) -> Void {
    let offerer = MMOffererNation(book.Offerer());
    if offerer < 0 || RandF() >= MMConfig.BidChance() {
      return;
    }
    let fit: array<Int32>;
    let i = 0;
    while i < MMNationCount() {
      if i != offerer && this.Band(game, i) >= MMBandKnown() {
        ArrayPush(fit, i);
      }
      i += 1;
    }
    if ArraySize(fit) == 0 {
      return;
    }
    let bidder = fit[RandRange(0, ArraySize(fit))];
    book.SetBidder(bidder);
    if this.S(game).texts {
      CyberbaneAPI.SendAside(game, MMNationSender(bidder), MMTf(n"CyberbaneMadmax-Bid", [MMT(MMNationNameKey(offerer))]));
    }
  }

  // The offer as a question; on a phone that cannot ask (messages not on the phone), the offer is sent as it is and the
  // job goes ahead with no promise made, since nobody said yes.
  private func Ask(game: GameInstance, book: ref<MMJobBook>, text: String, yes: CName, no: CName) -> Void {
    let options: array<String>;
    ArrayPush(options, MMT(yes));
    ArrayPush(options, MMT(no));
    let sender = MMOffererSender(book.Offerer());
    if CyberbaneAPI.AskPriced(game, sender, text, options, 0, book.Serial(), this.m_answers) {
      book.SetState(MMJobOffered());
      return;
    }
    if this.S(game).texts {
      CyberbaneAPI.SendAside(game, sender, text);
    }
    this.Accept(game, book, false);
  }

  // ---- Answers ----------------------------------------------------------------------------------------------------

  public func OnAnswer(game: GameInstance, token: Int32, choice: Int32, paid: Bool) -> Void {
    let book = MMJobBook.Get(game);
    if token >= MMTokenShare() {
      this.ShareAnswered(game, token - MMTokenShare(), choice, paid);
      return;
    }
    if token == MMTokenBox() {
      this.BoxAnswered(game, choice);
      return;
    }
    if !IsDefined(book) || token != book.Serial() || book.State() != MMJobOffered() {
      return;   // an old question, for a job already over
    }
    if choice == 0 {
      this.Accept(game, book, true);
      return;
    }
    // No. An event goes ahead without V's promise; anything else is simply not taken.
    if book.Kind() == MMJobCamp() || book.Kind() == MMJobStar() {
      book.SetState(MMJobAccepted());
      book.SetPromised(false);
      return;
    }
    this.Finish(game, book, MMEndDeclined());
  }

  private func Accept(game: GameInstance, book: ref<MMJobBook>, promised: Bool) -> Void {
    book.SetState(MMJobAccepted());
    book.SetPromised(promised);
    if book.Kind() == MMJobConvoy() || book.Kind() == MMJobHaul() {
      this.StartConvoy(game, book);
    }
    MMLog.Info(s"Job \(book.Serial()) taken on (promised: \(promised)).");
  }

  // ---- Running the job ---------------------------------------------------------------------------------------------

  private func Run(game: GameInstance, book: ref<MMJobBook>) -> Void {
    let now = MMGameSeconds(game);
    let kind = book.Kind();
    // A question nobody answered: an event goes ahead unpromised, anything else is withdrawn.
    if book.State() == MMJobOffered() && now - book.OfferedAt() > MMConfig.JobAnswerWait() {
      if kind == MMJobCamp() || kind == MMJobStar() {
        book.SetState(MMJobAccepted());
        book.SetPromised(false);
      } else {
        this.Finish(game, book, MMEndDeclined());
        return;
      }
    }
    if kind == MMJobConvoy() || kind == MMJobHaul() {
      if book.State() == MMJobAccepted() {
        this.RunConvoy(game, book, now);
      }
      return;
    }
    if kind == MMJobCamp() || kind == MMJobStar() {
      this.RunEvent(game, book, now);
      return;
    }
    if kind == MMJobHunt() {
      this.RunHunt(game, book, now);
    }
  }

  private func StartConvoy(game: GameInstance, book: ref<MMJobBook>) -> Void {
    if book.PointCount() < 2 {
      this.Finish(game, book, MMEndLost());
      return;
    }
    let haul = book.Kind() == MMJobHaul();
    let corp = book.Corp();
    let now = MMGameSeconds(game);
    let route: array<Vector4>;
    ArrayPush(route, book.Point(0));
    ArrayPush(route, book.Point(1));
    let spec = new CBConvoySpec();
    spec.faction = haul ? n"Aldecaldos" : MMCorpFaction(corp);
    spec.vehicles = haul ? MMNomadHaul() : MMConvoyVehicles(corp, book.Heavy());
    spec.crew = haul ? MMAldecaldoCrew() : MMConvoyCrew(corp);
    spec.route = route;
    spec.startsIn = MaxF(book.From() - now, 0.0);
    spec.speed = MMConfig.ConvoySpeed();
    spec.hostile = !haul;
    spec.rams = !haul && (corp == MMCorpMilitech() || corp == MMCorpKangTao());
    spec.leadFlees = !haul && (corp == MMCorpBiotechnica() || corp == MMCorpArasaka());
    this.m_convoy = CyberbaneAPI.RequestConvoy(game, spec);
    if this.m_convoy <= 0 {
      MMLog.Info(s"Cyberbane would not take the convoy: \(CyberbaneAPI.ConvoyWhyNot(game)).");
      this.Finish(game, book, MMEndLost());
      return;
    }
    this.m_started = true;
    this.m_nearTicks = 0;
    this.m_ambush = 0;
    this.m_pin = CyberbaneAPI.PinPlace(game, haul ? n"CyberbaneMadmax-Pin-Haul" : n"CyberbaneMadmax-Pin-Convoy", book.Point(0), book.Until());
  }

  private func RunConvoy(game: GameInstance, book: ref<MMJobBook>, now: Float) -> Void {
    let haul = book.Kind() == MMJobHaul();
    if !this.m_started {
      // After a load: Cyberbane's convoy is gone. Not yet set off, ask again; under way, the road moved on.
      if now < book.From() {
        this.StartConvoy(game, book);
      } else {
        this.Finish(game, book, MMEndLost());
      }
      return;
    }
    let h = this.m_convoy;
    let state = CyberbaneAPI.ConvoyState(game, h);
    let outcome = CyberbaneAPI.ConvoyOutcome(game, h);
    if state == CBConvoyContact() {
      book.SetEngaged();
    }
    let where = CyberbaneAPI.ConvoyWhere(game, h);
    let near = Vector4.Distance(this.VPos(game), where) <= MMConfig.HaulAmbushReach();
    if outcome == CBConvoyOutcomeRunning() {
      if this.m_pin > 0 && state >= CBConvoyBoarding() {
        CyberbaneAPI.MovePin(game, this.m_pin, where);
      }
      if haul {
        if near && state >= CBConvoyDriving() {
          this.m_nearTicks += 1;
        }
        if this.m_ambush == 0 && near && state == CBConvoyDriving() && this.WraithsOn() {
          this.Ambush(game, book, where);
        }
      }
      if now > book.Until() {
        CyberbaneAPI.ReleaseConvoy(game, h);
        this.Finish(game, book, book.Engaged() ? MMEndFailed() : (book.Promised() ? MMEndBroken() : MMEndLost()));
      }
      return;
    }
    if outcome == CBConvoyOutcomeBroken() {
      if haul {
        this.Finish(game, book, MMEndFailed());
      } else {
        this.QueueLoot(where, MMCorpLootTier(book.Corp()));
        this.Finish(game, book, MMEndKept());
      }
      return;
    }
    if outcome == CBConvoyOutcomeArrived() {
      if haul {
        this.Finish(game, book, this.m_nearTicks >= MMConfig.HaulNearTicks() ? MMEndKept() : (book.Promised() ? MMEndBroken() : MMEndLost()));
      } else {
        this.Finish(game, book, book.Engaged() ? MMEndFailed() : (book.Promised() ? MMEndBroken() : MMEndLost()));
      }
      return;
    }
    if outcome == CBConvoyOutcomeGotAway() {
      this.Finish(game, book, haul ? (book.Promised() ? MMEndBroken() : MMEndLost()) : MMEndFailed());
      return;
    }
    // Released, or a handle Cyberbane no longer knows.
    this.Finish(game, book, MMEndLost());
  }

  // The raffen hit the haul: a warband placed ahead of the truck, set against its people.
  private func Ambush(game: GameInstance, book: ref<MMJobBook>, where: Vector4) -> Void {
    let end = book.Point(1);
    let dx = end.X - where.X;
    let dy = end.Y - where.Y;
    let len = SqrtF(dx * dx + dy * dy);
    let ahead = len > 1.0 ? new Vector4(where.X + dx / len * 120.0, where.Y + dy / len * 120.0, where.Z, 1.0) : where;
    let spec = new CBSpawnSpec();
    spec.faction = n"Wraiths";
    spec.records = MMWraithCrew();
    spec.count = MMConfig.HaulAmbushers();
    spec.place = CBApiPlaceAt();
    spec.at = ahead;
    spec.onVsSide = false;
    spec.grade = CBApiGradeCrew();
    this.m_ambush = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_ambush > 0 {
      CyberbaneAPI.SetGroupConvoyHostile(game, this.m_ambush, this.m_convoy);
      MMLog.Info("The raffen hit the haul.");
    } else {
      this.m_ambush = -1;   // tried; no second try this run
    }
  }

  private func RunEvent(game: GameInstance, book: ref<MMJobBook>, now: Float) -> Void {
    if this.m_started {
      return;   // its handler says how it ends (EventEnded)
    }
    // After a load: Cyberbane's event is gone. Still to come, ask for it again; otherwise the road moved on.
    let kind = book.Kind();
    if now < book.From() && book.PointCount() > 0 {
      let evKind = kind == MMJobCamp() ? MMEventCamp() : MMEventStar();
      let sender = kind == MMJobCamp() ? MMAldecaldosSender() : MMNationSender(MMNationIndex(n"MetaCorp"));
      if kind == MMJobStar() {
        this.m_star.corp = book.Corp();
      }
      if CyberbaneAPI.StartEventFrom(game, evKind, n"", book.Point(0), book.From() - now, sender) {
        this.m_started = true;
        return;
      }
    }
    this.Finish(game, book, MMEndLost());
  }

  private func RunHunt(game: GameInstance, book: ref<MMJobBook>, now: Float) -> Void {
    if book.State() != MMJobAccepted() {
      return;
    }
    if now > book.Until() {
      this.Finish(game, book, book.Promised() ? MMEndFailed() : MMEndLost());
      return;
    }
    if !CyberbaneAPI.RivalAlive(game, book.Rival()) && this.m_ticks % 15 == 3 {
      this.Finish(game, book, MMEndLost());   // gone without a death we heard: forgotten, or before MADMAX listened
    }
  }

  public func NoteWraithKill() -> Void {
    this.m_wraithTick = this.m_ticks;
  }

  // A hunted raffen died. V's kill is the one heard within a tick or two of it (Cyberbane says a Rival died, not whose
  // hand did it); anybody else's, and the job is over with nobody paid.
  public func NoteRival(game: GameInstance, rivalId: Int32, kind: CName) -> Void {
    let book = MMJobBook.Get(game);
    if !IsDefined(book) || book.Kind() != MMJobHunt() || book.Rival() != rivalId || !Equals(kind, n"Slain") {
      return;
    }
    if book.State() != MMJobAccepted() {
      this.Finish(game, book, MMEndLost());   // died before V answered: nobody's promise, nobody's pay
      return;
    }
    if this.m_ticks - this.m_wraithTick <= MMConfig.HuntCreditTicks() {
      this.Finish(game, book, MMEndKept());
    } else {
      if this.S(game).texts {
        CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMTf(n"CyberbaneMadmax-Hunt-NotYou", [CyberbaneAPI.RivalName(game, rivalId)]));
      }
      this.Finish(game, book, MMEndLost());
    }
  }

  // A handler's event is over (Road/Events.reds). `placed` false: V never came. `done`: the camp held, the box was taken.
  public func EventEnded(game: GameInstance, kind: Int32, placed: Bool, done: Bool) -> Void {
    let book = MMJobBook.Get(game);
    if !IsDefined(book) || book.Kind() != kind {
      return;
    }
    this.m_started = false;
    if done {
      if kind == MMJobStar() {
        this.AskBox(game, book.Corp());
      }
      this.Finish(game, book, MMEndKept());
      return;
    }
    if placed {
      this.Finish(game, book, MMEndFailed());
      return;
    }
    this.Finish(game, book, book.Promised() ? MMEndBroken() : MMEndLost());
  }

  // ---- How it ends: the Nomad Code ----------------------------------------------------------------------------------

  private func Finish(game: GameInstance, book: ref<MMJobBook>, end: Int32) -> Void {
    let kind = book.Kind();
    let offerer = book.Offerer();
    let faction = MMOffererFaction(offerer);
    let nation = MMOffererNation(offerer);
    let code = MMCodeBook.Get(game);
    let s = this.S(game);
    let sender = MMOffererSender(offerer);
    let now = MMGameSeconds(game);
    let promised = book.Promised();
    if end == MMEndKept() {
      if promised && IsDefined(code) {
        code.AddKept();
      }
      book.AddDone(kind);
      if IsNameValid(faction) {
        CyberbaneAPI.AdjustStanding(game, faction, MMConfig.JobKept(), n"CyberbaneMadmax-History-JobKept");
      }
      this.KeptExtras(game, book, nation);
      if s.texts {
        CyberbaneAPI.SendAside(game, sender, this.EndLine(kind, end));
      }
    }
    if end == MMEndFailed() {
      if promised && IsDefined(code) {
        code.AddFailed();
      }
      if promised && IsNameValid(faction) {
        CyberbaneAPI.AdjustStanding(game, faction, MMConfig.JobFailed(), n"CyberbaneMadmax-History-JobFailed");
      }
      if s.texts {
        CyberbaneAPI.SendAside(game, sender, this.EndLine(kind, end));
      }
    }
    if end == MMEndBroken() {
      if IsDefined(code) {
        code.AddBroken();
      }
      if IsNameValid(faction) {
        CyberbaneAPI.AdjustStanding(game, faction, MMConfig.JobBroken(), n"CyberbaneMadmax-History-JobBroken");
      }
      this.WordReachesNations(game, nation, MMConfig.JobBrokenOthers());
      if s.texts {
        CyberbaneAPI.SendAside(game, sender, this.EndLine(kind, end));
      }
    }
    MMLog.Info(s"Job \(book.Serial()) (kind \(kind)) ended: \(end), promised \(promised).");
    this.ReleaseWorld(game);
    let gap = end == MMEndDeclined() ? MMConfig.JobDeclinedGap() : MMConfig.JobGapSeconds();
    book.SetNextAt(now + gap / MaxF(s.jobOften, 0.25));
    book.End();
  }

  // What a kept job brings beyond its standing.
  private func KeptExtras(game: GameInstance, book: ref<MMJobBook>, nation: Int32) -> Void {
    let kind = book.Kind();
    let code = MMCodeBook.Get(game);
    let now = MMGameSeconds(game);
    if kind == MMJobConvoy() && nation >= 0 && IsDefined(code) && this.S(game).share {
      code.AddOwed(nation, RoundF(Cast<Float>(MMCorpCargoValue(book.Corp())) * MMConfig.ShareFraction()), now);
    }
    if kind == MMJobCamp() {
      this.AllNations(game, MMConfig.CampHeldNations());
      CyberbaneAPI.DropLoot(game, book.Point(0), 2);   // something from the camp's stores
    }
    if kind == MMJobHaul() {
      MMPay(game, MMConfig.HaulPay());
      CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", 2.0, n"");   // the drivers were Aldecaldos
    }
    if kind == MMJobHunt() {
      let id = book.Rival();
      let bounty = RoundF(Cast<Float>(MMConfig.HuntBountyBase() + MMConfig.HuntBountyPerRank() * CyberbaneAPI.RivalRank(game, id))
                          * MMCrimeBountyMult(MMCrimeOf(id)));
      MMPay(game, bounty);
      this.AllNations(game, MMConfig.HuntKeptNations());
    }
    // Two Bids: the nation passed over cools, never below neutral.
    let bidder = book.Bidder() - 1;
    if bidder >= 0 && bidder < MMNationCount() {
      let standing = CyberbaneAPI.GetStanding(game, MMNationAt(bidder));
      let cool = MinF(MMConfig.BidderCool(), MaxF(standing, 0.0));
      if cool > 0.0 {
        CyberbaneAPI.AdjustStanding(game, MMNationAt(bidder), -cool, n"CyberbaneMadmax-History-PassedOver");
      }
    }
  }

  private func AllNations(game: GameInstance, delta: Float) -> Void {
    let i = 0;
    while i < MMNationCount() {
      CyberbaneAPI.AdjustStanding(game, MMNationAt(i), delta, n"");
      i += 1;
    }
  }

  // A broken promise reaches every nation but the one it was made to (that one was charged in full).
  private func WordReachesNations(game: GameInstance, except: Int32, delta: Float) -> Void {
    let i = 0;
    while i < MMNationCount() {
      if i != except {
        CyberbaneAPI.AdjustStanding(game, MMNationAt(i), delta, n"");
      }
      i += 1;
    }
  }

  private func EndLine(kind: Int32, end: Int32) -> String {
    if end == MMEndKept() {
      if kind == MMJobConvoy() { return MMT(n"CyberbaneMadmax-End-ConvoyKept"); }
      if kind == MMJobCamp() { return MMT(n"CyberbaneMadmax-End-CampKept"); }
      if kind == MMJobStar() { return MMT(n"CyberbaneMadmax-End-StarKept"); }
      if kind == MMJobHaul() { return MMT(n"CyberbaneMadmax-End-HaulKept"); }
      return MMT(n"CyberbaneMadmax-End-HuntKept");
    }
    if end == MMEndFailed() {
      if kind == MMJobCamp() { return MMT(n"CyberbaneMadmax-End-CampFailed"); }
      return MMT(n"CyberbaneMadmax-End-Failed");
    }
    if kind == MMJobCamp() { return MMT(n"CyberbaneMadmax-End-CampBroken"); }
    return MMT(n"CyberbaneMadmax-End-Broken");
  }

  // Anything of the job still in the world, the safe way, and the pin. A convoy that has ended is left to Cyberbane, which
  // takes it off the road once V is well away, so the truck V just stopped does not vanish the moment V looks away;
  // only one still running (a job timed out, a Start over) is released here.
  private func ReleaseWorld(game: GameInstance) -> Void {
    if this.m_convoy > 0 && CyberbaneAPI.ConvoyOutcome(game, this.m_convoy) == CBConvoyOutcomeRunning() {
      CyberbaneAPI.ReleaseConvoy(game, this.m_convoy);
    }
    if this.m_ambush > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_ambush);
    }
    if this.m_pin > 0 {
      CyberbaneAPI.Unpin(game, this.m_pin);
    }
    this.m_convoy = 0;
    this.m_ambush = 0;
    this.m_pin = 0;
    this.m_started = false;
    this.m_nearTicks = 0;
  }

  // ---- Loot from a broken convoy --------------------------------------------------------------------------------

  private func QueueLoot(at: Vector4, tier: Int32) -> Void {
    this.m_lootAt = at;
    this.m_lootTier = tier;
    this.m_lootTries = MMConfig.LootRetryTicks();
  }

  // Cyberbane lays it only near V, in a settled world; until then it waits.
  private func LootTick(game: GameInstance) -> Void {
    if this.m_lootTries <= 0 {
      return;
    }
    this.m_lootTries -= 1;
    if CyberbaneAPI.DropLoot(game, this.m_lootAt, this.m_lootTier) {
      this.m_lootTries = 0;
      MMLog.Info("A broken convoy's cargo is on the ground.");
    }
  }

  // ---- The black box (nomad.md 8.4) ---------------------------------------------------------------------------------

  private func AskBox(game: GameInstance, corp: Int32) -> Void {
    let options: array<String>;
    ArrayPush(options, MMT(n"CyberbaneMadmax-Box-Meta"));
    ArrayPush(options, MMT(n"CyberbaneMadmax-Box-Aldecaldos"));
    ArrayPush(options, MMTf(n"CyberbaneMadmax-Box-Corp", [MMT(MMCorpNameKey(corp))]));
    this.m_boxCorp = corp;
    this.m_boxOpen = CyberbaneAPI.AskPriced(game, MMNationSender(MMNationIndex(n"MetaCorp")),
                                            MMT(n"CyberbaneMadmax-Box-Ask"), options, 0, MMTokenBox(), this.m_answers);
  }

  private func BoxAnswered(game: GameInstance, choice: Int32) -> Void {
    if !this.m_boxOpen {
      return;
    }
    this.m_boxOpen = false;
    let meta = n"MetaCorp";
    if choice == 0 {
      CyberbaneAPI.AdjustStanding(game, meta, MMConfig.BoxChosen(), n"CyberbaneMadmax-History-BoxMeta");
      return;
    }
    // Passing MetaCorp over cools them, never below neutral.
    let cool = MinF(-MMConfig.BoxPassedOver(), MaxF(CyberbaneAPI.GetStanding(game, meta), 0.0));
    if choice == 1 {
      CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", MMConfig.BoxChosen(), n"CyberbaneMadmax-History-BoxAldecaldos");
    } else {
      let corp = MMCorpFaction(this.m_boxCorp);
      if IsNameValid(corp) {
        CyberbaneAPI.AdjustStanding(game, corp, MMConfig.BoxChosen(), n"CyberbaneMadmax-History-BoxCorp");
      }
    }
    if cool > 0.0 {
      CyberbaneAPI.AdjustStanding(game, meta, -cool, n"");
    }
  }

  // ---- The Share (nomad.md 7.2) ----------------------------------------------------------------------------------

  // Once in a while: ask a nation's Share of V, and count it a broken promise once when it goes unpaid too long.
  private func SharesTick(game: GameInstance, book: ref<MMJobBook>) -> Void {
    let code = MMCodeBook.Get(game);
    if !IsDefined(code) {
      return;
    }
    let now = MMGameSeconds(game);
    let i = 0;
    while i < MMNationCount() {
      let owed = code.Owed(i);
      if owed > 0 {
        if !code.OwedBroken(i) && now - code.OwedSince(i) > MMConfig.ShareDays() * MMConfig.SecondsPerDay() {
          code.MarkOwedBroken(i);
          code.AddBroken();
          CyberbaneAPI.AdjustStanding(game, MMNationAt(i), MMConfig.JobBroken(), n"CyberbaneMadmax-History-ShareUnpaid");
          if this.S(game).texts {
            CyberbaneAPI.SendAside(game, MMNationSender(i), MMT(n"CyberbaneMadmax-Share-Unpaid"));
          }
        }
        // Never over a job question still waiting in the same thread.
        let busy = book.State() == MMJobOffered() && MMOffererNation(book.Offerer()) == i;
        if !busy && (code.AskedAt(i) <= 0.0 || now - code.AskedAt(i) > MMConfig.ShareAskGap()) {
          code.SetAskedAt(i, now);
          let options: array<String>;
          ArrayPush(options, MMT(n"CyberbaneMadmax-Share-Pay"));
          ArrayPush(options, MMT(n"CyberbaneMadmax-Share-Later"));
          CyberbaneAPI.AskPriced(game, MMNationSender(i), MMTf(n"CyberbaneMadmax-Share-Ask", [IntToString(owed)]),
                                 options, owed, MMTokenShare() + i, this.m_answers);
        }
      }
      i += 1;
    }
  }

  private func ShareAnswered(game: GameInstance, nation: Int32, choice: Int32, paid: Bool) -> Void {
    let code = MMCodeBook.Get(game);
    if !IsDefined(code) || nation < 0 || nation >= MMNationCount() || choice != 0 || !paid {
      return;
    }
    this.SharePaid(game, code, nation);
  }

  private func SharePaid(game: GameInstance, code: ref<MMCodeBook>, nation: Int32) -> Void {
    code.Pay(nation);
    CyberbaneAPI.AdjustStanding(game, MMNationAt(nation), MMConfig.SharePaid(), n"CyberbaneMadmax-History-SharePaid");
    if this.S(game).texts {
      CyberbaneAPI.SendAside(game, MMNationSender(nation), MMT(n"CyberbaneMadmax-Share-Thanks"));
    }
  }

  // From the Hub: every Share at once, if V has the eddies (the way to pay without the phone).
  public func PayShares(game: GameInstance) -> Void {
    let code = MMCodeBook.Get(game);
    if !IsDefined(code) {
      return;
    }
    let total = code.OwedTotal();
    if total <= 0 {
      return;
    }
    if !MMTake(game, total) {
      CyberbaneAPI.SendAside(game, MMDustSender(), MMTf(n"CyberbaneMadmax-Share-Short", [IntToString(total)]));
      return;
    }
    let i = 0;
    while i < MMNationCount() {
      if code.Owed(i) > 0 {
        this.SharePaid(game, code, i);
      }
      i += 1;
    }
  }

  // ---- The Road's card on the Hub (Gangs page) ----------------------------------------------------------------------

  private func MakeCard(game: GameInstance) -> Void {
    if !IsDefined(this.m_card) {
      this.m_card = new CBHubCardSpec();
      this.m_card.id = n"MMRoad";
      this.m_card.titleKey = n"CyberbaneMadmax-Hub-RoadTitle";
    }
    let book = MMJobBook.Get(game);
    if IsDefined(book) {
      this.RefreshCard(game, book);
    }
    CyberbaneAPI.RegisterGangsRow(game, this.m_card, this.m_actions);
  }

  private func RefreshCard(game: GameInstance, book: ref<MMJobBook>) -> Void {
    if !IsDefined(this.m_card) {
      return;
    }
    let code = MMCodeBook.Get(game);
    let owed = IsDefined(code) ? code.OwedTotal() : 0;
    let lines: array<String>;
    let kind = book.Kind();
    if kind == MMJobNone() {
      this.m_card.subtitle = MMT(n"CyberbaneMadmax-Hub-RoadQuiet");
      this.m_card.colour = CBHubCardDim();
    } else {
      let who = book.Offerer() == MMOffererAldecaldos() ? MMT(n"CyberbaneMadmax-Sender-Aldecaldos")
              : (book.Offerer() == MMOffererDust() ? MMT(n"CyberbaneMadmax-Sender-Dust") : MMT(MMNationNameKey(MMOffererNation(book.Offerer()))));
      let state = book.State() == MMJobOffered() ? MMT(n"CyberbaneMadmax-Hub-Asked")
                : (book.Promised() ? MMT(n"CyberbaneMadmax-Hub-Promised") : MMT(n"CyberbaneMadmax-Hub-Unpromised"));
      this.m_card.subtitle = MMTf(n"CyberbaneMadmax-Hub-RoadJob", [MMT(MMJobNameKey(kind)), who]);
      this.m_card.colour = book.Promised() ? CBHubCardAmber() : CBHubCardCyan();
      ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-JobLine", [MMT(MMJobNameKey(kind)), who, state]));
      if kind != MMJobHunt() && book.From() > 0.0 {
        ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-JobWhen", [CyberbaneAPI.ClockWord(book.From())]));
      }
      if kind == MMJobHunt() {
        ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-HuntLine", [CyberbaneAPI.RivalName(game, book.Rival()), MMT(MMCrimeKey(MMCrimeOf(book.Rival())))]));
      }
    }
    ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-DoneLine", [IntToString(book.Done(MMJobConvoy())), IntToString(book.Done(MMJobCamp())),
                                                            IntToString(book.Done(MMJobStar())), IntToString(book.Done(MMJobHaul())),
                                                            IntToString(book.Done(MMJobHunt()))]));
    let actions: array<String>;
    if owed > 0 {
      ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-OwedLine", [IntToString(owed)]));
      ArrayPush(actions, MMTf(n"CyberbaneMadmax-Hub-PayShare", [IntToString(owed)]));
    }
    this.m_card.lines = lines;
    this.m_card.actions = actions;
    this.m_card.pips = Clamp(book.Done(MMJobConvoy()) + book.Done(MMJobCamp()) + book.Done(MMJobStar())
                             + book.Done(MMJobHaul()) + book.Done(MMJobHunt()), 0, 5);
  }

  // Why the road offered nothing, once a game hour at most (for bug reports; the log is English).
  private func Why(game: GameInstance, why: String) -> Void {
    let now = MMGameSeconds(game);
    if now - this.m_whyAt >= 3600.0 || this.m_whyAt <= 0.0 {
      this.m_whyAt = now;
      MMLog.Info(s"No job this time: \(why).");
    }
  }
}

// Eddies to V and from V: the game's own transaction system, the way Cyberbane pays a tribute or takes a toll.
public func MMPay(game: GameInstance, amount: Int32) -> Void {
  let player = GetPlayer(game);
  let ts = GameInstance.GetTransactionSystem(game);
  if IsDefined(player) && IsDefined(ts) && amount > 0 {
    ts.GiveItem(player, ItemID.FromTDBID(t"Items.money"), amount);
  }
}

public func MMTake(game: GameInstance, amount: Int32) -> Bool {
  let player = GetPlayer(game);
  let ts = GameInstance.GetTransactionSystem(game);
  if !IsDefined(player) || !IsDefined(ts) || amount <= 0 {
    return false;
  }
  let money = ItemID.FromTDBID(t"Items.money");
  if ts.GetItemQuantity(player, money) < amount {
    return false;
  }
  ts.RemoveItem(player, money, amount);
  return true;
}
