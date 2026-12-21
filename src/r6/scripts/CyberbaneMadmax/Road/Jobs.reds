module CyberbaneMadmax

// The road's work: one job at a time, offered by text while V is out in the Badlands.
// Saying yes is a promise kept, failed or broken under the Nomad Code. Everything in the world is asked of Cyberbane
// (API level 2), and the clocks run on its settled tick, never inside a game event.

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

  // API level 3. On an older Cyberbane nothing calls it.
  public func OnSignal(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
    let j = this.jobs;
    if IsDefined(j) {
      j.NoteSignal(game, name, faction, value);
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

@if(ModuleExists("Cyberbane.Api2"))
public class MMJobs extends MMJobsBase {
  private let m_listener: ref<MMJobListener>;
  private let m_answers: ref<MMAnswers>;
  private let m_actions: ref<MMHubActions>;
  private let m_camp: ref<MMCampHandler>;
  private let m_star: ref<MMStarHandler>;
  private let m_ransom: ref<MMRansomHandler>;
  private let m_fields: ref<MMFieldsHandler>;
  private let m_caravans: ref<MMCaravans>;
  private let m_titles: ref<MMTitlesBase>;
  private let m_fire: ref<MMFireBase>;
  private let m_family: ref<MMFamilyBase>;
  // MADMAX and Cyberbane both on at the last tick: switched off, whatever MADMAX has in the world stands down once.
  private let m_live: Bool;
  // Somebody on their way out walking with V (an Exodus haul, API level 5), and whether they have been in the world.
  private let m_person: Int32;
  private let m_personSeen: Bool;
  // Tonight's Exodus is somebody the Corpo Expansion let go, rather than a family in trouble.
  private let m_exodusFromCorpo: Bool;
  // When the stranded family joined V (road time), and whether the raiders who hit a truck V rode with were judged.
  private let m_pickedAt: Float;
  private let m_ambushSeen: Bool;
  private let m_lawDone: Bool;
  private let m_card: ref<CBHubCardSpec>;
  private let m_ticks: Int32;
  // This session's part of the current job: whether its world part was asked for, and Cyberbane's handles.
  private let m_started: Bool;
  private let m_convoy: Int32;
  // A convoy's: seen on the road, how often its window was held open for V, and the tick the job's world part may be asked
  // for again.
  private let m_onRoad: Bool;
  private let m_lateWaits: Int32;
  private let m_askTick: Int32;
  private let m_ambush: Int32;
  private let m_scav: Int32;
  private let m_pin: Int32;
  private let m_nearTicks: Int32;
  private let m_awayTicks: Int32;
  // A broken convoy's loot, waiting until V is near enough for Cyberbane to lay it.
  private let m_lootAt: Vector4;
  private let m_lootTier: Int32;
  private let m_lootTries: Int32;
  // The tick V last put a Wraith down, to tell V's kill of a hunted raffen from anybody else's.
  private let m_wraithTick: Int32;
  // An event's start as Cyberbane set it, handed back by a handler's Announce.
  public let eventFrom: Float;
  private let m_boxCorp: Int32;
  private let m_boxOpen: Bool;
  private let m_whyAt: Float;
  // What the Corpo Expansion has said this session (Corpo/*): each corporation's file tier, which of them has V on an
  // Internship, whether its meeting is on, and whether the next black box goes cheap with MetaCorp. A load starts it again.
  private let m_corpoTier: array<Int32>;
  private let m_internWith: array<CName>;
  // V's rung of a corporation's stock (Corpo/Board), and whether the Corpo Expansion has said so this session.
  private let m_boardCorp: array<CName>;
  private let m_boardRung: array<Int32>;
  private let m_boardKnown: Bool;
  private let m_corpoMeeting: Bool;
  private let m_boxCold: Bool;
  private let m_coldCorp: Int32;     // the corporation V settled with, whose box is worth less
  private let m_kinAsked: Bool;      // the kin question was put this session
  private let m_vThere: Bool;        // V was at the event's place in its time
  private let m_heldAway: Bool;      // the story held V while the job was on
  // A corporation's whistleblower the Corpo Expansion says needs out of the city (Corpo/Exodus), n"" for none.
  private let m_exodusCorp: CName;
  // Kinship already told to the Corpo Expansion this session, and whether it has said anything about Internships yet.
  private let m_kinSaid: Bool;
  private let m_internKnown: Bool;
  // A hunted raffen died and Cyberbane may still say it was V (SlainByV, API level 3): the Rival, until the next tick.
  private let m_slainWait: Int32;

  // ---- The session ------------------------------------------------------------------------------------------

  public func Start(game: GameInstance) -> Void {
    ArrayClear(this.m_corpoTier);
    ArrayClear(this.m_internWith);
    ArrayClear(this.m_boardCorp);
    ArrayClear(this.m_boardRung);
    this.m_boardKnown = false;
    this.m_corpoMeeting = false;
    this.m_boxCold = false;
    this.m_slainWait = 0;
    this.m_exodusCorp = n"";
    this.m_kinSaid = false;
    this.m_internKnown = false;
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
      this.m_ransom = new MMRansomHandler();
      this.m_ransom.jobs = this;
      this.m_fields = new MMFieldsHandler();
      this.m_fields.jobs = this;
      this.m_titles = MMMakeTitles();
      this.m_fire = MMMakeFire();
      this.m_fire.jobs = this;
      this.m_family = MMMakeFamily();
      this.m_family.jobs = this;
      this.m_caravans = new MMCaravans();
      this.m_caravans.jobs = this;
    }
    CyberbaneAPI.RegisterListener(game, this.m_listener);
    CyberbaneAPI.RegisterEventKind(game, MMEventCamp(), this.m_camp, n"CyberbaneMadmax-Event-Camp");
    CyberbaneAPI.RegisterEventKind(game, MMEventStar(), this.m_star, n"CyberbaneMadmax-Event-Star");
    CyberbaneAPI.RegisterEventKind(game, MMEventRansom(), this.m_ransom, n"CyberbaneMadmax-Event-Ransom");
    CyberbaneAPI.RegisterEventKind(game, MMEventFields(), this.m_fields, n"CyberbaneMadmax-Event-Fields");
    this.m_titles.Register(game);
    this.m_fire.Start(game);
    this.m_family.Start(game);
    this.m_live = true;
    this.MakeCard(game);
    MMLog.Info("The road's work is on.");
  }

  // The session is ending (the system's detach, on a load or a quit to the menu): only forget. Nothing is taken out of
  // the world or ordered anywhere while the game tears it down, as Cyberbane's own detach does; what was out was never
  // saved, and Cyberbane clears its people at the next session's start.
  public func Stop(game: GameInstance) -> Void {
    this.m_family.Stop(game);
    CyberbaneAPI.UnregisterListener(game, this.m_listener);
  }

  // Switched off: the job's people and pin, a caravan, the Fire and its riders go the safe way. A job still on the books
  // asks Cyberbane again, or ends as nobody's fault, once MADMAX is back on.
  private func StandDown(game: GameInstance) -> Void {
    this.ReleaseWorld(game);
    this.m_caravans.Release(game);
    this.m_fire.Stop(game);
    MMLog.Info("MADMAX or Cyberbane was switched off: everything of MADMAX's in the world stood down.");
  }

  public func Reset(game: GameInstance) -> Void {
    this.ReleaseWorld(game);
    this.m_caravans.Release(game);
    this.m_fire.Stop(game);
    this.m_fire.Start(game);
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
    // A raffen's death Cyberbane never said was V's.
    if this.m_slainWait > 0 {
      let rival = this.m_slainWait;
      this.m_slainWait = 0;
      if book.Kind() == MMJobHunt() && book.Rival() == rival {
        this.HuntNotYou(game, book, rival);
      }
    }
    let on = s.enabled && s.jobs;
    if !IsNameValid(this.m_exodusCorp) {
      this.m_exodusCorp = MMKeptExodus(game);   // told of before a load
    }
    // The black box question went with a load: put again (the clan's book keeps whose box it was).
    if on && !this.m_boxOpen {
      let clanBox = MMClanBook.Get(game);
      let left = IsDefined(clanBox) ? clanBox.TakeAsk(MMTokenBox()) : 0;
      if left > 0 {
        this.AskBox(game, left - 1);
      }
    }
    CyberbaneAPI.SetEventKindOn(game, MMEventCamp(), on && s.jobCamps);
    CyberbaneAPI.SetEventKindOn(game, MMEventStar(), on && s.jobStars);
    CyberbaneAPI.SetEventKindOn(game, MMEventRansom(), on && s.ransoms);
    CyberbaneAPI.SetEventKindOn(game, MMEventFields(), on && s.jobFields);
    this.LootTick(game);
    if !s.enabled || !CyberbaneAPI.IsEnabled() {
      if this.m_live {
        this.m_live = false;
        this.StandDown(game);
      }
      return;
    }
    if !this.m_live {
      this.m_live = true;
      this.m_fire.Start(game);   // the Fire's lines back in street talk
    }
    let quiet = MMStoryHolds(game);
    if book.Kind() == MMJobNone() {
      if !quiet {
        this.MaybeOffer(game, book, s);
      }
    } else {
      this.Run(game, book);
    }
    let convoyJob = book.State() == MMJobAccepted() && (book.Kind() == MMJobConvoy() || MMJobIsHaul(book.Kind()));
    this.m_caravans.Tick(game, s, convoyJob || quiet, this.m_ticks);
    if s.share && this.m_ticks % 15 == 7 && !quiet {
      this.SharesTick(game, book);
    }
    if this.m_ticks % 5 == 0 {
      this.RefreshCard(game, book);
      this.BakkerTick(game);
    }
    if this.m_ticks % 15 == 9 {
      this.ColdTick(game);
      if !quiet {
        this.KinTick(game, s);
      }
    }
    this.m_fire.Tick(game);
    this.m_family.Tick(game);
    if this.m_ticks % 30 == 17 {
      this.m_titles.Check(game);
    }
  }

  // ---- Who is where, and who stands where with V --------------------------------------------------------------

  private func InBadlands(game: GameInstance) -> Bool {
    return Equals(CyberbaneAPI.CurrentDistrict(game), n"Badlands");
  }

  private func Band(game: GameInstance, nation: Int32) -> Int32 {
    return MMBandOf(CyberbaneAPI.GetStanding(game, MMNationAt(nation)));
  }

  // A nation at this band or better, at random among those that are; -1 for none.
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

  // A job only puts people in the world whose faction is switched on, or Cyberbane refuses them and it could only fail.
  private func WraithsOn() -> Bool {
    return CyberbaneAPI.FactionOn(n"Wraiths");
  }

  // Biotechnica's id when the Corpo Expansion has registered it; a label otherwise.
  private func CorpFaction(corp: Int32) -> CName {
    if corp == MMCorpBiotechnica() {
      return this.Registered(n"Biotechnica") ? n"Biotechnica" : n"";
    }
    return MMCorpFaction(corp);
  }

  // Whether somebody has registered a faction: Cyberbane says so on level 3; before that a registered faction has a name.
  public func Registered(id: CName) -> Bool {
    let known = MMFactionKnown(id);
    return known >= 0 ? known == 1 : StrLen(CyberbaneAPI.FactionName(id)) > 0;
  }

  private func CorpOn(corp: Int32) -> Bool {
    let f = this.CorpFaction(corp);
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

  // ---- Offering a job -------------------------------------------------------------------------------------------

  private func MaybeOffer(game: GameInstance, book: ref<MMJobBook>, s: ref<MMSettings>) -> Void {
    if !s.jobs || !this.InBadlands(game) {
      return;
    }
    // The Corpo Expansion's meeting is on out here, or V works for a corporation: no road work.
    if this.m_corpoMeeting {
      this.Why(game, "the Corpo Expansion's meeting is on in the Badlands");
      return;
    }
    if this.AnyInternship() {
      this.Why(game, "V is on a corporation's Internship (the cold shoulder)");
      return;
    }
    let now = MMRoadNow(game);
    if book.NextAt() <= 0.0 {
      book.SetNextAt(now + MMConfig.JobFirstDelay());
      return;
    }
    let sys = MMSystem.Get(game);
    if now < book.NextAt() || this.m_ticks % MMConfig.JobLookEveryTicks() != 0 || !IsDefined(sys) || !sys.MayOffer(game) {
      return;
    }
    let early = CyberbaneAPI.BeforeYoureKnownHolds(game);
    let storm = s.storms && MMInSandstorm(game);
    let clan = MMClanBook.Get(game);
    // Somebody else's event holds Cyberbane's one slot: only work that needs no event is offered.
    let slot = !MMEventSlotBusy(game);
    let kinds: array<Int32>;
    if s.jobConvoys && !this.m_caravans.Out() {
      ArrayPush(kinds, MMJobConvoy());
      ArrayPush(kinds, MMJobConvoy());
      ArrayPush(kinds, MMJobConvoy());
    }
    if slot && s.jobCamps && this.AldecaldosWelcome(game) && this.WraithsOn() {
      ArrayPush(kinds, MMJobCamp());
      if !s.nightRaids || this.IsNight(game) || storm {
        ArrayPush(kinds, MMJobCamp());
        ArrayPush(kinds, MMJobCamp());
      }
    }
    if slot && s.jobStars && !early && this.WraithsOn() && this.Band(game, MMNationIndex(n"MetaCorp")) >= MMBandKnown() {
      ArrayPush(kinds, MMJobStar());
      ArrayPush(kinds, MMJobStar());
    }
    if s.jobHauls && !early && !this.m_caravans.Out() && this.Band(game, MMNationIndex(n"Jodes")) >= MMBandKnown() {
      ArrayPush(kinds, MMJobHaul());
      ArrayPush(kinds, MMJobHaul());
    }
    if storm && s.jobHauls && !early && !this.m_caravans.Out() && this.NationAtLeast(game, MMBandKnown()) >= 0 {
      ArrayPush(kinds, MMJobStorm());
      ArrayPush(kinds, MMJobStorm());
      ArrayPush(kinds, MMJobStorm());
    }
    if s.jobHunts && this.AldecaldosWelcome(game) && this.WraithsOn() && this.HuntTarget(game) > 0 {
      ArrayPush(kinds, MMJobHunt());
      ArrayPush(kinds, MMJobHunt());
    }
    // Never over a blood price still asked in the camp's thread: a ransom would put it out of the phone.
    if slot && s.ransoms && this.AldecaldosWelcome(game) && this.WraithsOn() && !(IsDefined(clan) && clan.BloodOpen()) {
      ArrayPush(kinds, MMJobRansom());
      // The raffen come back sooner for somebody who pays.
      if IsDefined(clan) && clan.RansomsPaid() > 0 {
        ArrayPush(kinds, MMJobRansom());
      }
    }
    if slot && s.jobFields && !early && this.Band(game, MMNationIndex(n"Thelas")) >= MMBandKnown() {
      ArrayPush(kinds, MMJobFields());
      ArrayPush(kinds, MMJobFields());
    }
    if s.jobBorder && !early && !this.m_caravans.Out() && this.CorpOn(MMCorpMilitech())
       && this.Band(game, MMNationIndex(n"Jodes")) >= MMBandKnown() {
      ArrayPush(kinds, MMJobBorder());
      ArrayPush(kinds, MMJobBorder());
    }
    // Somebody the Corpo Expansion says needs out comes first; without it, now and then a family in trouble.
    if s.jobExodus && !this.m_caravans.Out() && this.AldecaldosWelcome(game)
       && (IsNameValid(this.m_exodusCorp) || (!early && RandF() < MMConfig.ExodusChance())) {
      ArrayPush(kinds, MMJobExodus());
      if IsNameValid(this.m_exodusCorp) {
        ArrayPush(kinds, MMJobExodus());
        ArrayPush(kinds, MMJobExodus());
        ArrayPush(kinds, MMJobExodus());
      }
    }
    if storm && s.storms && MMEscortsOn() && this.AldecaldosWelcome(game) {
      ArrayPush(kinds, MMJobStranded());
      ArrayPush(kinds, MMJobStranded());
    }
    // Each kind tried once, in a random order weighted by how often it is listed.
    while ArraySize(kinds) > 0 {
      let kind = kinds[RandRange(0, ArraySize(kinds))];
      if this.Offer(game, book, kind) {
        sys.NoteOffer(game);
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
    if kind == MMJobHaul() || kind == MMJobStorm() { return this.OfferHaul(game, book, kind); }
    if kind == MMJobHunt() { return this.OfferHunt(game, book); }
    if kind == MMJobRansom() { return this.OfferRansom(game, book); }
    if kind == MMJobFields() { return this.OfferFields(game, book); }
    if kind == MMJobBorder() { return this.OfferBorder(game, book); }
    if kind == MMJobExodus() { return this.OfferExodus(game, book); }
    if kind == MMJobStranded() { return this.OfferStranded(game, book); }
    return false;
  }

  // A start V can reach by the time it sets off, and an end well beyond it, among the Badlands' fast-travel points.
  public func PickRoute(game: GameInstance, out start: Vector4, out startName: String, out end: Vector4, out endName: String) -> Bool {
    let positions: array<Vector4>;
    let names: array<String>;
    CyberbaneAPI.FindPlaces(game, n"Badlands", 100.0, MMConfig.PlacesMax(), positions, names);
    let count = Min(ArraySize(positions), ArraySize(names));
    if count < 2 {
      return false;
    }
    let v = this.VPos(game);
    let best = -1;
    let bestGap = 100000.0;
    let i = 0;
    while i < count {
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
    while j < count {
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
    CyberbaneAPI.FindPlaces(game, n"Badlands", minD, maxD, positions, names);
    let count = Min(ArraySize(positions), ArraySize(names));
    if count <= 0 {
      return false;
    }
    let k = RandRange(0, count);
    at = positions[k];
    name = names[k];
    return true;
  }

  // Places in one of the game's districts inside the Badlands, between two distances from V. Cyberbane's own list when it
  // has one; otherwise, while V is in that district, the places close by (up to nearMax), since the game files the
  // Badlands' fast-travel points under its two halves rather than the districts inside them.
  private func PlacesIn(game: GameInstance, placeId: CName, minD: Float, maxD: Float, nearMax: Float,
                        out positions: array<Vector4>, out names: array<String>) -> Int32 {
    if MMFindPlacesIn(game, placeId, minD, maxD, positions, names) <= 0 && Equals(MMPlaceId(game), placeId) {
      CyberbaneAPI.FindPlaces(game, n"Badlands", minD, nearMax, positions, names);
    }
    return Min(ArraySize(positions), ArraySize(names));
  }

  // An event in Cyberbane's one slot, with its own window where Cyberbane offers that.
  private func StartEv(game: GameInstance, kind: CName, side: CName, at: Vector4, lead: Float, sender: CName,
                       window: Float) -> Bool {
    let set = MMStartEventFor(game, kind, side, at, lead, sender, window);
    if set >= 0 {
      return set == 1;
    }
    return CyberbaneAPI.StartEventFrom(game, kind, side, at, lead, sender);
  }

  // How long an event stays open once its time comes: its own window on level 3, Cyberbane's usual one before.
  private func EventWindow(kind: Int32) -> Float {
    if !MMLevel3() {
      return 5400.0;
    }
    if kind == MMJobCamp() { return MMConfig.CampWindow(); }
    if kind == MMJobRansom() { return MMConfig.RansomWindow(); }
    if kind == MMJobFields() { return MMConfig.FieldsWindow(); }
    return MMConfig.StarWindow();
  }

  private func OfferConvoy(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let early = CyberbaneAPI.BeforeYoureKnownHolds(game);
    let corps: array<Int32>;
    if this.CorpOn(MMCorpBiotechnica()) {
      ArrayPush(corps, MMCorpBiotechnica());
    }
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
    if ArraySize(corps) == 0 {
      return false;
    }
    let corp = corps[RandRange(0, ArraySize(corps))];
    let need = MMCorpBandNeeded(corp);
    let offerer = MMOffererRelay();
    let nation = this.NationAtLeast(game, Max(need, MMBandKnown()));
    if nation >= 0 && (need > MMBandStranger() || RandF() < 0.5) {
      offerer = MMOffererOfNation(nation);
    }
    if need > MMBandStranger() && offerer == MMOffererRelay() {
      return false;
    }
    let start: Vector4;
    let end: Vector4;
    let startName: String;
    let endName: String;
    if !this.PickRoute(game, start, startName, end, endName) {
      return false;
    }
    let from = MMGameSeconds(game) + MMConfig.ConvoyLeadSeconds();
    book.Begin(MMJobConvoy(), offerer, MMRoadNow(game), from, from + MMConfig.ConvoyWindowSeconds());
    book.SetCorp(corp);
    // Heavier with a nation that trusts V, or when the corporation has V's file at tier 3 or above (Corpo/Tier).
    book.SetHeavy((nation >= 0 && this.Band(game, nation) >= MMBandTrusted()) || this.CorpoTier(corp) >= 3);
    book.AddPoint(start);
    book.AddPoint(end);
    this.MaybeBid(game, book);
    let text = MMTf(n"CyberbaneMadmax-Offer-Convoy", [MMT(MMCorpNameKey(corp)), startName, CyberbaneAPI.ClockWord(from), endName]);
    this.Ask(game, book, text, n"CyberbaneMadmax-Answer-In", n"CyberbaneMadmax-Answer-Out");
    MMLog.Info(s"Offered a convoy job (corp \(corp), offerer \(offerer)).");
    return true;
  }

  // A long haul for the Jodes, or a Storm Run through a sandstorm for whichever nation needs it.
  private func OfferHaul(game: GameInstance, book: ref<MMJobBook>, kind: Int32) -> Bool {
    let start: Vector4;
    let end: Vector4;
    let startName: String;
    let endName: String;
    if !CyberbaneAPI.FactionOn(n"Aldecaldos") || !this.PickRoute(game, start, startName, end, endName) {
      return false;
    }
    let nation = kind == MMJobStorm() ? this.NationAtLeast(game, MMBandKnown()) : MMNationIndex(n"Jodes");
    if nation < 0 {
      return false;
    }
    let from = MMGameSeconds(game) + MMConfig.ConvoyLeadSeconds();
    book.Begin(kind, MMOffererOfNation(nation), MMRoadNow(game), from, from + MMConfig.ConvoyWindowSeconds());
    book.AddPoint(start);
    book.AddPoint(end);
    let key = kind == MMJobStorm() ? n"CyberbaneMadmax-Offer-Storm" : n"CyberbaneMadmax-Offer-Haul";
    this.Ask(game, book, MMTf(key, [startName, CyberbaneAPI.ClockWord(from), endName]), n"CyberbaneMadmax-Answer-Ride",
             n"CyberbaneMadmax-Answer-Out");
    MMLog.Info(s"Offered a haul to ride with (kind \(kind)).");
    return true;
  }

  // The Jodes' run past the SoCal crossing: get their truck there, past the Militech company cars on the last stretch.
  // The border guards are the law, and nobody is set against them.
  private func OfferBorder(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let ends: array<Vector4>;
    let endNames: array<String>;
    let n = this.PlacesIn(game, MMConfig.BorderPlace(), 0.0, MMConfig.PlacesMax(), MMConfig.BorderEndMax(), ends, endNames);
    if n <= 0 || !CyberbaneAPI.FactionOn(n"Aldecaldos") {
      return false;
    }
    let k = RandRange(0, n);
    let end = ends[k];
    let starts: array<Vector4>;
    let startNames: array<String>;
    CyberbaneAPI.FindPlaces(game, n"Badlands", MMConfig.RouteStartMin(), MMConfig.RouteStartMax(), starts, startNames);
    let count = Min(ArraySize(starts), ArraySize(startNames));
    let best = -1;
    let i = 0;
    while i < count {
      if Vector4.Distance(starts[i], end) >= MMConfig.BorderRouteMin() && (best < 0 || RandF() < 0.5) {
        best = i;
      }
      i += 1;
    }
    if best < 0 {
      return false;
    }
    let jodes = MMNationIndex(n"Jodes");
    let from = MMGameSeconds(game) + MMConfig.ConvoyLeadSeconds();
    book.Begin(MMJobBorder(), MMOffererOfNation(jodes), MMRoadNow(game), from, from + MMConfig.ConvoyWindowSeconds());
    book.SetCorp(MMCorpMilitech());
    book.AddPoint(starts[best]);
    book.AddPoint(end);
    this.Ask(game, book, MMTf(n"CyberbaneMadmax-Offer-Border", [startNames[best], CyberbaneAPI.ClockWord(from), endNames[k]]),
             n"CyberbaneMadmax-Answer-Ride", n"CyberbaneMadmax-Answer-Out");
    MMLog.Info("Offered a border run.");
    return true;
  }

  // Somebody needs out of Night City: the Aldecaldos take them in at a camp far out, and V rides with the truck. Asked by
  // the Corpo Expansion for a whistleblower V spared; otherwise a family in trouble with Militech.
  private func OfferExodus(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let start: Vector4;
    let end: Vector4;
    let startName: String;
    let endName: String;
    let crossed = this.m_exodusCorp;   // who they ran from; whoever comes after them may be hired
    let corp = MMPursuerCorp(this.m_exodusCorp);
    if !this.CorpOn(corp) {
      corp = MMCorpMilitech();
    }
    if !this.CorpOn(corp) || !CyberbaneAPI.FactionOn(n"Aldecaldos") || !this.PickRoute(game, start, startName, end, endName) {
      return false;
    }
    let from = MMGameSeconds(game) + MMConfig.ConvoyLeadSeconds();
    book.Begin(MMJobExodus(), MMOffererAldecaldos(), MMRoadNow(game), from, from + MMConfig.ConvoyWindowSeconds());
    book.SetCorp(corp);
    book.AddPoint(start);
    book.AddPoint(end);
    let text = IsNameValid(this.m_exodusCorp)
      ? MMTf(n"CyberbaneMadmax-Offer-ExodusCorpo", [CyberbaneAPI.FactionName(crossed), startName, CyberbaneAPI.ClockWord(from), endName])
      : MMTf(n"CyberbaneMadmax-Offer-Exodus", [startName, CyberbaneAPI.ClockWord(from), endName]);
    this.m_exodusFromCorpo = IsNameValid(this.m_exodusCorp);
    this.m_exodusCorp = n"";
    MMKeepExodus(game, n"");
    this.Ask(game, book, text, n"CyberbaneMadmax-Answer-Ride", n"CyberbaneMadmax-Answer-Out");
    MMLog.Info(s"Offered an Exodus haul (pursued by corp \(corp)).");
    return true;
  }

  // A family's car died in a sandstorm: reach them, and keep them alive with you until it blows over.
  private func OfferStranded(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let at: Vector4;
    let name: String;
    if !this.PickPlace(game, MMConfig.StrandedPlaceMin(), MMConfig.StrandedPlaceMax(), at, name) {
      return false;
    }
    let now = MMRoadNow(game);
    book.Begin(MMJobStranded(), MMOffererAldecaldos(), now, now, now + MMConfig.StrandedHours() * 3600.0);
    book.AddPoint(at);
    this.Ask(game, book, MMTf(n"CyberbaneMadmax-Offer-Stranded", [name]), n"CyberbaneMadmax-Answer-Coming",
             n"CyberbaneMadmax-Answer-Cant");
    MMLog.Info("Offered a family stranded in the storm.");
    return true;
  }

  // Biotechnica's field crew working the flats, with its hired guns: Thelas want it broken up.
  private func OfferFields(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let places: array<Vector4>;
    let names: array<String>;
    let n = this.PlacesIn(game, MMConfig.FieldsPlace(), MMConfig.FieldsPlaceMin(), MMConfig.StarPlaceMax(), MMConfig.FieldsPlaceMax(),
                          places, names);
    if n <= 0 {
      return false;
    }
    let k = RandRange(0, n);
    let thelas = MMNationIndex(n"Thelas");
    let window = this.EventWindow(MMJobFields());
    this.eventFrom = 0.0;
    if !this.StartEv(game, MMEventFields(), n"Thelas", places[k], MMConfig.FieldsLeadSeconds(), MMNationSender(thelas), window) {
      return false;
    }
    let from = this.eventFrom > 0.0 ? this.eventFrom : MMGameSeconds(game) + MMConfig.FieldsLeadSeconds();
    book.Begin(MMJobFields(), MMOffererOfNation(thelas), MMRoadNow(game), from, from + window);
    book.SetCorp(MMCorpBiotechnica());
    book.AddPoint(places[k]);
    this.m_started = true;
    this.Ask(game, book, MMTf(n"CyberbaneMadmax-Offer-Fields", [names[k], CyberbaneAPI.ClockWord(from)]),
             n"CyberbaneMadmax-Answer-In", n"CyberbaneMadmax-Answer-Out");
    MMLog.Info("Offered Biotechnica's field crew.");
    return true;
  }

  // Events in Cyberbane's one slot go ahead whether V says yes or not; only a yes is a promise.
  private func OfferCamp(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let at: Vector4;
    let name: String;
    if !this.PickPlace(game, MMConfig.CampPlaceMin(), MMConfig.CampPlaceMax(), at, name) {
      return false;
    }
    this.eventFrom = 0.0;
    let window = this.EventWindow(MMJobCamp());
    if !this.StartEv(game, MMEventCamp(), n"Aldecaldos", at, MMConfig.CampLeadSeconds(), MMAldecaldosSender(), window) {
      return false;
    }
    let from = this.eventFrom > 0.0 ? this.eventFrom : MMGameSeconds(game) + MMConfig.CampLeadSeconds();
    book.Begin(MMJobCamp(), MMOffererAldecaldos(), MMRoadNow(game), from, from + window);
    book.AddPoint(at);
    this.m_started = true;
    this.Ask(game, book, MMTf(n"CyberbaneMadmax-Offer-Camp", [name, CyberbaneAPI.ClockWord(from)]),
             n"CyberbaneMadmax-Answer-Coming", n"CyberbaneMadmax-Answer-Cant");
    MMLog.Info("Offered a camp to defend.");
    return true;
  }

  private func OfferStar(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let at: Vector4;
    let name: String;
    if !this.PickPlace(game, MMConfig.StarPlaceMin(), MMConfig.StarPlaceMax(), at, name) {
      return false;
    }
    // The recovery team's corporation, switched on under Factions, or the box is had from the raffen alone.
    let corp = RandF() < 0.6 ? MMCorpMilitech() : MMCorpArasaka();
    if !this.CorpOn(corp) {
      corp = corp == MMCorpMilitech() ? MMCorpArasaka() : MMCorpMilitech();
    }
    this.m_star.corp = corp;
    this.m_star.hired = RandF() < MMConfig.StarHiredChance();
    this.eventFrom = 0.0;
    let meta = MMNationIndex(n"MetaCorp");
    let window = this.EventWindow(MMJobStar());
    if !this.StartEv(game, MMEventStar(), n"MetaCorp", at, MMConfig.StarLeadSeconds(), MMNationSender(meta), window) {
      return false;
    }
    let from = this.eventFrom > 0.0 ? this.eventFrom : MMGameSeconds(game) + MMConfig.StarLeadSeconds();
    book.Begin(MMJobStar(), MMOffererOfNation(meta), MMRoadNow(game), from, from + window);
    book.SetCorp(corp);
    book.AddPoint(at);
    this.m_started = true;
    this.MaybeBid(game, book);
    this.Ask(game, book, MMTf(n"CyberbaneMadmax-Offer-Star", [MMT(MMCorpNameKey(corp)), name, CyberbaneAPI.ClockWord(from)]),
             n"CyberbaneMadmax-Answer-In", n"CyberbaneMadmax-Answer-Out");
    MMLog.Info("Offered a downed AV.");
    return true;
  }

  // The raffen took somebody from a camp. Pay through the relay, go and get them back, or leave it to the clan.
  private func OfferRansom(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    let at: Vector4;
    let name: String;
    if !this.PickPlace(game, MMConfig.RansomPlaceMin(), MMConfig.RansomPlaceMax(), at, name) {
      return false;
    }
    this.m_ransom.paid = false;
    this.eventFrom = 0.0;
    let window = this.EventWindow(MMJobRansom());
    if !this.StartEv(game, MMEventRansom(), n"Wraiths", at, MMConfig.RansomLeadSeconds(), MMAldecaldosSender(), window) {
      return false;
    }
    let from = this.eventFrom > 0.0 ? this.eventFrom : MMGameSeconds(game) + MMConfig.RansomLeadSeconds();
    book.Begin(MMJobRansom(), MMOffererAldecaldos(), MMRoadNow(game), from, from + window);
    book.AddPoint(at);
    this.m_started = true;
    let options: array<String>;
    ArrayPush(options, MMT(n"CyberbaneMadmax-Answer-PayRansom"));
    ArrayPush(options, MMT(n"CyberbaneMadmax-Answer-Rescue"));
    ArrayPush(options, MMT(n"CyberbaneMadmax-Answer-NotMine"));
    let text = MMTf(n"CyberbaneMadmax-Offer-Ransom", [name, IntToString(MMConfig.RansomPrice()), CyberbaneAPI.ClockWord(from)]);
    if CyberbaneAPI.AskPriced(game, MMAldecaldosSender(), text, options, MMConfig.RansomPrice(), book.Serial(), this.m_answers) {
      let clan = MMClanBook.Get(game);
      if IsDefined(clan) {
        clan.NoteAsk(book.Serial(), MMConfig.RansomPrice());
      }
      MMKinQuestionGone(game);   // it takes the place of their kin offer, which is put again later
      book.SetState(MMJobOffered());
    } else {
      if this.S(game).texts {
        CyberbaneAPI.SendAside(game, MMAldecaldosSender(), text);
      }
      this.Accept(game, book, false);
    }
    MMLog.Info("Offered a ransom.");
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
    let now = MMRoadNow(game);
    book.Begin(MMJobHunt(), MMOffererAldecaldos(), now, now, now + MMConfig.HuntDays() * MMConfig.SecondsPerDay());
    book.SetRival(id);
    let text = MMTf(n"CyberbaneMadmax-Offer-Hunt", [CyberbaneAPI.RivalName(game, id), MMT(MMCrimeKey(MMCrimeOf(id)))]);
    this.Ask(game, book, text, n"CyberbaneMadmax-Answer-Hunt", n"CyberbaneMadmax-Answer-NotMine");
    MMLog.Info(s"Offered a raffen hunt (Rival \(id)).");
    return true;
  }

  // After a stopped convoy: hold the wreck for the nation until its truck comes.
  private func MaybeClaim(game: GameInstance, offerer: Int32, at: Vector4, corp: Int32) -> Void {
    let book = MMJobBook.Get(game);
    let s = this.S(game);
    if !IsDefined(book) || !s.claims || MMOffererNation(offerer) < 0 || RandF() >= MMConfig.ClaimChance() {
      return;
    }
    let now = MMRoadNow(game);
    book.Begin(MMJobClaim(), offerer, now, now, now + MMConfig.ClaimSeconds());
    book.SetCorp(corp);
    book.AddPoint(at);
    this.Ask(game, book, MMT(n"CyberbaneMadmax-Offer-Claim"), n"CyberbaneMadmax-Answer-Hold", n"CyberbaneMadmax-Answer-CantStay");
    MMLog.Info("Offered a salvage claim.");
  }

  // Another nation wanted the same job. Taking it cools them, never below neutral.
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

  // The offer as a question, from Icarus (MMJobAsker), who says first whose work it is. Where the phone can't ask, the
  // offer goes out as a plain text and the job goes ahead with no promise made, since nobody said yes.
  private func Ask(game: GameInstance, book: ref<MMJobBook>, text: String, yes: CName, no: CName) -> Void {
    let options: array<String>;
    ArrayPush(options, MMT(yes));
    ArrayPush(options, MMT(no));
    let sender = MMJobAsker(book.Kind());
    let client = Equals(sender, MMRelaySender()) ? MMIcarusClient(book.Offerer()) : "";
    let said = StrLen(client) > 0 ? MMTf(n"CyberbaneMadmax-Icarus-Pitch", [client, text]) : text;
    if CyberbaneAPI.AskPriced(game, sender, said, options, 0, book.Serial(), this.m_answers) {
      if Equals(sender, MMAldecaldosSender()) {
        MMKinQuestionGone(game);
      }
      book.SetState(MMJobOffered());
      return;
    }
    if this.S(game).texts {
      CyberbaneAPI.SendAside(game, sender, said);
    }
    this.Accept(game, book, false);
  }

  // ---- Answers ---------------------------------------------------------------------------------------------

  // Cyberbane takes a price the moment V answers; one taken for something already settled (paid from the Hub or the
  // site, lapsed, or a job already over) goes back to V.
  public func OnAnswer(game: GameInstance, token: Int32, choice: Int32, paid: Bool) -> Void {
    let clan = MMClanBook.Get(game);
    let price = IsDefined(clan) ? clan.TakeAsk(token) : 0;
    if !this.Answered(game, token, choice, paid, price) && paid {
      MMRefund(game, price, token >= MMTokenShare() ? MMNationSender(token - MMTokenShare()) : MMAldecaldosSender());
    }
  }

  // True when a price paid with the answer was used.
  private func Answered(game: GameInstance, token: Int32, choice: Int32, paid: Bool, price: Int32) -> Bool {
    let book = MMJobBook.Get(game);
    if token >= MMTokenShare() {
      return this.ShareAnswered(game, token - MMTokenShare(), choice, paid, price);
    }
    if token == MMTokenBox() {
      this.BoxAnswered(game, choice);
      return false;
    }
    if token == MMTokenKin() {
      this.KinAnswered(game, choice);
      return false;
    }
    if this.m_family.Answered(game, token, choice) {
      return false;
    }
    if !IsDefined(book) || token != book.Serial() || book.State() != MMJobOffered() {
      return false;   // an old question, for a job already over
    }
    if book.Kind() == MMJobRansom() {
      return this.RansomAnswered(game, book, choice, paid);
    }
    if choice == 0 {
      // A yes that comes too late to keep is no promise: an event goes ahead without V's word, a convoy or a haul has
      // gone, and V is told which.
      if !this.StillReachable(game, book) {
        let event = MMJobIsEvent(book.Kind());
        CyberbaneAPI.SendAside(game, MMJobAsker(book.Kind()),
                               MMT(event ? n"CyberbaneMadmax-Job-TooLateEvent" : n"CyberbaneMadmax-Job-TooLate"));
        if event {
          book.SetState(MMJobAccepted());
          book.SetPromised(false);
        } else {
          this.Finish(game, book, MMEndDeclined());
        }
        return false;
      }
      this.Accept(game, book, true);
      return false;
    }
    // No. An event goes ahead without V's promise; anything else is simply not taken.
    if MMJobIsEvent(book.Kind()) {
      book.SetState(MMJobAccepted());
      book.SetPromised(false);
      return false;
    }
    this.Finish(game, book, MMEndDeclined());
    return false;
  }

  private func RansomAnswered(game: GameInstance, book: ref<MMJobBook>, choice: Int32, paid: Bool) -> Bool {
    if choice == 0 {
      if !paid {
        return false;   // V couldn't pay; the question stays open
      }
      // Paid: the raffen let them go, and nobody is placed at the hold-out.
      this.m_ransom.paid = true;
      book.SetState(MMJobAccepted());
      book.SetPromised(true);
      let clan = MMClanBook.Get(game);
      if IsDefined(clan) {
        clan.AddRansomPaid();
      }
      this.Finish(game, book, MMEndKept());
      MMEndEvent(game, MMEventRansom());   // nobody is held there now, so the slot is free for the next event
      return true;
    }
    book.SetState(MMJobAccepted());
    book.SetPromised(choice == 1 && this.StillReachable(game, book));
    return false;
  }

  // Could V still make this job if V said yes now? A convoy or a haul sets off from its start at From; an event runs
  // through its window to Until. Either has to be at least JobAnswerLead away, on the game's clock the job is set by.
  private func StillReachable(game: GameInstance, book: ref<MMJobBook>) -> Bool {
    // A hunt, a wreck and a stranded family have no start to miss: they are there until they are over, on the road's own
    // clock. Held against the game's, every one of them was taken back seconds after it was asked.
    if book.Kind() == MMJobHunt() || book.Kind() == MMJobClaim() || book.Kind() == MMJobStranded() {
      return MMRoadNow(game) < book.Until();
    }
    // An event is there until its hours are out, and a convoy waits for V at its start as long (RunConvoy).
    return MMGameSeconds(game) <= book.Until() - MMConfig.JobAnswerLead();
  }

  private func Accept(game: GameInstance, book: ref<MMJobBook>, promised: Bool) -> Void {
    book.SetState(MMJobAccepted());
    book.SetPromised(promised);
    if book.Kind() == MMJobConvoy() || MMJobIsHaul(book.Kind()) {
      this.StartConvoy(game, book);
    }
    MMLog.Info(s"Job \(book.Serial()) taken on (promised: \(promised)).");
  }

  // ---- Running the job --------------------------------------------------------------------------------------

  private func Run(game: GameInstance, book: ref<MMJobBook>) -> Void {
    let kind = book.Kind();
    // A question nobody answered, or one V could no longer keep if V answered it now: an event goes ahead unpromised,
    // anything else is withdrawn.
    if book.State() == MMJobOffered()
       && (MMRoadNow(game) - book.OfferedAt() > MMConfig.JobAnswerWait() || !this.StillReachable(game, book)) {
      if MMJobIsEvent(kind) {
        MMSettleJobAsk(game, kind, book.Offerer(), book.Serial());
        book.SetState(MMJobAccepted());
        book.SetPromised(false);
      } else {
        this.Finish(game, book, MMEndDeclined());
        return;
      }
    }
    if kind == MMJobConvoy() || MMJobIsHaul(kind) {
      if book.State() == MMJobAccepted() {
        this.RunConvoy(game, book, MMGameSeconds(game));
      }
      return;
    }
    if MMJobIsEvent(kind) {
      this.RunEvent(game, book, MMGameSeconds(game));
      return;
    }
    if kind == MMJobHunt() {
      this.RunHunt(game, book, MMRoadNow(game));
      return;
    }
    if kind == MMJobClaim() {
      this.RunClaim(game, book, MMRoadNow(game));
    }
    if kind == MMJobStranded() {
      this.RunStranded(game, book, MMRoadNow(game));
    }
  }

  // A convoy waits where it sets off through the job's window, and Cyberbane is asked for it once V is near (RunConvoy):
  // it rolls with V there. Asked for with V's yes, it left on the hour with V still on the way, and within a minute of
  // that the job was over (1.0.9). The pin has no end of its own: it goes with the job.
  private func StartConvoy(game: GameInstance, book: ref<MMJobBook>) -> Void {
    let haul = MMJobIsHaul(book.Kind());
    if book.PointCount() < 2 || !CyberbaneAPI.FactionOn(haul ? n"Aldecaldos" : this.CorpFaction(book.Corp())) {
      this.Finish(game, book, MMEndLost());
      return;
    }
    this.m_started = true;
    this.m_convoy = 0;
    this.m_onRoad = false;
    this.m_lateWaits = 0;
    this.m_askTick = 0;
    this.m_nearTicks = 0;
    this.m_ambush = 0;
    this.m_pin = MMPin(game, haul ? n"CyberbaneMadmax-Pin-Haul" : n"CyberbaneMadmax-Pin-Convoy",
                       haul ? n"CyberbaneMadmax-PinWhy-Haul" : n"CyberbaneMadmax-PinWhy-Convoy", book.Point(0), 0.0);
  }

  // V is near its start: Cyberbane's convoy, to set off on the hour, or now when the hour has come.
  private func SendConvoy(game: GameInstance, book: ref<MMJobBook>, now: Float) -> Bool {
    let haul = MMJobIsHaul(book.Kind());
    let corp = book.Corp();
    let route: array<Vector4>;
    ArrayPush(route, book.Point(0));
    ArrayPush(route, book.Point(1));
    let spec = new CBConvoySpec();
    spec.faction = haul ? n"Aldecaldos" : this.CorpFaction(corp);
    if haul {
      let escort = MMConvoyFriendly(spec) && RandF() < MMConfig.HaulEscortChance();
      spec.vehicles = MMNomadHaul(escort);
    } else {
      spec.vehicles = MMConvoyVehicles(corp, book.Heavy());
    }
    spec.crew = haul ? MMAldecaldoCrew() : MMConvoyCrew(corp);
    spec.route = route;
    spec.startsIn = MaxF(book.From() - now, 0.0);
    spec.speed = MMRoadSpeed(this.S(game).storms && MMInSandstorm(game) ? MMConfig.StormConvoySpeed() : MMConfig.ConvoySpeed());
    spec.hostile = !haul;
    spec.rams = !haul && (corp == MMCorpMilitech() || corp == MMCorpKangTao());
    spec.leadFlees = !haul && (corp == MMCorpBiotechnica() || corp == MMCorpArasaka());
    this.m_convoy = CyberbaneAPI.RequestConvoy(game, spec);
    return this.m_convoy > 0;
  }

  // The window has closed on a convoy that has not set off. V at its start is given longer, so skipping time there, or the
  // road being held, does not cost V the job.
  private func ConvoyOverdue(book: ref<MMJobBook>, now: Float, near: Bool) -> Bool {
    if now <= book.Until() {
      return false;
    }
    if near && this.m_lateWaits < MMConfig.ConvoyLateWaits() {
      this.m_lateWaits += 1;
      book.SetUntil(now + MMConfig.ConvoyLateSeconds());
      return false;
    }
    return true;
  }

  // Cyberbane's convoy is no longer at its start, and V never met it: back to waiting for V there.
  private func ConvoyWaits(game: GameInstance) -> Void {
    if CyberbaneAPI.ConvoyOutcome(game, this.m_convoy) == CBConvoyOutcomeRunning() {
      CyberbaneAPI.ReleaseConvoy(game, this.m_convoy);
    }
    this.m_convoy = 0;
    this.m_askTick = this.m_ticks + MMConfig.ConvoyAskAgainTicks();
  }

  // V never came for it (a promise broken), or V was there and Cyberbane could not put it on the road (nobody's fault).
  private func NotMet(game: GameInstance, book: ref<MMJobBook>, near: Bool) -> Void {
    MMLog.Info(s"A convoy was not met where it set off (V there: \(near)); it goes on without V.");
    this.Finish(game, book, !near && this.Broke(book) ? MMEndBroken() : MMEndLost());
  }

  private func RunConvoy(game: GameInstance, book: ref<MMJobBook>, now: Float) -> Void {
    let haul = MMJobIsHaul(book.Kind());
    if !this.m_started {
      // After a load Cyberbane's convoy is gone. One V was already fighting over is let go; any other waits at its start.
      if book.Engaged() || now > book.Until() {
        this.Finish(game, book, MMEndLost());
      } else {
        this.StartConvoy(game, book);
      }
      return;
    }
    if now >= book.From() && MMStoryHolds(game) {
      this.m_heldAway = true;
    }
    let atStart = Vector4.Distance(this.VPos(game), book.Point(0)) <= MMConfig.ConvoyAskReach();
    if this.m_convoy <= 0 {
      if this.ConvoyOverdue(book, now, atStart) {
        this.NotMet(game, book, atStart);
        return;
      }
      if atStart && this.m_ticks >= this.m_askTick && !this.SendConvoy(game, book, now) {
        MMLog.Info(s"Cyberbane would not take the convoy: \(CyberbaneAPI.ConvoyWhyNot(game)).");
        this.Finish(game, book, MMEndLost());
      }
      return;
    }
    let h = this.m_convoy;
    let state = CyberbaneAPI.ConvoyState(game, h);
    let outcome = CyberbaneAPI.ConvoyOutcome(game, h);
    let where = CyberbaneAPI.ConvoyWhere(game, h);
    let near = Vector4.Distance(this.VPos(game), where) <= MMConfig.HaulAmbushReach();
    if state == CBConvoyContact() {
      book.SetEngaged();
    }
    if outcome == CBConvoyOutcomeBroken() {
      if haul {
        this.Finish(game, book, MMEndFailed());
      } else {
        let offerer = book.Offerer();
        this.ConvoyBrokenWord(game, book.Corp());
        this.QueueLoot(where, MMCorpLootTier(book.Corp()));
        this.Finish(game, book, MMEndKept());
        this.MaybeClaim(game, offerer, where, book.Corp());
      }
      return;
    }
    if outcome == CBConvoyOutcomeRunning() && state >= CBConvoyBoarding() {
      this.OnRoad(game, book, now, state, where, near, haul);
      return;
    }
    if !this.m_onRoad {
      // Still on paper. Cyberbane puts a convoy's cars close to its route's height, which is only known at the route's
      // points, so one caught further along a hilly road may never be put down: past its start it goes back there, and is
      // asked for again while V is near.
      if outcome != CBConvoyOutcomeRunning() || Vector4.Distance(where, book.Point(0)) > MMConfig.ConvoyStartSlack() {
        this.ConvoyWaits(game);
        return;
      }
      if this.ConvoyOverdue(book, now, atStart) {
        this.NotMet(game, book, atStart);   // ReleaseWorld lets it go
      }
      return;
    }
    if outcome == CBConvoyOutcomeArrived() {
      if haul {
        if book.Kind() == MMJobExodus() && this.m_personSeen && CyberbaneAPI.GroupAlive(game, this.m_person) == 0 {
          this.Finish(game, book, MMEndFailed());
          return;
        }
        this.Finish(game, book, this.m_nearTicks >= MMConfig.HaulNearTicks() ? MMEndKept() : (this.Broke(book) ? MMEndBroken() : MMEndLost()));
      } else {
        this.Finish(game, book, book.Engaged() ? MMEndFailed() : (this.Broke(book) ? MMEndBroken() : MMEndLost()));
      }
      return;
    }
    if outcome == CBConvoyOutcomeGotAway() {
      this.Finish(game, book, haul ? (this.Broke(book) ? MMEndBroken() : MMEndLost()) : MMEndFailed());
      return;
    }
    this.Finish(game, book, MMEndLost());   // released, or a handle Cyberbane no longer knows
  }

  // A convoy with its cars in the world: the pin goes with it, and a haul has its rider, its raiders and its law.
  private func OnRoad(game: GameInstance, book: ref<MMJobBook>, now: Float, state: Int32, where: Vector4, near: Bool, haul: Bool) -> Void {
    // However late in the window it set off, there is time for the road ahead of it.
    if !this.m_onRoad {
      this.m_onRoad = true;
      book.SetUntil(MaxF(book.Until(), now + MMConfig.ConvoyRoadSeconds()));
    }
    if this.m_pin > 0 {
      CyberbaneAPI.MovePin(game, this.m_pin, where);
    }
    if haul {
      if near && state >= CBConvoyDriving() {
        this.m_nearTicks += 1;
      }
      if book.Kind() == MMJobExodus() && this.PersonLost(game, near, state) {
        CyberbaneAPI.ReleaseConvoy(game, this.m_convoy);
        this.Finish(game, book, MMEndFailed());
        return;
      }
      if this.m_ambush == 0 && near && state == CBConvoyDriving() {
        this.HaulAmbush(game, book, where, this.m_convoy);
      }
      if this.m_ambush > 0 && !this.m_lawDone {
        if CyberbaneAPI.GroupAlive(game, this.m_ambush) > 0 {
          this.m_ambushSeen = true;
        } else {
          if this.m_ambushSeen {
            this.m_lawDone = true;
            this.ConvoyLaw(game, this.m_ambush);
          }
        }
      }
    }
    if now > book.Until() {
      CyberbaneAPI.ReleaseConvoy(game, this.m_convoy);
      this.Finish(game, book, book.Engaged() ? MMEndFailed() : (this.Broke(book) ? MMEndBroken() : MMEndLost()));
    }
  }

  // The one on their way out joins V once V is with the truck, as a bodyguard would on Cyberbane's level 5; before that
  // they ride in the back. True once they were in the world and have fallen.
  private func PersonLost(game: GameInstance, near: Bool, state: Int32) -> Bool {
    if this.m_person == 0 && near && state >= CBConvoyBoarding() {
      this.m_person = MMRequestEscort(game, MMExodusPerson(this.m_exodusFromCorpo, RandRange(0, 2)), false);
      if this.m_person <= 0 {
        this.m_person = -1;   // in the back of the truck, as before level 5
      }
    }
    if this.m_person <= 0 {
      return false;
    }
    if CyberbaneAPI.GroupAlive(game, this.m_person) > 0 {
      this.m_personSeen = true;
      return false;
    }
    return this.m_personSeen;
  }

  // Who hits a truck V rides with: the raffen on a haul or a Storm Run; the corporation's people on somebody's way out;
  // Militech's company cars on the last stretch to the border, never the border guards.
  private func HaulAmbush(game: GameInstance, book: ref<MMJobBook>, where: Vector4, convoy: Int32) -> Void {
    let kind = book.Kind();
    let end = book.Point(1);
    if kind == MMJobBorder() {
      if Vector4.Distance(where, end) <= MMConfig.BorderAmbushNear() && this.CorpOn(MMCorpMilitech()) {
        this.m_ambush = this.AmbushAhead(game, where, end, MMConfig.BorderInterceptors(), convoy, n"Militech",
                                         MMConvoyCrew(MMCorpMilitech()));
      }
      return;
    }
    if kind == MMJobExodus() {
      let corp = book.Corp();
      this.m_ambush = this.CorpOn(corp)
        ? this.AmbushAhead(game, where, end, MMConfig.ExodusPursuers(), convoy, MMCorpFaction(corp), MMConvoyCrew(corp))
        : -1;
      return;
    }
    this.m_ambush = this.WraithsOn()
      ? this.AmbushAhead(game, where, end, MMConfig.HaulAmbushers(), convoy, n"Wraiths", MMWraithCrew())
      : -1;
  }

  // People placed ahead of a convoy on its road, set against its people. The handle, or -1 when none came.
  public func AmbushAhead(game: GameInstance, where: Vector4, toward: Vector4, count: Int32, convoy: Int32, faction: CName,
                          records: array<TweakDBID>) -> Int32 {
    let dx = toward.X - where.X;
    let dy = toward.Y - where.Y;
    let len = SqrtF(dx * dx + dy * dy);
    let reach = MMInSandstorm(game) ? MMConfig.StormAmbushAhead() : MMConfig.AmbushAhead();
    let ahead = len > 1.0 ? new Vector4(where.X + dx / len * reach, where.Y + dy / len * reach, where.Z, 1.0) : where;
    let spec = new CBSpawnSpec();
    spec.faction = faction;
    spec.records = records;
    spec.count = count;
    spec.place = CBApiPlaceAt();
    spec.at = ahead;
    spec.onVsSide = false;
    spec.grade = CBApiGradeCrew();
    let handle = CyberbaneAPI.RequestGroup(game, spec);
    if handle <= 0 {
      return -1;
    }
    CyberbaneAPI.SetGroupConvoyHostile(game, handle, convoy);
    MMLog.Info(s"\(NameToString(faction)) hit a nomad convoy.");
    return handle;
  }

  private func RunEvent(game: GameInstance, book: ref<MMJobBook>, now: Float) -> Void {
    if this.m_started {
      // Was V there for it, or kept away (EventEnded)?
      if now >= book.From() && book.PointCount() > 0 {
        this.m_vThere = this.m_vThere || Vector4.Distance(this.VPos(game), book.Point(0)) <= 150.0;
        this.m_heldAway = this.m_heldAway || MMStoryHolds(game);
      }
      return;   // its handler says how it ends (EventEnded)
    }
    // After a load Cyberbane's event is gone: until its hours are out it is asked for again, and again a little later when
    // Cyberbane has another event on just then.
    let kind = book.Kind();
    if now < book.Until() && book.PointCount() > 0 {
      if this.m_ticks < this.m_askTick {
        return;
      }
      let sender = MMAldecaldosSender();
      if kind == MMJobStar() {
        sender = MMNationSender(MMNationIndex(n"MetaCorp"));
        this.m_star.corp = book.Corp();
      }
      if kind == MMJobFields() {
        sender = MMNationSender(MMNationIndex(n"Thelas"));
      }
      let window = MaxF(book.Until() - MaxF(book.From(), now), MMConfig.EventWindowLeast());
      this.m_started = this.StartEv(game, MMEventOfJob(kind), n"", book.Point(0), MaxF(book.From() - now, 0.0), sender, window);
      if !this.m_started {
        this.m_askTick = this.m_ticks + MMConfig.EventAskAgainTicks();
      }
      return;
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
      this.Finish(game, book, MMEndLost());   // gone without a death MADMAX heard
    }
  }

  // Holding a wreck: V stays near it until the nation's truck comes. The raffen come for it a third of the way in.
  private func RunClaim(game: GameInstance, book: ref<MMJobBook>, now: Float) -> Void {
    if book.State() != MMJobAccepted() || book.PointCount() == 0 {
      return;
    }
    let at = book.Point(0);
    if !this.m_started {
      this.m_started = true;
      this.m_awayTicks = 0;
      this.m_scav = 0;
      this.m_pin = MMPin(game, n"CyberbaneMadmax-Pin-Claim", n"CyberbaneMadmax-PinWhy-Claim", at, 0.0);
    }
    if Vector4.Distance(this.VPos(game), at) > MMConfig.ClaimReach() {
      this.m_awayTicks += 1;
      if this.m_awayTicks >= MMConfig.ClaimAwayTicks() {
        this.Finish(game, book, this.Broke(book) ? MMEndBroken() : MMEndLost());
        return;
      }
    } else {
      this.m_awayTicks = 0;
    }
    if this.m_scav == 0 && now >= book.From() + MMConfig.ClaimSeconds() / 3.0 && this.WraithsOn() {
      let spec = new CBSpawnSpec();
      spec.faction = n"Wraiths";
      spec.records = MMWraithCrew();
      spec.count = MMConfig.ClaimScavengers();
      spec.place = CBApiPlaceAt();
      spec.at = new Vector4(at.X + 40.0, at.Y - 30.0, at.Z, 1.0);
      spec.onVsSide = false;
      spec.grade = CBApiGradeCrew();
      this.m_scav = CyberbaneAPI.RequestGroup(game, spec);
      if this.m_scav <= 0 {
        this.m_scav = -1;
      }
    }
    if now >= book.Until() {
      let scavLeft = this.m_scav > 0 ? CyberbaneAPI.GroupAlive(game, this.m_scav) : 0;
      if scavLeft == 0 {
        // The nation's truck takes its share; the rest is goods V can sell, the corporation buying it back cheap.
        if !MMGiveGoods(game, this.CorpFaction(book.Corp()), MMConfig.ClaimGoodsWorth()) {
          CyberbaneAPI.DropLoot(game, at, MMConfig.ClaimLootTier());
        }
        this.Finish(game, book, MMEndKept());
        return;
      }
      if now >= book.Until() + 1800.0 {
        this.Finish(game, book, MMEndFailed());
      }
    }
  }

  // The stranded family: found once V is close, then walking with V (a bodyguard on Cyberbane's level 5) until the storm
  // blows over or an hour has passed. Picked up before a load, they are gone with it: nobody's fault.
  private func RunStranded(game: GameInstance, book: ref<MMJobBook>, now: Float) -> Void {
    if book.State() != MMJobAccepted() || book.PointCount() == 0 {
      return;
    }
    let at = book.Point(0);
    if !this.m_started {
      if book.Engaged() {
        this.Finish(game, book, MMEndLost());
        return;
      }
      this.m_started = true;
      this.m_pin = MMPin(game, n"CyberbaneMadmax-Pin-Stranded", n"CyberbaneMadmax-PinWhy-Stranded", at, 0.0);
    }
    if this.m_person == 0 {
      if now > book.Until() {
        this.Finish(game, book, this.Broke(book) ? MMEndBroken() : MMEndLost());
        return;
      }
      if Vector4.Distance(this.VPos(game), at) <= MMConfig.StrandedReach() {
        this.m_person = MMRequestEscort(game, MMExodusPerson(false, RandRange(0, 2)), false);
        if this.m_person <= 0 {
          this.m_person = 0;   // Cyberbane couldn't send them yet: asked again on the next tick
          this.m_heldAway = true;   // V came for them: their hours running out now breaks no promise
          return;
        }
        book.SetEngaged();
        this.m_pickedAt = now;
        if this.m_pin > 0 {
          CyberbaneAPI.Unpin(game, this.m_pin);
          this.m_pin = 0;
        }
      }
      return;
    }
    let alive = CyberbaneAPI.GroupAlive(game, this.m_person);
    if alive > 0 {
      this.m_personSeen = true;
    } else {
      // Fallen once they were with V; or never placed at all, which is nobody's fault.
      if this.m_personSeen {
        this.Finish(game, book, MMEndFailed());
      } else {
        if now - this.m_pickedAt > MMConfig.StrandedNoShow() {
          this.Finish(game, book, MMEndLost());
        }
      }
      return;
    }
    // Left behind: they stopped following once V went too far.
    if !MMEscortActive(game, this.m_person) {
      this.Finish(game, book, MMEndFailed());
      return;
    }
    if !MMInSandstorm(game) || now - this.m_pickedAt >= MMConfig.StrandedHoldSeconds() {
      this.Finish(game, book, MMEndKept());
    }
  }

  // Convoy law: the raiders who hit a convoy V rode with are down. Each of V's kills the convoy's own people saw counts
  // as protecting the family; what nobody saw counts for nothing with the elders.
  public func ConvoyLaw(game: GameInstance, group: Int32) -> Void {
    let bodies: array<EntityID>;
    CyberbaneAPI.GroupBodies(game, group, bodies);
    let seen = MMWitnessedKills(game, bodies);
    if seen <= 0 {
      return;
    }
    let worth = MinF(Cast<Float>(seen) * MMConfig.ConvoyLawPerKill(), MMConfig.ConvoyLawMax());
    CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", worth, n"CyberbaneMadmax-History-ConvoyLaw");
    MMLog.Info(s"Convoy law: \(seen) of V's kills were seen by the convoy's people.");
  }

  public func NoteWraithKill() -> Void {
    this.m_wraithTick = this.m_ticks;
  }

  // A hunted raffen died. Cyberbane on API level 3 says when it was V (SlainByV); before that, V's kill is the one heard
  // within a tick or two of it. Anybody else's, and the job is over with nobody paid.
  public func NoteRival(game: GameInstance, rivalId: Int32, kind: CName) -> Void {
    let book = MMJobBook.Get(game);
    let slain = Equals(kind, n"Slain");
    let byV = Equals(kind, n"SlainByV");
    this.m_family.NoteRival(game, rivalId, kind);
    if byV && Equals(CyberbaneAPI.RivalFaction(game, rivalId), n"Wraiths") {
      let clan = MMClanBook.Get(game);
      if IsDefined(clan) {
        clan.AddRaffenEnded();
      }
    }
    if !IsDefined(book) || book.Kind() != MMJobHunt() || book.Rival() != rivalId || !(slain || byV) {
      return;
    }
    // Cyberbane on API level 3 says so when it was V's hand: no guessing then.
    if byV {
      this.m_slainWait = 0;
      this.Finish(game, book, book.State() == MMJobAccepted() ? MMEndKept() : MMEndLost());
      return;
    }
    if book.State() != MMJobAccepted() {
      this.Finish(game, book, MMEndLost());
      return;
    }
    if CyberbaneAPI.ApiLevel() >= 3 {
      this.m_slainWait = rivalId;   // SlainByV comes straight after when it was V
      return;
    }
    if this.m_ticks - this.m_wraithTick <= MMConfig.HuntCreditTicks() {
      this.Finish(game, book, MMEndKept());
      return;
    }
    this.HuntNotYou(game, book, rivalId);
  }

  // Somebody else got the raffen V was hunting: nobody is paid.
  private func HuntNotYou(game: GameInstance, book: ref<MMJobBook>, rivalId: Int32) -> Void {
    if this.S(game).texts {
      CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMTf(n"CyberbaneMadmax-Hunt-NotYou", [CyberbaneAPI.RivalName(game, rivalId)]));
    }
    this.Finish(game, book, MMEndLost());
  }

  // A handler's event is over. `placed` false: V never came. `done`: held, taken or brought back.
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
      this.Finish(game, book, this.EventWanted(game, kind) ? MMEndFailed() : MMEndLost());
      return;
    }
    // Never came is V's doing only when V could have: not with V waiting at the place, the story holding V elsewhere, or the
    // job switched off.
    let broke = this.Broke(book) && !this.m_vThere && this.EventWanted(game, kind);
    this.Finish(game, book, broke ? MMEndBroken() : MMEndLost());
  }

  // V gave a word for it and the story did not keep V from it.
  private func Broke(book: ref<MMJobBook>) -> Bool {
    return book.Promised() && !this.m_heldAway;
  }

  // The player has this kind of event on.
  private func EventWanted(game: GameInstance, kind: Int32) -> Bool {
    let s = this.S(game);
    if !s.enabled || !s.jobs || !CyberbaneAPI.IsEnabled() {
      return false;
    }
    if kind == MMJobCamp() { return s.jobCamps; }
    if kind == MMJobStar() { return s.jobStars; }
    if kind == MMJobRansom() { return s.ransoms; }
    if kind == MMJobFields() { return s.jobFields; }
    return true;
  }

  // ---- How it ends: the Nomad Code --------------------------------------------------------------------------

  private func Finish(game: GameInstance, book: ref<MMJobBook>, end: Int32) -> Void {
    let kind = book.Kind();
    let offerer = book.Offerer();
    if book.State() == MMJobOffered() {
      MMSettleJobAsk(game, kind, offerer, book.Serial());
    }
    let faction = MMOffererFaction(offerer);
    let nation = MMOffererNation(offerer);
    let code = MMCodeBook.Get(game);
    let s = this.S(game);
    let sender = MMOffererSender(offerer);
    let promised = book.Promised();
    this.m_vThere = false;
    this.m_heldAway = false;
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
        CyberbaneAPI.SendAside(game, sender, this.EndLine(kind, end, offerer));
      }
      this.BakkerKept(game);
    }
    if end == MMEndFailed() {
      if promised && IsDefined(code) {
        code.AddFailed();
      }
      if promised && IsNameValid(faction) {
        CyberbaneAPI.AdjustStanding(game, faction, MMConfig.JobFailed(), n"CyberbaneMadmax-History-JobFailed");
      }
      if s.texts {
        CyberbaneAPI.SendAside(game, sender, this.EndLine(kind, end, offerer));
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
        CyberbaneAPI.SendAside(game, sender, this.EndLine(kind, end, offerer));
      }
    }
    MMLog.Info(s"Job \(book.Serial()) (kind \(kind)) ended: \(end), promised \(promised).");
    this.ReleaseWorld(game);
    let gap = end == MMEndDeclined() ? MMConfig.JobDeclinedGap() : MMConfig.JobGapSeconds();
    book.SetNextAt(MMRoadNow(game) + gap / MaxF(s.jobOften, 0.25));
    book.End();
  }

  private func KeptExtras(game: GameInstance, book: ref<MMJobBook>, nation: Int32) -> Void {
    let kind = book.Kind();
    let code = MMCodeBook.Get(game);
    if kind == MMJobConvoy() && nation >= 0 && IsDefined(code) && this.S(game).share {
      code.AddOwed(nation, RoundF(Cast<Float>(MMCorpCargoValue(book.Corp())) * MMConfig.ShareFraction()), MMRoadNow(game));
    }
    if kind == MMJobCamp() {
      this.m_fire.CampHeld(game, book.Point(0));
      this.AllNations(game, MMConfig.CampHeldNations());
      CyberbaneAPI.DropLoot(game, book.Point(0), 2);   // something from the camp's stores
    }
    if kind == MMJobStranded() {
      MMReward(game, MMConfig.StrandedPay());
    }
    if MMJobIsHaul(kind) {
      MMReward(game, this.HaulPayOf(kind));
      CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", 2.0, n"");   // the drivers were Aldecaldos
    }
    if kind == MMJobBorder() {
      MMEmit(game, n"Madmax/BorderRun", n"Militech", 1);
      MMHeadline(game, n"CyberbaneMadmax-Headline-Border", n"Jodes");
    }
    if kind == MMJobFields() {
      this.FieldsBroken(game, book);
    }
    if kind == MMJobHunt() {
      let id = book.Rival();
      let bounty = RoundF(Cast<Float>(MMConfig.HuntBountyBase() + MMConfig.HuntBountyPerRank() * CyberbaneAPI.RivalRank(game, id))
                          * MMCrimeBountyMult(MMCrimeOf(id)));
      MMReward(game, bounty);
      this.AllNations(game, MMConfig.HuntKeptNations());
    }
    let bidder = book.Bidder() - 1;
    if bidder >= 0 && bidder < MMNationCount() {
      let cool = MinF(MMConfig.BidderCool(), MaxF(CyberbaneAPI.GetStanding(game, MMNationAt(bidder)), 0.0));
      if cool > 0.0 {
        CyberbaneAPI.AdjustStanding(game, MMNationAt(bidder), -cool, n"CyberbaneMadmax-History-PassedOver");
      }
    }
  }

  private func HaulPayOf(kind: Int32) -> Int32 {
    if kind == MMJobStranded() { return MMConfig.StrandedPay(); }
    if kind == MMJobStorm() { return MMConfig.StormRunPay(); }
    if kind == MMJobBorder() { return MMConfig.BorderRunPay(); }
    if kind == MMJobExodus() { return MMConfig.ExodusPay(); }
    return MMConfig.HaulPay();
  }

  // Biotechnica's field crew broken up: the crew's stores on the ground, Biotechnica cools once somebody registered it,
  // Petrochem warms the same way, and the Corpo Expansion hears how big a job it was, in tens of acres.
  private func FieldsBroken(game: GameInstance, book: ref<MMJobBook>) -> Void {
    CyberbaneAPI.DropLoot(game, book.Point(0), MMConfig.FieldsLootTier());
    if this.Registered(n"Biotechnica") {
      CyberbaneAPI.AdjustStanding(game, n"Biotechnica", MMConfig.FieldsStanding(), n"CyberbaneMadmax-History-Fields");
    }
    if this.Registered(n"Petrochem") {
      CyberbaneAPI.AdjustStanding(game, n"Petrochem", MMConfig.FieldsPetrochem(), n"CyberbaneMadmax-History-FieldsPetrochem");
    }
    MMEmit(game, n"Madmax/FieldsBurned", n"Biotechnica", RandRange(3, 9));
    MMHeadline(game, n"CyberbaneMadmax-Headline-Fields", n"Thelas");
  }

  private func AllNations(game: GameInstance, delta: Float) -> Void {
    let i = 0;
    while i < MMNationCount() {
      CyberbaneAPI.AdjustStanding(game, MMNationAt(i), delta, n"");
      i += 1;
    }
  }

  // A broken promise reaches every nation but the one it was made to, which was charged in full.
  private func WordReachesNations(game: GameInstance, except: Int32, delta: Float) -> Void {
    let i = 0;
    while i < MMNationCount() {
      if i != except {
        CyberbaneAPI.AdjustStanding(game, MMNationAt(i), delta, n"");
      }
      i += 1;
    }
  }

  // The client's own word once it is over. Work nobody put a name to is Icarus's, and he closes it himself.
  private func EndLine(kind: Int32, end: Int32, offerer: Int32) -> String {
    if offerer == MMOffererRelay() {
      if end == MMEndKept() { return MMT(n"CyberbaneMadmax-Icarus-EndKept"); }
      if end == MMEndFailed() { return MMT(n"CyberbaneMadmax-Icarus-EndFailed"); }
      return MMT(n"CyberbaneMadmax-Icarus-EndBroken");
    }
    if end == MMEndKept() {
      if kind == MMJobConvoy() { return MMT(n"CyberbaneMadmax-End-ConvoyKept"); }
      if kind == MMJobCamp() { return MMT(n"CyberbaneMadmax-End-CampKept"); }
      if kind == MMJobStar() { return MMT(n"CyberbaneMadmax-End-StarKept"); }
      if kind == MMJobBorder() { return MMT(n"CyberbaneMadmax-End-BorderKept"); }
      if kind == MMJobStranded() { return MMT(n"CyberbaneMadmax-End-StrandedKept"); }
      if kind == MMJobExodus() { return MMT(n"CyberbaneMadmax-End-ExodusKept"); }
      if kind == MMJobFields() { return MMT(n"CyberbaneMadmax-End-FieldsKept"); }
      if MMJobIsHaul(kind) { return MMT(n"CyberbaneMadmax-End-HaulKept"); }
      if kind == MMJobClaim() { return MMT(n"CyberbaneMadmax-End-ClaimKept"); }
      if kind == MMJobRansom() { return MMT(n"CyberbaneMadmax-End-RansomKept"); }
      return MMT(n"CyberbaneMadmax-End-HuntKept");
    }
    if end == MMEndFailed() {
      if kind == MMJobCamp() { return MMT(n"CyberbaneMadmax-End-CampFailed"); }
      if kind == MMJobRansom() { return MMT(n"CyberbaneMadmax-End-RansomFailed"); }
      return MMT(n"CyberbaneMadmax-End-Failed");
    }
    if kind == MMJobCamp() { return MMT(n"CyberbaneMadmax-End-CampBroken"); }
    return MMT(n"CyberbaneMadmax-End-Broken");
  }

  // Anything of the job still in the world, the safe way, and the pin. A convoy that has ended is left to Cyberbane,
  // which takes it off the road once V is away, so a truck V just stopped doesn't vanish the moment V looks away.
  private func ReleaseWorld(game: GameInstance) -> Void {
    if this.m_convoy > 0 && CyberbaneAPI.ConvoyOutcome(game, this.m_convoy) == CBConvoyOutcomeRunning() {
      CyberbaneAPI.ReleaseConvoy(game, this.m_convoy);
    }
    if this.m_ambush > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_ambush);
    }
    if this.m_scav > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_scav);
    }
    if this.m_person > 0 {
      MMReleaseEscort(game, this.m_person);
    }
    this.m_person = 0;
    this.m_personSeen = false;
    this.m_pickedAt = 0.0;
    this.m_ambushSeen = false;
    this.m_lawDone = false;
    if this.m_pin > 0 {
      CyberbaneAPI.Unpin(game, this.m_pin);
    }
    this.m_convoy = 0;
    this.m_ambush = 0;
    this.m_scav = 0;
    this.m_pin = 0;
    this.m_started = false;
    this.m_onRoad = false;
    this.m_lateWaits = 0;
    this.m_askTick = 0;
    this.m_nearTicks = 0;
    this.m_awayTicks = 0;
  }

  // ---- Loot from a broken convoy ----------------------------------------------------------------------------

  private func QueueLoot(at: Vector4, tier: Int32) -> Void {
    this.m_lootAt = at;
    this.m_lootTier = tier;
    this.m_lootTries = MMConfig.LootRetryTicks();
  }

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

  // ---- The black box ------------------------------------------------------------------------------------------

  private func AskBox(game: GameInstance, corp: Int32) -> Void {
    let options: array<String>;
    ArrayPush(options, MMT(n"CyberbaneMadmax-Box-Meta"));
    ArrayPush(options, MMT(n"CyberbaneMadmax-Box-Aldecaldos"));
    ArrayPush(options, MMTf(n"CyberbaneMadmax-Box-Corp", [MMT(MMCorpNameKey(corp))]));
    this.m_boxCorp = corp;
    this.m_boxOpen = CyberbaneAPI.AskPriced(game, MMNationSender(MMNationIndex(n"MetaCorp")),
                                            MMT(n"CyberbaneMadmax-Box-Ask"), options, 0, MMTokenBox(), this.m_answers);
    let clanAsk = MMClanBook.Get(game);
    if this.m_boxOpen && IsDefined(clanAsk) {
      clanAsk.NoteAsk(MMTokenBox(), corp + 1);
    }
  }

  private func BoxAnswered(game: GameInstance, choice: Int32) -> Void {
    if !this.m_boxOpen {
      return;
    }
    this.m_boxOpen = false;
    let clanDone = MMClanBook.Get(game);
    if IsDefined(clanDone) {
      clanDone.TakeAsk(MMTokenBox());
    }
    let meta = n"MetaCorp";
    // Madmax/BlackBox: 1 sold to a rival (MetaCorp), 2 back to the corporation, 3 to the clans.
    let corpId = MMCorpSignalId(this.m_boxCorp);
    if choice == 0 {
      // Only a box of the corporation V settled with is worth less to them.
      let cold = this.m_boxCold && this.m_coldCorp == this.m_boxCorp;
      let gain = cold ? MMConfig.BoxChosen() * MMConfig.BoxColdShare() : MMConfig.BoxChosen();
      if this.BoardRung(MMCorpSignalId(this.m_boxCorp)) >= MMConfig.BoardRung() {
        gain *= MMConfig.BoxBoardShare();
      }
      if cold {
        this.m_boxCold = false;
      }
      CyberbaneAPI.AdjustStanding(game, meta, gain, n"CyberbaneMadmax-History-BoxMeta");
      MMEmit(game, n"Madmax/BlackBox", corpId, 1);
      return;
    }
    MMEmit(game, n"Madmax/BlackBox", corpId, choice == 1 ? 3 : 2);
    // Passing MetaCorp over cools them, never below neutral.
    let cool = MinF(-MMConfig.BoxPassedOver(), MaxF(CyberbaneAPI.GetStanding(game, meta), 0.0));
    if choice == 1 {
      CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", MMConfig.BoxChosen(), n"CyberbaneMadmax-History-BoxAldecaldos");
    } else {
      let corp = this.CorpFaction(this.m_boxCorp);
      if IsNameValid(corp) {
        CyberbaneAPI.AdjustStanding(game, corp, MMConfig.BoxChosen(), n"CyberbaneMadmax-History-BoxCorp");
      }
    }
    if cool > 0.0 {
      CyberbaneAPI.AdjustStanding(game, meta, -cool, n"");
    }
  }

  // ---- The Share --------------------------------------------------------------------------------------------

  // Ask a nation's Share once in a while, and count it a broken promise once when it goes unpaid too long.
  private func SharesTick(game: GameInstance, book: ref<MMJobBook>) -> Void {
    let code = MMCodeBook.Get(game);
    if !IsDefined(code) {
      return;
    }
    let now = MMRoadNow(game);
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
        let sys = MMSystem.Get(game);
        if !busy && (code.AskedAt(i) <= 0.0 || now - code.AskedAt(i) > MMConfig.ShareAskGap()) && IsDefined(sys)
           && sys.MayOffer(game) {
          code.SetAskedAt(i, now);
          sys.NoteOffer(game);
          let options: array<String>;
          ArrayPush(options, MMT(n"CyberbaneMadmax-Share-Pay"));
          ArrayPush(options, MMT(n"CyberbaneMadmax-Share-Later"));
          if CyberbaneAPI.AskPriced(game, MMNationSender(i), MMTf(n"CyberbaneMadmax-Share-Ask", [IntToString(owed)]),
                                    options, owed, MMTokenShare() + i, this.m_answers) {
            let clan = MMClanBook.Get(game);
            if IsDefined(clan) {
              clan.NoteAsk(MMTokenShare() + i, owed);
            }
          }
        }
      }
      i += 1;
    }
  }

  // True when the price paid went to a share still owed.
  // `price`: what the question asked and V paid, taken off the asks once already (OnAnswer). Taken again here it read 0,
  // and paying one convoy's share cleared every share owed since.
  private func ShareAnswered(game: GameInstance, nation: Int32, choice: Int32, paid: Bool, price: Int32) -> Bool {
    let code = MMCodeBook.Get(game);
    if !IsDefined(code) || nation < 0 || nation >= MMNationCount() || choice != 0 || !paid || code.Owed(nation) <= 0 {
      return false;
    }
    // What the question asked for: a second convoy's share since then is still owed.
    let owed = code.Owed(nation);
    this.SharePaid(game, code, nation);
    if price > 0 && owed > price {
      code.AddOwed(nation, owed - price, MMRoadNow(game));
    }
    return true;
  }

  private func SharePaid(game: GameInstance, code: ref<MMCodeBook>, nation: Int32) -> Void {
    code.Pay(nation);
    CyberbaneAPI.AdjustStanding(game, MMNationAt(nation), MMConfig.SharePaid(), n"CyberbaneMadmax-History-SharePaid");
    if this.S(game).texts {
      CyberbaneAPI.SendAside(game, MMNationSender(nation), MMT(n"CyberbaneMadmax-Share-Thanks"));
    }
  }

  // From the Hub: every Share at once, if V has the eddies.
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
      CyberbaneAPI.SendAside(game, MMRelaySender(), MMTf(n"CyberbaneMadmax-Share-Short", [IntToString(total)]));
      return;
    }
    let i = 0;
    while i < MMNationCount() {
      if code.Owed(i) > 0 {
        this.SharePaid(game, code, i);
        MMSettleAsk(game, MMNationSender(i), MMTokenShare() + i);
      }
      i += 1;
    }
  }

  // ---- A Nomad V's old clan -----------------------------------------------------------------------------

  // The second word comes after V's first kept job, the third once a nation trusts V. Only for a Nomad, whose thread
  // began with the head start.
  private func BakkerKept(game: GameInstance) -> Void {
    let clan = MMClanBook.Get(game);
    if IsDefined(clan) && clan.BakkerStep() == 1 && this.S(game).texts
       && CyberbaneAPI.SendAside(game, MMBakkerSender(), MMT(n"CyberbaneMadmax-Bakker-1")) {
      clan.SetBakkerStep(2);
    }
  }

  private func BakkerTick(game: GameInstance) -> Void {
    let clan = MMClanBook.Get(game);
    if IsDefined(clan) && clan.BakkerStep() == 2 && this.S(game).texts && this.NationAtLeast(game, MMBandTrusted()) >= 0
       && CyberbaneAPI.SendAside(game, MMBakkerSender(), MMT(n"CyberbaneMadmax-Bakker-2")) {
      clan.SetBakkerStep(3);
    }
  }

  // ---- The Road's card on the Hub's Gangs page ------------------------------------------------------------------

  private func MakeCard(game: GameInstance) -> Void {
    if !IsDefined(this.m_card) {
      this.m_card = new CBHubCardSpec();
      this.m_card.id = n"MMRoad";
      this.m_card.titleKey = n"CyberbaneMadmax-Hub-RoadTitle";
      MMCardOrder(this.m_card, MMConfig.CardOrderRoad());
    }
    let book = MMJobBook.Get(game);
    if IsDefined(book) {
      this.RefreshCard(game, book);
    }
    CyberbaneAPI.RegisterGangsRow(game, this.m_card, this.m_actions);
  }

  // The Hub reads the card each time it draws. With the Nomad Relay site on computers' browsers, the card keeps only the
  // job and the Share; the rest is on the site's Road page.
  private func RefreshCard(game: GameInstance, book: ref<MMJobBook>) -> Void {
    this.FillRoad(game, book, !MMSiteOn(game));
  }

  public func RoadPage(game: GameInstance) -> ref<MMPage> {
    let book = MMJobBook.Get(game);
    if !IsDefined(book) || !IsDefined(this.m_card) {
      return null;
    }
    this.FillRoad(game, book, true);
    let p = new MMPage();
    p.title = MMT(this.m_card.titleKey);
    p.subtitle = this.m_card.subtitle;
    p.lines = this.m_card.lines;
    p.actions = this.m_card.actions;
    let corp = this.JobCorp(book);
    if IsNameValid(corp) {
      ArrayPush(p.links, MMTf(n"CyberbaneMadmax-Site-PartnerLink", [MMCorpLabel(corp)]));
      ArrayPush(p.linkTo, MMPartnerNetAddress(corp));
    }
    this.RefreshCard(game, book);   // the Hub's own card back as the Hub shows it
    return p;
  }

  // The corporation the job on the road is against, n"" for none.
  private func JobCorp(book: ref<MMJobBook>) -> CName {
    let kind = book.Kind();
    if kind == MMJobConvoy() || kind == MMJobStar() || kind == MMJobBorder() || kind == MMJobFields() {
      return MMCorpSignalId(book.Corp());
    }
    return n"";
  }

  public func SiteAction(game: GameInstance, action: Int32) -> Void {
    if action == 0 {
      this.PayShares(game);
    }
  }

  private func FillRoad(game: GameInstance, book: ref<MMJobBook>, full: Bool) -> Void {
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
      let who = MMT(MMOffererNameKey(book.Offerer()));
      let state = book.State() == MMJobOffered() ? MMT(n"CyberbaneMadmax-Hub-Asked")
                : (book.Promised() ? MMT(n"CyberbaneMadmax-Hub-Promised") : MMT(n"CyberbaneMadmax-Hub-Unpromised"));
      this.m_card.subtitle = MMTf(n"CyberbaneMadmax-Hub-RoadJob", [MMT(MMJobNameKey(kind)), who]);
      this.m_card.colour = book.Promised() ? CBHubCardAmber() : CBHubCardCyan();
      ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-JobLine", [MMT(MMJobNameKey(kind)), who, state]));
      if kind != MMJobHunt() && kind != MMJobClaim() && kind != MMJobStranded() && book.From() > 0.0 {
        ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-JobWhen", [CyberbaneAPI.ClockWord(book.From())]));
      }
      if kind == MMJobHunt() {
        ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-HuntLine", [CyberbaneAPI.RivalName(game, book.Rival()), MMT(MMCrimeKey(MMCrimeOf(book.Rival())))]));
      }
    }
    if full {
      ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-DoneLine", [IntToString(book.Done(MMJobConvoy())), IntToString(book.Done(MMJobCamp())),
                                                            IntToString(book.Done(MMJobStar())),
                                                            IntToString(book.Done(MMJobHaul()) + book.Done(MMJobStorm())
                                                                        + book.Done(MMJobBorder()) + book.Done(MMJobExodus())),
                                                            IntToString(book.Done(MMJobHunt())), IntToString(book.Done(MMJobClaim())),
                                                            IntToString(book.Done(MMJobRansom()) + book.Done(MMJobStranded())),
                                                            IntToString(book.Done(MMJobFields()))]));
    }
    let actions: array<String>;
    if owed > 0 {
      ArrayPush(lines, MMTf(n"CyberbaneMadmax-Hub-OwedLine", [IntToString(owed)]));
      ArrayPush(actions, MMTf(n"CyberbaneMadmax-Hub-PayShare", [IntToString(owed)]));
    }
    if !full {
      ArrayPush(lines, MMT(n"CyberbaneMadmax-Hub-SiteHint"));
    }
    this.m_card.lines = lines;
    this.m_card.actions = actions;
    let done = 0;
    let k = 1;
    while k < MMJobKinds() {
      done += book.Done(k);
      k += 1;
    }
    this.m_card.pips = Clamp(done, 0, 5);
  }

  // ---- What the Corpo Expansion says (API level 3) ------------------------------------------------------------

  public func NoteSignal(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
    if StrBeginsWith(NameToString(name), "Cyberbane/") {
      this.m_family.NoteSignal(game, name, faction, value);
      return;
    }
    let corp = MMCorpOfSignal(faction);
    if Equals(name, n"Corpo/Meeting") {
      this.m_corpoMeeting = value == 1;
      MMLog.Info(this.m_corpoMeeting ? "The Corpo Expansion's meeting is on: the road stands aside." : "The Corpo Expansion's meeting is over.");
      return;
    }
    if Equals(name, n"Corpo/Exodus") && value == 1 {
      this.m_exodusCorp = faction;
      MMKeepExodus(game, faction);
      MMLog.Info(s"The Corpo Expansion has somebody who needs out of the city (\(NameToString(faction))).");
      return;
    }
    if Equals(name, n"Corpo/Board") && IsNameValid(faction) {
      let k = ArrayFindFirst(this.m_boardCorp, faction);
      if k < 0 {
        ArrayPush(this.m_boardCorp, faction);
        ArrayPush(this.m_boardRung, value);
      } else {
        this.m_boardRung[k] = value;
      }
      this.m_boardKnown = true;
      return;
    }
    // Only the four corporations with freight on the road have a convoy to make heavier.
    if Equals(name, n"Corpo/Tier") && corp >= 0 {
      while ArraySize(this.m_corpoTier) < 4 {
        ArrayPush(this.m_corpoTier, 0);
      }
      this.m_corpoTier[corp] = value;
      return;
    }
    if !IsNameValid(faction) {
      return;
    }
    // Any of the Corpo Expansion's corporations, Petrochem among them.
    if Equals(name, n"Corpo/Internship") {
      let was = this.AnyInternship();
      if value == 1 && !ArrayContains(this.m_internWith, faction) {
        ArrayPush(this.m_internWith, faction);
      }
      if value != 1 {
        ArrayRemove(this.m_internWith, faction);
      }
      this.m_internKnown = true;
      let clan = MMClanBook.Get(game);
      // Told once, when it starts: a session's first word about a program already running is not news.
      if !was && this.AnyInternship() && this.S(game).texts && IsDefined(clan)
         && clan.ColdMask() != MMAllNationsMask() {
        CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMT(n"CyberbaneMadmax-Corpo-ColdShoulder"));
      }
      this.ColdTick(game);
      return;
    }
    if Equals(name, n"Corpo/Settled") {
      // Only these two ever have an AV down out here.
      if corp != MMCorpMilitech() && corp != MMCorpArasaka() {
        return;
      }
      this.m_boxCold = true;
      this.m_coldCorp = corp;
      let corpName = corp >= 0 ? MMT(MMCorpNameKey(corp)) : CyberbaneAPI.FactionName(faction);
      if this.S(game).texts && StrLen(corpName) > 0 {
        CyberbaneAPI.SendAside(game, MMNationSender(MMNationIndex(n"MetaCorp")), MMTf(n"CyberbaneMadmax-Corpo-Settled", [corpName]));
      }
      return;
    }
  }

  public func CorpoMeeting() -> Bool {
    return this.m_corpoMeeting;
  }

  public func WorldBusy() -> Bool {
    return this.m_started;
  }

  // A job's people are, or will be, about this spot.
  public func WorldBusyNear(game: GameInstance, at: Vector4) -> Bool {
    let book = MMJobBook.Get(game);
    return this.m_started && IsDefined(book) && book.PointCount() > 0 && Vector4.Distance(book.Point(0), at) <= 200.0;
  }

  public func Family() -> ref<MMFamilyBase> {
    return this.m_family;
  }

  public func AnswerListener() -> ref<MMAnswers> {
    return this.m_answers;
  }

  private func BoardRung(corp: CName) -> Int32 {
    let k = ArrayFindFirst(this.m_boardCorp, corp);
    return k >= 0 && k < ArraySize(this.m_boardRung) ? this.m_boardRung[k] : 0;
  }

  private func AnyInternship() -> Bool {
    let with = this.m_internWith;
    return ArraySize(with) > 0;
  }

  private func CorpoTier(corp: Int32) -> Int32 {
    return corp >= 0 && corp < ArraySize(this.m_corpoTier) ? this.m_corpoTier[corp] : 0;
  }

  // ---- The cold shoulder, while V works for a corporation ------------------------------------------------------

  // Which nations keep V at arm's length, a bit each: all of them while any Internship runs, and the one that hates a
  // corporation most while V sits on that corporation's board.
  private func ColdWanted(game: GameInstance) -> Int32 {
    if !this.S(game).nations {
      return 0;
    }
    if this.AnyInternship() {
      return MMAllNationsMask();
    }
    let mask = 0;
    let i = 0;
    while i < MMNationCount() {
      if this.BoardRung(MMNationHates(i)) >= MMConfig.BoardRung() {
        mask += MMNationBit(i);
      }
      i += 1;
    }
    return mask;
  }

  // Each cold nation acts a band colder, without V's earned standing moving. A layer lasts a day and is renewed while the
  // reason holds, so one nobody renews runs out on its own; and it comes off as soon as the reason ends, after a load as
  // well, since its handles are kept. Nothing changes until the Corpo Expansion has spoken this session and had a minute
  // to say everything it says once a session.
  private func ColdTick(game: GameInstance) -> Void {
    let clan = MMClanBook.Get(game);
    if !IsDefined(clan) || !(this.m_internKnown || this.m_boardKnown) || this.m_ticks < 30 {
      return;
    }
    let held = clan.ColdLayers();
    let had = clan.ColdMask();
    let want = this.ColdWanted(game);
    let now = MMGameSeconds(game);
    if want == 0 {
      if had != 0 || clan.ColdUntil() > 0.0 {
        for h in held {
          MMRemoveLayer(game, h);
        }
        clan.ClearCold();
        MMLog.Info("The cold shoulder is over.");
      }
      return;
    }
    if want == had && ArraySize(held) > 0
       && now < clan.ColdUntil() - (MMConfig.ColdShoulderSeconds() - MMConfig.ColdShoulderRenew()) {
      return;
    }
    for h in held {
      MMRemoveLayer(game, h);
    }
    let until = now + MMConfig.ColdShoulderSeconds();
    let handles: array<Int32>;
    let texts = this.S(game).texts;
    let i = 0;
    while i < MMNationCount() {
      let bit = MMNationBit(i);
      if MMMaskHas(want, bit) {
        let h = MMAddLayer(game, MMNationAt(i), MMConfig.ColdShoulderDelta(), until, n"CyberbaneMadmax-History-ColdShoulder");
        if h > 0 {
          ArrayPush(handles, h);
        }
        // A board seat is said by the nation it offends, once; an Internship by the camp, when it starts.
        if h > 0 && !MMMaskHas(had, bit) && !this.AnyInternship() && texts {
          CyberbaneAPI.SendAside(game, MMNationSender(i), MMTf(n"CyberbaneMadmax-Corpo-BoardCold", [MMCorpLabel(MMNationHates(i))]));
        }
      }
      i += 1;
    }
    clan.SetCold(handles, until, want);
  }

  // ---- Kin of the Aldecaldos ---------------------------------------------------------------------------------

  // At Family with the Aldecaldos they name V kin, once a playthrough. The Corpo Expansion hears it once a session, and
  // where Cyberbane can take one of the family into V's crew, the camp asks whether V wants one of theirs along.
  private func KinTick(game: GameInstance, s: ref<MMSettings>) -> Void {
    let clan = MMClanBook.Get(game);
    if !IsDefined(clan) || !CyberbaneAPI.FactionOn(n"Aldecaldos") {
      return;
    }
    if !clan.Kin() {
      // By what V earned: a stance set by hand under Cyberbane's How gangs and corps see you makes nobody kin for good.
      if MMEarnedStanding(game, n"Aldecaldos", CyberbaneAPI.GetStanding(game, n"Aldecaldos")) < MMConfig.KinStanding() {
        return;
      }
      clan.SetKin();
      if s.texts {
        CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMT(n"CyberbaneMadmax-Kin-Named"));
      }
      MMLog.Info("The Aldecaldos named V kin.");
    }
    if !this.m_kinSaid {
      this.m_kinSaid = true;
      MMEmit(game, n"Madmax/Adopted", n"Aldecaldos", 1);
    }
    // Asked and still open when V loaded: the question went with the session, and is put again.
    if clan.KinOffered() && !this.m_kinAsked {
      MMKinQuestionGone(game);
    }
    if clan.KinOffered() {
      return;
    }
    // One question to a thread: never over a ransom or a blood price they are waiting to hear back on.
    if clan.BloodOpen() || MMCampJobAsking(game) {
      return;
    }
    let record = MMKinRecord(RandRange(0, 2));
    if StrLen(MMCrewJoinBlocked(game, record)) > 0 {
      return;   // no room in V's crew, or Cyberbane can't take one in: asked again later
    }
    let sys = MMSystem.Get(game);
    if !IsDefined(sys) || !sys.MayOffer(game) {
      return;
    }
    let options: array<String>;
    ArrayPush(options, MMT(n"CyberbaneMadmax-Answer-KinYes"));
    ArrayPush(options, MMT(n"CyberbaneMadmax-Answer-KinNo"));
    if CyberbaneAPI.AskPriced(game, MMAldecaldosSender(), MMT(n"CyberbaneMadmax-Kin-Ask"), options, 0, MMTokenKin(), this.m_answers) {
      clan.SetKinOffered();
      clan.NoteAsk(MMTokenKin(), 1);
      this.m_kinAsked = true;
      sys.NoteOffer(game);
    }
  }

  private func KinAnswered(game: GameInstance, choice: Int32) -> Void {
    let clanKin = MMClanBook.Get(game);
    if IsDefined(clanKin) {
      clanKin.TakeAsk(MMTokenKin());
    }
    if choice != 0 {
      return;
    }
    let roll = RandRange(0, 2);
    let record = MMKinRecord(roll);
    let names: array<CName>;
    if roll == 0 {
      ArrayPush(names, n"CyberbaneMadmax-Kin-NameA");
      ArrayPush(names, n"CyberbaneMadmax-Kin-NameB");
      ArrayPush(names, n"CyberbaneMadmax-Kin-NameC");
    } else {
      ArrayPush(names, n"CyberbaneMadmax-Kin-NameD");
      ArrayPush(names, n"CyberbaneMadmax-Kin-NameE");
      ArrayPush(names, n"CyberbaneMadmax-Kin-NameF");
    }
    let name = MMPick(names);
    let id = MMJoinCrew(game, record, name, MMConfig.KinLoyalty());
    if id <= 0 {
      let clan = MMClanBook.Get(game);
      if IsDefined(clan) {
        clan.ClearKinOffered();   // asked again once there is room
      }
    } else {
      this.m_family.KinJoined(game, id);
    }
    if this.S(game).texts {
      CyberbaneAPI.SendAside(game, MMAldecaldosSender(), id > 0 ? MMTf(n"CyberbaneMadmax-Kin-Joined", [name])
                                                                 : MMT(n"CyberbaneMadmax-Kin-NoRoom"));
    }
    MMLog.Info(s"One of the Aldecaldos asked to join V's crew: \(id > 0 ? "joined" : "no room").");
  }

  // V broke a corporation's convoy: the Corpo Expansion hears the cargo's worth (never the crew, whose deaths it already
  // counts through Cyberbane), and a Biotechnica convoy, whose hired guards count for nobody, costs V with Biotechnica
  // once that corporation is registered.
  private func ConvoyBrokenWord(game: GameInstance, corp: Int32) -> Void {
    MMEmit(game, n"Madmax/ConvoyBroken", MMCorpSignalId(corp), MMCorpCargoValue(corp));
    if corp == MMCorpBiotechnica() && IsNameValid(this.CorpFaction(corp)) {
      CyberbaneAPI.AdjustStanding(game, n"Biotechnica", MMConfig.BiotechConvoyStanding(), n"CyberbaneMadmax-History-BiotechConvoy");
    }
  }

  private func Why(game: GameInstance, why: String) -> Void {
    let now = MMRoadNow(game);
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
