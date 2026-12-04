module CyberbaneMadmax

// The Fire: three or four Aldecaldos at a road camp at night, posted by Cyberbane, with lines of MADMAX's in street talk
// with them: news from the nations, the Share paid in person, and a dog-soldier or two to ride with V until dawn. A camp
// V held from a raid keeps a fire V is welcome at for a week. Talk only notes what V asked; the tick does it.

@if(ModuleExists("Cyberbane.Api5"))
public class MMFireTopics extends CBTalkTopicListener {
  public let fire: wref<MMFire>;

  public func TopicShown(game: GameInstance, faction: CName, token: Int32, speaker: EntityID) -> Bool {
    let f = this.fire;
    return IsDefined(f) && f.Shown(game, token, speaker);
  }

  public func OnTopic(game: GameInstance, faction: CName, token: Int32, speaker: EntityID) -> String {
    let f = this.fire;
    return IsDefined(f) ? f.Said(game, token) : "";
  }
}

public func MMTopicNews() -> Int32 = 1
public func MMTopicShare() -> Int32 = 2
public func MMTopicDogs() -> Int32 = 3

@if(ModuleExists("Cyberbane.Api5"))
public class MMFire extends MMFireBase {
  private let m_topics: ref<MMFireTopics>;
  private let m_ticks: Int32;
  // Tonight's fire: where, its pin, Cyberbane's post while V is close, and which night it is for.
  private let m_spot: Vector4;
  private let m_hasSpot: Bool;
  private let m_pin: Int32;
  private let m_post: Int32;
  private let m_night: Int32;
  // What V asked at the fire, done on the next tick.
  private let m_payWanted: Bool;
  private let m_dogsWanted: Int32;
  // The dog-soldiers riding with V, whether each has been seen in the world, and the last tick V was fighting.
  private let m_dogs: array<Int32>;
  private let m_dogSeen: array<Bool>;
  private let m_fightTick: Int32;

  public func Start(game: GameInstance) -> Void {
    if !IsDefined(this.m_topics) {
      this.m_topics = new MMFireTopics();
      this.m_topics.fire = this;
    }
    // Cyberbane keeps topics for a session: added again each one.
    CyberbaneAPI.AddTalkTopic(game, n"Aldecaldos", n"CyberbaneMadmax-Fire-AskNews", MMTopicNews(), this.m_topics);
    CyberbaneAPI.AddTalkTopic(game, n"Aldecaldos", n"CyberbaneMadmax-Fire-AskShare", MMTopicShare(), this.m_topics);
    CyberbaneAPI.AddTalkTopic(game, n"Aldecaldos", n"CyberbaneMadmax-Fire-AskDogs", MMTopicDogs(), this.m_topics);
  }

  public func Stop(game: GameInstance) -> Void {
    this.PutOut(game);
    this.SendDogsHome(game);
    CyberbaneAPI.RemoveTalkTopic(game, n"Aldecaldos", MMTopicNews(), this.m_topics);
    CyberbaneAPI.RemoveTalkTopic(game, n"Aldecaldos", MMTopicShare(), this.m_topics);
    CyberbaneAPI.RemoveTalkTopic(game, n"Aldecaldos", MMTopicDogs(), this.m_topics);
  }

  public func CampHeld(game: GameInstance, at: Vector4) -> Void {
    let clan = MMClanBook.Get(game);
    if IsDefined(clan) {
      clan.SetFire(at, MMRoadNow(game) + MMConfig.FireHeldDays() * MMConfig.SecondsPerDay());
    }
  }

  private func J() -> ref<MMJobs> {
    let b: ref<MMJobsBase> = this.jobs;
    return b as MMJobs;
  }

  private func S(game: GameInstance) -> ref<MMSettings> {
    let sys = MMSystem.Get(game);
    return IsDefined(sys) ? sys.Settings() : new MMSettings();
  }

  private func Hour(game: GameInstance) -> Int32 {
    let ts = GameInstance.GetTimeSystem(game);
    return IsDefined(ts) ? GameTime.Hours(ts.GetGameTime()) : 12;
  }

