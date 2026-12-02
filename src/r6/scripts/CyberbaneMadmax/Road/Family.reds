module CyberbaneMadmax

// The family and the long road. Kin in V's crew drive the nations' own cars, run errands for the clans and are mourned at
// a pyre when they fall; corporations try to buy them away. Raffen warlords hold tolls on the road as Rivals in
// strongholds, and with the road free the Badlands are the nations'. All of it is Cyberbane's level 6: MADMAX decides,
// Cyberbane does.

public func MMTokenCrewJob() -> Int32 = 907000

@if(ModuleExists("Cyberbane.Api6"))
public class MMFamily extends MMFamilyBase {
  private let m_ticks: Int32;
  // Whether the road was told this session that the Badlands are the nations' (Cyberbane keeps it for a session).
  private let m_heldSaid: Bool;
  // Looks at a hold that ended before its week was out, while the word of who cleared it is on its way.
  private let m_holdGone: Int32;

  private func S(game: GameInstance) -> ref<MMSettings> {
    let sys = MMSystem.Get(game);
    return IsDefined(sys) ? sys.Settings() : new MMSettings();
  }

  private func InBadlands(game: GameInstance) -> Bool {
    return Equals(CyberbaneAPI.CurrentDistrict(game), n"Badlands");
  }

  public func Start(game: GameInstance) -> Void {
    this.m_heldSaid = false;
    this.CrewCars(game);
    this.HeldTick(game);
  }

  public func Stop(game: GameInstance) -> Void {
  }

  public func Tick(game: GameInstance) -> Void {
    this.m_ticks += 1;
    let s = this.S(game);
    let book = MMFamilyBook.Get(game);
    if !IsDefined(book) || !s.enabled || !CyberbaneAPI.IsEnabled() {
      return;
    }
    // While the story has the stage nothing new starts: no warlord, no question, no offer. A pyre's time still runs on
    // the road clock, which stands still too.
    if MMStoryHolds(game) {
      return;
    }
    if this.m_ticks % 15 == 4 {
      this.PyreTick(game, book);
      this.WarlordTick(game, book, s);
    }
    if this.m_ticks % 30 == 19 {
      this.AskTick(game, book, s);
      this.HeadhuntTick(game, book, s);
    }
    if this.m_ticks % 150 == 60 {
      this.CrewCars(game);
    }
  }

  // ---- Kin drive their own cars ------------------------------------------------------------------------------

  // Every Aldecaldo in V's crew leads in the nation's own car, a Wraith turned kin in a raffen Colby. Cyberbane keeps it
  // with the member. Each is given theirs once, however they joined, so a car chosen for them later stays theirs.
  private func CrewCars(game: GameInstance) -> Void {
    if !this.S(game).crewKin || !CyberbaneAPI.CrewOn() {
      return;
    }
    let ids = CyberbaneAPI.CrewMemberIds(game);
    for id in ids {
      this.GiveCar(game, id);
    }
  }

  private func GiveCar(game: GameInstance, member: Int32) -> Void {
    let book = MMFamilyBook.Get(game);
    if !IsDefined(book) || member <= 0 || book.CarGiven(member) {
      return;
    }
    let f = CyberbaneAPI.CrewMemberFaction(game, member);
    let car = TDBID.None();
    if Equals(f, n"Aldecaldos") {
      car = t"Vehicle.v_standard3_thorton_mackinaw";
    }
    if Equals(f, n"Wraiths") {
      car = t"Vehicle.v_standard25_thorton_colby_nomad_wraith";
    }
    if TDBID.IsValid(car) && CyberbaneAPI.SetCrewCar(game, member, car) {
      book.NoteCarGiven(member);
    }
  }

  public func KinJoined(game: GameInstance, member: Int32) -> Void {
    if this.S(game).crewKin {
      this.GiveCar(game, member);
    }
  }

  // The crew's Aldecaldos, by their ids.
  private func KinInCrew(game: GameInstance) -> array<Int32> {
    let out: array<Int32>;
    if !CyberbaneAPI.CrewOn() {
      return out;
    }
    let ids = CyberbaneAPI.CrewMemberIds(game);
    for id in ids {
      if Equals(CyberbaneAPI.CrewMemberFaction(game, id), n"Aldecaldos") {
        ArrayPush(out, id);
      }
    }
    return out;
  }