  private func Night(game: GameInstance) -> Bool {
    let h = this.Hour(game);
    return h >= MMConfig.FireDusk() || h < MMConfig.FireDawn();
  }

  // The evening a night belongs to, so the hours after midnight count with the evening before.
  private func NightKey(game: GameInstance) -> Int32 {
    let ts = GameInstance.GetTimeSystem(game);
    if !IsDefined(ts) {
      return 0;
    }
    let t = ts.GetGameTime();
    return GameTime.Days(t) - (GameTime.Hours(t) < MMConfig.FireDawn() ? 1 : 0);
  }

  private func VPos(game: GameInstance) -> Vector4 {
    let player = GetPlayer(game);
    return IsDefined(player) ? player.GetWorldPosition() : new Vector4(0.0, 0.0, 0.0, 1.0);
  }

  private func InBadlands(game: GameInstance) -> Bool {
    return Equals(CyberbaneAPI.CurrentDistrict(game), n"Badlands");
  }

  // While V works for a corporation, or sits on the board of one the clans hate, the fire turns V away.
  private func Cold(game: GameInstance) -> Bool {
    let clan = MMClanBook.Get(game);
    return IsDefined(clan) && clan.ColdMask() != 0;
  }

  // ---- The tick ---------------------------------------------------------------------------------------------

  public func Tick(game: GameInstance) -> Void {
    this.m_ticks += 1;
    let player = GetPlayer(game);
    if IsDefined(player) && player.IsInCombat() {
      this.m_fightTick = this.m_ticks;
    }
    this.Asked(game);
    this.DogsTick(game);
    if this.m_ticks % 5 == 0 {
      this.FireTick(game);
    }
  }

  private func FireTick(game: GameInstance) -> Void {
    let s = this.S(game);
    let j = this.J();
    let welcome = s.fire && this.InBadlands(game) && this.Night(game) && CyberbaneAPI.FactionOn(n"Aldecaldos")
                  && CyberbaneAPI.GetStanding(game, n"Aldecaldos") > -20.0 && IsDefined(j) && !j.CorpoMeeting();
    if !welcome {
      this.PutOut(game);
      return;
    }
    if !this.m_hasSpot {
      if MMStoryHolds(game) {
        return;   // no fire is lit while the story has the stage; the night's chance waits for it
      }
      let night = this.NightKey(game);
      if this.m_night == night {
        return;   // one fire a night, and none once tonight's chance has passed
      }
      this.m_night = night;
      this.Choose(game);
      return;
    }
    let d = Vector4.Distance(this.VPos(game), this.m_spot);
    if this.m_post <= 0 && d <= MMConfig.FireNear() && !j.WorldBusyNear(game, this.m_spot) && !MMStoryHolds(game) {
      this.m_post = CyberbaneAPI.RequestPost(game, n"Aldecaldos", this.m_spot, MMConfig.FirePeople(), MMAldecaldoCrew());
      if this.m_post > 0 {
        MMLog.Info("V came to a nomad fire.");
      }
    }
    // V among the fire's people: what the family has to say there is said.
    if this.m_post > 0 && d <= MMConfig.AtFireReach() + 15.0 {
      let bodies: array<EntityID>;
      CyberbaneAPI.GroupBodies(game, this.m_post, bodies);
      if ArraySize(bodies) > 0 && Vector4.Distance(this.VPos(game), this.m_spot) <= MMConfig.AtFireReach() {
        j.Family().AtFire(game, bodies[0]);
      }
    }
    // Let go the safe way once V has left; tonight's fire is still there to come back to.
    if this.m_post > 0 && d > MMConfig.FireFar() {
      CyberbaneAPI.ReleasePost(game, this.m_post);
      this.m_post = 0;
    }
  }

  // A camp V held this week, when V is near it; otherwise, on about half the nights, a fire near V.
  private func Choose(game: GameInstance) -> Void {
    let clan = MMClanBook.Get(game);
    let v = this.VPos(game);
    if IsDefined(clan) && MMRoadNow(game) < clan.FireUntil()
       && Vector4.Distance(v, clan.FireAt()) <= MMConfig.FireHeldNear() {
      this.Light(game, clan.FireAt());
      return;
    }
    // A pyre owed is lit whatever the night; otherwise about half of them.
    let j = this.J();
    let owed = IsDefined(j) && j.Family().FireWanted(game);
    if !owed && RandF() >= MMConfig.FireChance() {
      return;
    }
    let positions: array<Vector4>;
    let names: array<String>;
    CyberbaneAPI.FindPlaces(game, n"Badlands", MMConfig.FirePlaceMin(), MMConfig.FirePlaceMax(), positions, names);
    let n = Min(ArraySize(positions), ArraySize(names));
    if n > 0 {
      this.Light(game, positions[RandRange(0, n)]);
    }
  }

  private func Light(game: GameInstance, at: Vector4) -> Void {
    this.m_spot = at;
    this.m_hasSpot = true;
    this.m_pin = MMPin(game, n"CyberbaneMadmax-Pin-Fire", n"CyberbaneMadmax-PinWhy-Fire", at, 0.0);
    MMLog.Info("A nomad fire is lit near V.");
  }

  private func PutOut(game: GameInstance) -> Void {
    if this.m_post > 0 {
      CyberbaneAPI.ReleasePost(game, this.m_post);
    }
    if this.m_pin > 0 {
      CyberbaneAPI.Unpin(game, this.m_pin);
    }
    this.m_post = 0;
    this.m_pin = 0;
    this.m_hasSpot = false;
  }

  // ---- Talk at the fire -------------------------------------------------------------------------------------

  // Only the fire's own people carry these lines: never a story nomad or anybody else on the street.
  public func Shown(game: GameInstance, token: Int32, speaker: EntityID) -> Bool {
    if this.m_post <= 0 {
      return false;
    }
    let bodies: array<EntityID>;
    CyberbaneAPI.GroupBodies(game, this.m_post, bodies);
    if !ArrayContains(bodies, speaker) {
      return false;
    }
    if token == MMTopicNews() {
      return true;
    }
    if this.Cold(game) {
      return false;
    }
    if token == MMTopicShare() {
      let code = MMCodeBook.Get(game);
      return IsDefined(code) && code.OwedTotal() > 0 && !this.m_payWanted;
    }
    return this.S(game).dogSoldiers && this.DogsRiding() == 0 && this.m_dogsWanted == 0
           && CyberbaneAPI.GetStanding(game, n"Aldecaldos") >= MMConfig.DogStanding();
  }

  // What they say back. Words only: the money and the people come on the next tick.
  public func Said(game: GameInstance, token: Int32) -> String {
    if this.Cold(game) {
      return MMT(n"CyberbaneMadmax-Fire-Cold");
    }
    if token == MMTopicNews() {
      let i = RandRange(0, MMNationCount());
      let band = MMBandOf(CyberbaneAPI.GetStanding(game, MMNationAt(i)));
      return MMTf(n"CyberbaneMadmax-Fire-News", [MMT(MMNationNameKey(i)), MMT(MMFireRumourKey(band))]);
    }
    if token == MMTopicShare() {
      let code = MMCodeBook.Get(game);
      let owed = IsDefined(code) ? code.OwedTotal() : 0;
      if owed <= 0 {
        return "";
      }
      if !this.CanPay(game, owed) {
        return MMTf(n"CyberbaneMadmax-Fire-ShareShort", [IntToString(owed)]);
      }
      this.m_payWanted = true;
      return MMTf(n"CyberbaneMadmax-Fire-ShareTaken", [IntToString(owed)]);
    }
    let count = this.DogsOffered(game);
    let price = count * MMConfig.DogPrice();
    if !this.CanPay(game, price) {
      return MMTf(n"CyberbaneMadmax-Fire-DogsShort", [IntToString(price)]);
    }
    this.m_dogsWanted = count;
    return MMT(count > 1 ? n"CyberbaneMadmax-Fire-DogsTwo" : n"CyberbaneMadmax-Fire-DogsOne");
  }