  // ---- The clan asks the crew --------------------------------------------------------------------------------

  // A nation that counts V as family sends work for the crew: an escort, a scouting run, a rig stuck in the sand.
  private func AskTick(game: GameInstance, book: ref<MMFamilyBook>, s: ref<MMSettings>) -> Void {
    let now = MMRoadNow(game);
    if !s.crewKin || !CyberbaneAPI.CrewOn() || now < book.CrewAskAt() {
      return;
    }
    // A question nobody answered lapses with the next one's time, and is taken back.
    let asking = book.CrewAsking() - 1;
    if asking >= 0 {
      book.SetCrewAsking(0);
      MMSettleAsk(game, MMNationSender(asking), MMTokenCrewJob() + asking);
    }
    if book.CrewAskAt() <= 0.0 {
      book.SetCrewAskAt(now + MMConfig.CrewAskGapDays() * MMConfig.SecondsPerDay());
      return;
    }
    let family: array<Int32>;
    let i = 0;
    while i < MMNationCount() {
      if MMBandOf(CyberbaneAPI.GetStanding(game, MMNationAt(i))) >= MMBandFamily() {
        ArrayPush(family, i);
      }
      i += 1;
    }
    let sys = MMSystem.Get(game);
    if ArraySize(family) == 0 || !this.AnyoneFree(game) || !IsDefined(sys) || !sys.MayOffer(game) {
      return;
    }
    let nation = family[RandRange(0, ArraySize(family))];
    let options: array<String>;
    ArrayPush(options, MMT(n"CyberbaneMadmax-Answer-SendCrew"));
    ArrayPush(options, MMT(n"CyberbaneMadmax-Answer-NotNow"));
    let text = MMPick([n"CyberbaneMadmax-CrewAsk0", n"CyberbaneMadmax-CrewAsk1", n"CyberbaneMadmax-CrewAsk2"]);
    book.SetCrewAskAt(now + MMConfig.CrewAskGapDays() * MMConfig.SecondsPerDay());
    if CyberbaneAPI.AskPriced(game, MMNationSender(nation), MMTf(n"CyberbaneMadmax-CrewAsk", [text, IntToString(MMConfig.CrewJobPay())]),
                              options, 0, MMTokenCrewJob() + nation, this.Answers()) {
      book.SetCrewAsking(nation + 1);
      sys.NoteOffer(game);
    }
  }

  private func AnyoneFree(game: GameInstance) -> Bool {
    let ids = CyberbaneAPI.CrewMemberIds(game);
    for id in ids {
      if CyberbaneAPI.CrewMemberFree(game, id) {
        return true;
      }
    }
    return false;
  }

  private func Answers() -> ref<CBApiAnswerListener> {
    let b: ref<MMJobsBase> = this.jobs;
    let j = b as MMJobs;
    return IsDefined(j) ? j.AnswerListener() : null;
  }

  public func Answered(game: GameInstance, token: Int32, choice: Int32) -> Bool {
    let nation = token - MMTokenCrewJob();
    if nation < 0 || nation >= MMNationCount() {
      return false;
    }
    let book = MMFamilyBook.Get(game);
    if IsDefined(book) {
      book.SetCrewAsking(0);
    }
    if choice != 0 {
      return true;
    }
    let sent = CyberbaneAPI.SendCrewOnJob(game, 0, MMNationAt(nation), MMConfig.CrewJobHours(), MMConfig.CrewJobPay(),
                                          MMConfig.CrewJobOdds());
    if sent <= 0 && this.S(game).texts {
      CyberbaneAPI.SendAside(game, MMNationSender(nation), MMT(n"CyberbaneMadmax-CrewNobody"));
    }
    MMLog.Info(s"The crew went on an errand for \(NameToString(MMNationAt(nation))): member \(sent).");
    return true;
  }

  // ---- What Cyberbane says ------------------------------------------------------------------------------------