  private func DogsOffered(game: GameInstance) -> Int32 {
    return CyberbaneAPI.GetStanding(game, n"Aldecaldos") >= MMConfig.KinStanding() ? 2 : 1;
  }

  private func CanPay(game: GameInstance, amount: Int32) -> Bool {
    let player = GetPlayer(game);
    let ts = GameInstance.GetTransactionSystem(game);
    return IsDefined(player) && IsDefined(ts) && ts.GetItemQuantity(player, ItemID.FromTDBID(t"Items.money")) >= amount;
  }

  private func Asked(game: GameInstance) -> Void {
    let j = this.J();
    if this.m_payWanted {
      this.m_payWanted = false;
      if IsDefined(j) {
        j.PayShares(game);
      }
    }
    if this.m_dogsWanted > 0 {
      let count = this.m_dogsWanted;
      this.m_dogsWanted = 0;
      this.Hire(game, count);
    }
  }

  // ---- Dog-soldiers -----------------------------------------------------------------------------------------

  private func Hire(game: GameInstance, count: Int32) -> Void {
    if !MMTake(game, count * MMConfig.DogPrice()) {
      return;
    }
    let came = 0;
    let i = 0;
    while i < count {
      let h = MMRequestEscort(game, MMKinRecord(i), false);
      if h > 0 {
        ArrayPush(this.m_dogs, h);
        ArrayPush(this.m_dogSeen, false);
        came += 1;
      }
      i += 1;
    }
    // Whoever could not come is not paid for.
    if came < count {
      MMPay(game, (count - came) * MMConfig.DogPrice());
    }
    MMLog.Info(s"\(came) dog-soldier(s) ride with V tonight.");
  }

  private func DogsRiding() -> Int32 {
    let dogs = this.m_dogs;
    return ArraySize(dogs);
  }

  // Gone at dawn, or once V is out of the Badlands. One who falls is mourned, and costs V with the clan unless V was
  // fighting beside them.
  private func DogsTick(game: GameInstance) -> Void {
    let home = !this.Night(game) || !this.InBadlands(game);
    let i = ArraySize(this.m_dogs) - 1;
    while i >= 0 {
      let h = this.m_dogs[i];
      let alive = CyberbaneAPI.GroupAlive(game, h);
      if alive > 0 {
        this.m_dogSeen[i] = true;
      }
      if home && MMEscortActive(game, h) {
        MMReleaseEscort(game, h);
      }
      if !MMEscortActive(game, h) {
        if this.m_dogSeen[i] && alive == 0 && !home {
          this.Mourn(game);
        }
        ArrayErase(this.m_dogs, i);
        ArrayErase(this.m_dogSeen, i);
      }
      i -= 1;
    }
  }

  private func Mourn(game: GameInstance) -> Void {
    let beside = this.m_ticks - this.m_fightTick <= MMConfig.DogFightTicks();
    if !beside {
      CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", MMConfig.DogLost(), n"CyberbaneMadmax-History-DogLost");
    }
    if this.S(game).texts {
      CyberbaneAPI.SendAside(game, MMAldecaldosSender(), MMT(beside ? n"CyberbaneMadmax-Fire-DogFell" : n"CyberbaneMadmax-Fire-DogLost"));
    }
    MMLog.Info(s"A dog-soldier died (V fighting beside them: \(beside)).");
  }

  private func SendDogsHome(game: GameInstance) -> Void {
    for h in this.m_dogs {
      MMReleaseEscort(game, h);
    }
    ArrayClear(this.m_dogs);
    ArrayClear(this.m_dogSeen);
  }
}

// What a nation says of V at the fire, by V's band with it.
public func MMFireRumourKey(band: Int32) -> CName {
  switch band {
    case 0: return n"CyberbaneMadmax-Fire-Rumour0";
    case 1: return n"CyberbaneMadmax-Fire-Rumour1";
    case 2: return n"CyberbaneMadmax-Fire-Rumour2";
    case 3: return n"CyberbaneMadmax-Fire-Rumour3";
    default: return n"CyberbaneMadmax-Fire-Rumour4";
  }
}