  public func NoteSignal(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
    let book = MMFamilyBook.Get(game);
    if !IsDefined(book) {
      return;
    }
    if Equals(name, n"Cyberbane/CrewJobDone") {
      this.CrewJobDone(game, faction, value == 1);
      return;
    }
    // A pyre needs a fire to be held at, so none is called while the Fire is switched off.
    if Equals(name, n"Cyberbane/CrewFell") && Equals(faction, n"Aldecaldos") && this.S(game).crewKin && this.S(game).fire {
      book.SetPyreDue(MMRoadNow(game) + MMConfig.PyreDays() * MMConfig.SecondsPerDay());
      if this.S(game).texts {
        CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMT(n"CyberbaneMadmax-Pyre-Called"));
      }
      return;
    }
    if Equals(name, n"Cyberbane/DistrictEntered") && Equals(faction, n"Badlands") {
      this.RoadKnows(game, book);
      return;
    }
    if Equals(name, n"Cyberbane/StrongholdCleared") && Equals(faction, n"Wraiths") {
      let w = book.Warlord();
      if w > 0 && !CyberbaneAPI.HoldActive(game, w) {
        this.TollBroken(game, book);
      }
    }
  }

  public func NoteRival(game: GameInstance, rivalId: Int32, kind: CName) -> Void {
    let book = MMFamilyBook.Get(game);
    if IsDefined(book) && rivalId > 0 && rivalId == book.Warlord() && Equals(kind, n"SlainByV") {
      CyberbaneAPI.ReleaseHold(game, rivalId);
      this.TollBroken(game, book);
    }
  }

  private func CrewJobDone(game: GameInstance, client: CName, done: Bool) -> Void {
    let nation = MMNationIndex(client);
    if nation < 0 {
      return;
    }
    CyberbaneAPI.AdjustStanding(game, client, done ? MMConfig.CrewJobDone() : MMConfig.CrewJobMissed(),
                                done ? n"CyberbaneMadmax-History-CrewJobDone" : n"CyberbaneMadmax-History-CrewJobMissed");
    if this.S(game).texts {
      CyberbaneAPI.SendAside(game, MMNationSender(nation), MMT(done ? n"CyberbaneMadmax-CrewJobDone" : n"CyberbaneMadmax-CrewJobMissed"));
    }
  }

  // ---- The road knows you ---------------------------------------------------------------------------------------

  // Out into the Badlands: a nation that counts V as family hears and says so, at most once a day.
  private func RoadKnows(game: GameInstance, book: ref<MMFamilyBook>) -> Void {
    let now = MMRoadNow(game);
    if !this.S(game).texts || (book.RoadSaidAt() > 0.0 && now - book.RoadSaidAt() < MMConfig.RoadSaidGap()) {
      return;
    }
    let i = 0;
    while i < MMNationCount() {
      if MMBandOf(CyberbaneAPI.GetStanding(game, MMNationAt(i))) >= MMBandFamily() {
        book.SetRoadSaidAt(now);
        CyberbaneAPI.SendAside(game, MMNationSender(i), MMPick([n"CyberbaneMadmax-RoadKnows0", n"CyberbaneMadmax-RoadKnows1"]));
        return;
      }
      i += 1;
    }
  }

  // ---- Pyres ------------------------------------------------------------------------------------------------

  public func FireWanted(game: GameInstance) -> Bool {
    let book = MMFamilyBook.Get(game);
    return IsDefined(book) && book.PyreDue() > 0.0;
  }

  // V among the fire's people: a pyre owed is kept, and kinship not yet spoken aloud is.
  public func AtFire(game: GameInstance, speaker: EntityID) -> Void {
    let book = MMFamilyBook.Get(game);
    let clan = MMClanBook.Get(game);
    if !IsDefined(book) {
      return;
    }
    if book.PyreDue() > 0.0 {
      book.SetPyreDue(0.0);
      MMSayAloud(game, speaker, MMT(n"CyberbaneMadmax-Pyre-Said"));
      CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", MMConfig.PyreKept(), n"CyberbaneMadmax-History-PyreKept");
      let code = MMCodeBook.Get(game);
      if IsDefined(code) {
        code.AddKept();   // standing at the pyre counts as a promise kept
      }
      MMLog.Info("V stood at a pyre for kin.");
      return;
    }
    if IsDefined(clan) && clan.Kin() && !book.KinNamed() {
      book.SetKinNamed();
      MMSayAloud(game, speaker, MMT(n"CyberbaneMadmax-Kin-NamedAloud"));
      MMHeadline(game, n"CyberbaneMadmax-Headline-Kin", n"Aldecaldos");
    }
  }

  // A pyre nobody came to: the clan remembers, and the crew's own Aldecaldos most of all.
  private func PyreTick(game: GameInstance, book: ref<MMFamilyBook>) -> Void {
    if book.PyreDue() <= 0.0 || MMRoadNow(game) < book.PyreDue() {
      return;
    }
    book.SetPyreDue(0.0);
    CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", MMConfig.PyreMissed(), n"CyberbaneMadmax-History-PyreMissed");
    let kin = this.KinInCrew(game);
    for id in kin {
      CyberbaneAPI.AdjustCrewLoyalty(game, id, MMConfig.PyreMissedLoyalty());
    }
    if this.S(game).texts {
      CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMT(n"CyberbaneMadmax-Pyre-Missed"));
    }
  }

  // ---- The family's shame -------------------------------------------------------------------------------------

  // Now and then a corporation offers kin in V's crew money to walk. Cyberbane decides whether they take it (the most loyal
  // never do) and lets them say so; the clan hears either way.
  private func HeadhuntTick(game: GameInstance, book: ref<MMFamilyBook>, s: ref<MMSettings>) -> Void {
    let now = MMRoadNow(game);
    if !s.crewKin || now < book.HeadhuntAt() {
      return;
    }
    let first = book.HeadhuntAt() <= 0.0;
    book.SetHeadhuntAt(now + MMConfig.HeadhuntGapDays() * MMConfig.SecondsPerDay());
    let kin = this.KinInCrew(game);
    if first || ArraySize(kin) == 0 {
      return;
    }
    let id = kin[RandRange(0, ArraySize(kin))];
    let corp = n"Militech";
    let b: ref<MMJobsBase> = this.jobs;
    let j = b as MMJobs;
    if RandF() < 0.5 && IsDefined(j) && j.Registered(n"Biotechnica") {
      corp = n"Biotechnica";
    }
    let name = CyberbaneAPI.CrewMemberName(game, id);
    let took = CyberbaneAPI.HeadhuntCrewMember(game, id, corp, MMConfig.HeadhuntPrice());
    if took < 0 {
      return;
    }
    CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", took == 1 ? MMConfig.KinSold() : MMConfig.KinStayed(),
                                took == 1 ? n"CyberbaneMadmax-History-KinSold" : n"CyberbaneMadmax-History-KinStayed");
    if s.texts && StrLen(name) > 0 {
      CyberbaneAPI.SendAside(game, MMAldecaldosSender(),
                             MMTf(took == 1 ? n"CyberbaneMadmax-Kin-Sold" : n"CyberbaneMadmax-Kin-Stayed", [name, MMCorpLabel(corp)]));
    }
  }

  // ---- Road warlords ----------------------------------------------------------------------------------------

  // One raffen warlord at a time holds a toll on a Badlands road for a week: a Rival of Cyberbane's own in a stronghold at
  // one of the road's places. Breaking it frees the road; one who outlasts the week moves on.
  private func WarlordTick(game: GameInstance, book: ref<MMFamilyBook>, s: ref<MMSettings>) -> Void {
    let w = book.Warlord();
    if w > 0 {
      if CyberbaneAPI.HoldActive(game, w) {
        this.m_holdGone = 0;
        return;
      }
      // Ended before its week was out: V cleared it, and Cyberbane's word of that comes on its next tick. Waited for
      // a little, then let go without a reward (strongholds switched off, or somebody else's doing).
      if MMGameSeconds(game) < book.WarlordUntil() - 60.0 {
        this.m_holdGone += 1;
        if this.m_holdGone < 3 {
          return;
        }
      }
      this.m_holdGone = 0;
      book.SetWarlord(0);   // the week ran out: the warlord moved on, and remains a Rival like any other
      this.HeldTick(game);
      return;
    }
    let now = MMRoadNow(game);
    if !s.warlords || !this.InBadlands(game) || !CyberbaneAPI.FactionOn(n"Wraiths") || now < book.NextWarlordAt() {
      return;
    }
    if book.NextWarlordAt() <= 0.0 {
      book.SetNextWarlordAt(now + MMConfig.WarlordRetry());
      return;
    }
    let positions: array<Vector4>;
    let names: array<String>;
    CyberbaneAPI.FindPlaces(game, n"Badlands", MMConfig.TollPlaceMin(), MMConfig.TollPlaceMax(), positions, names);
    let n = Min(ArraySize(positions), ArraySize(names));
    book.SetNextWarlordAt(now + MMConfig.WarlordRetry());
    if n <= 0 {
      return;
    }
    let k = RandRange(0, n);
    let id = CyberbaneAPI.MakeRival(game, n"Wraiths", MMWraithElite(RandRange(0, 2)), MMConfig.WarlordRank());
    if id <= 0 {
      return;
    }
    // Refused (Cyberbane's strongholds switched off, most likely): the warlord never existed, and the road waits the full
    // gap before trying again, so no Rival is made and dropped every few hours.
    if !CyberbaneAPI.HoldPlace(game, id, positions[k], n"CyberbaneMadmax-Toll-Name", MMConfig.WarlordDays()) {
      CyberbaneAPI.RetireRival(game, id);
      book.SetNextWarlordAt(now + MMConfig.WarlordGapDays() * MMConfig.SecondsPerDay());
      MMLog.Info("Cyberbane would not hold a stronghold for a raffen warlord (strongholds off?): the road waits.");
      return;
    }
    book.SetWarlord(id);
    book.SetWarlordUntil(MMGameSeconds(game) + MMConfig.WarlordDays() * MMConfig.SecondsPerDay());
    this.m_holdGone = 0;
    book.SetNextWarlordAt(now + (MMConfig.WarlordDays() + MMConfig.WarlordGapDays()) * MMConfig.SecondsPerDay());
    CyberbaneAPI.ClearDistrictHolder(game, n"Badlands");
    this.m_heldSaid = false;
    if s.texts {
      CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMTf(n"CyberbaneMadmax-Toll-Set", [CyberbaneAPI.RivalName(game, id), names[k]]));
    }
    MMLog.Info(s"A raffen warlord (Rival \(id)) holds a toll on the road.");
  }

  private func TollBroken(game: GameInstance, book: ref<MMFamilyBook>) -> Void {
    let w = book.Warlord();
    book.SetWarlord(0);
    book.AddTollBroken();
    CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", MMConfig.TollBrokenClan(), n"CyberbaneMadmax-History-TollBroken");
    let i = 0;
    while i < MMNationCount() {
      CyberbaneAPI.AdjustStanding(game, MMNationAt(i), MMConfig.TollBrokenNations(), n"");
      i += 1;
    }
    MMHeadline(game, n"CyberbaneMadmax-Headline-Toll", n"Wraiths");
    if this.S(game).texts {
      CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMT(n"CyberbaneMadmax-Toll-Broken"));
    }
    MMLog.Info(s"V broke a raffen toll (Rival \(w)).");
    this.HeldTick(game);
  }

  // ---- The Badlands held ----------------------------------------------------------------------------------------

  // With a toll broken and no warlord on the road, the Badlands are the nations' for the session: no gang, war or crew
  // takes them, and Cyberbane's Streets page says so. A new warlord ends it. V's own crew comes first: while it holds any
  // of the Badlands, the nations hold none of it for V.
  private func HeldTick(game: GameInstance) -> Void {
    let book = MMFamilyBook.Get(game);
    if !IsDefined(book) || !this.S(game).warlords || book.TollsBroken() <= 0 || book.Warlord() > 0 {
      return;
    }
    // Asked of Cyberbane each time, never remembered: Cyberbane lets go of a fixed holder when a save loads, and a flag
    // of MADMAX's own then kept the Badlands unheld for the rest of the session. A fixed holder is the whole share.
    if CyberbaneAPI.TurfShareOf(game, n"Badlands", n"Aldecaldos") >= 0.99 {
      return;
    }
    if CyberbaneAPI.TurfShareOf(game, n"Badlands", n"CB_Crew") > 0.0 {
      return;
    }
    if CyberbaneAPI.SetDistrictHolder(game, n"Badlands", n"Aldecaldos", n"CyberbaneMadmax-Holder-Nations") && !this.m_heldSaid {
      this.m_heldSaid = true;
      MMLog.Info("The Badlands are the nations' for now.");
    }
  }
}
