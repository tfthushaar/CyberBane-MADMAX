module CyberbaneMadmax

// The road's two events, run by Cyberbane's gang-life engine (API/EventKinds.reds): the engine keeps the pin, the time to
// the minute, the holds (story, scenes, jobs) and the one event slot, places nothing until V is near and the time has
// come, and releases the group a handler hands back. Each handler asks for its people (CyberbaneAPI.RequestGroup), sets
// sides (SetGroupsHostile / SetGroupsNeutral), watches, and tells the job director how it ended.

// Fire at the Camp (nomad.md 8.5): a road camp of Aldecaldos, never the story's own camp, and a Wraith warband. The camp's
// people stand on V's side (Cyberbane pairs them against V's enemies); the warband is set against the camp, so they fight
// each other with or without V. A second wave, led by one of the raffen's heavies, once V's name carries.
@if(ModuleExists("Cyberbane.Api2"))
public class MMCampHandler extends CBEventKindHandler {
  public let jobs: wref<MMJobs>;
  private let m_camp: Int32;
  private let m_raid: Int32;
  private let m_wave: Int32;
  private let m_paired: Bool;
  private let m_raidSeen: Bool;
  // 0 still going, 1 the camp held, 2 the camp fell.
  private let m_outcome: Int32;

  private func Clear() -> Void {
    this.m_camp = 0;
    this.m_raid = 0;
    this.m_wave = 0;
    this.m_paired = false;
    this.m_raidSeen = false;
    this.m_outcome = 0;
  }

  // MADMAX sends its own question (the Aldecaldos asking V to come); the engine's time is handed back for it.
  public func Announce(game: GameInstance, ev: ref<CBStreetEvent>) -> String {
    let j = this.jobs;
    if IsDefined(j) {
      j.eventFrom = ev.from;
    }
    return "";
  }

  public func Place(game: GameInstance, ev: ref<CBStreetEvent>) -> Int32 {
    this.Clear();
    let spec = new CBSpawnSpec();
    spec.faction = n"Aldecaldos";
    spec.records = MMAldecaldoCrew();
    spec.count = MMConfig.CampDefenders();
    spec.place = CBApiPlaceAt();
    spec.at = ev.at;
    spec.onVsSide = true;
    spec.grade = CBApiGradeCrew();
    this.m_camp = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_camp <= 0 {
      return 0;   // the engine tries again a few ticks on
    }
    this.Raid(game, ev, false);
    MMLog.Info("A road camp is under raid.");
    return this.m_camp;
  }

  // The warband comes in from off to one side of the camp, out of V's sight (Cyberbane places them).
  private func Raid(game: GameInstance, ev: ref<CBStreetEvent>, second: Bool) -> Void {
    let spec = new CBSpawnSpec();
    spec.faction = n"Wraiths";
    if second {
      let recs: array<TweakDBID>;
      ArrayPush(recs, MMWraithElite(RandRange(0, 2)));
      let crew = MMWraithCrew();
      for r in crew {
        ArrayPush(recs, r);
      }
      spec.records = recs;
      spec.count = 3;
    } else {
      spec.records = MMWraithCrew();
      spec.count = MMConfig.CampRaiders() + (CyberbaneAPI.BeforeYoureKnownHolds(game) ? 0 : 1);
    }
    spec.place = CBApiPlaceAt();
    spec.at = new Vector4(ev.at.X + 55.0, ev.at.Y + 25.0, ev.at.Z, 1.0);
    spec.onVsSide = false;
    spec.grade = CBApiGradeCrew();
    this.m_raid = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_raid > 0 {
      this.m_wave += 1;
      this.m_raidSeen = false;
      this.m_paired = CyberbaneAPI.SetGroupsHostile(game, this.m_camp, this.m_raid);
    }
  }

  public func Watch(game: GameInstance, ev: ref<CBStreetEvent>, handle: Int32) -> Bool {
    if this.m_raid <= 0 {
      this.Raid(game, ev, this.m_wave > 0);
      return false;
    }
    if !this.m_paired {
      this.m_paired = CyberbaneAPI.SetGroupsHostile(game, this.m_camp, this.m_raid);
    }
    let campAlive = CyberbaneAPI.GroupAlive(game, this.m_camp);
    let raidAlive = CyberbaneAPI.GroupAlive(game, this.m_raid);
    if raidAlive > 0 {
      this.m_raidSeen = true;
    }
    if campAlive == 0 {
      this.m_outcome = 2;
      return true;
    }
    if this.m_raidSeen && raidAlive == 0 {
      if this.m_wave == 1 && !CyberbaneAPI.BeforeYoureKnownHolds(game) {
        CyberbaneAPI.ReleaseGroup(game, this.m_raid);   // the first wave's dead go the safe way, never in V's sight
        this.m_raid = 0;
        this.Raid(game, ev, true);
        return false;
      }
      this.m_outcome = 1;
      return true;
    }
    return false;
  }

  public func Ended(game: GameInstance, ev: ref<CBStreetEvent>, placed: Bool) -> Void {
    if this.m_raid > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_raid);
    }
    let held = this.m_outcome == 1;
    this.Clear();
    let j = this.jobs;
    if IsDefined(j) {
      j.EventEnded(game, MMJobCamp(), placed, held);
    }
  }
}

// Falling Star (nomad.md 8.4): a corporate AV down in the hills, wrecked, with raffen already picking at it and the
// corporation's recovery team coming by road. One time in four the raffen are the recovery team's hired guns: set neutral
// to each other, both against V. The black box is laid in the wreck for V once nobody is left standing over it.
@if(ModuleExists("Cyberbane.Api2"))
public class MMStarHandler extends CBEventKindHandler {
  public let jobs: wref<MMJobs>;
  public let corp: Int32;
  public let hired: Bool;
  private let m_av: Int32;
  private let m_salv: Int32;
  private let m_rec: Int32;
  private let m_ticks: Int32;
  private let m_recovered: Bool;

  private func Clear() -> Void {
    this.m_av = 0;
    this.m_salv = 0;
    this.m_rec = 0;
    this.m_ticks = 0;
    this.m_recovered = false;
  }

  public func Announce(game: GameInstance, ev: ref<CBStreetEvent>) -> String {
    let j = this.jobs;
    if IsDefined(j) {
      j.eventFrom = ev.from;
    }
    return "";
  }

  public func Place(game: GameInstance, ev: ref<CBStreetEvent>) -> Int32 {
    this.Clear();
    // The wreck: an empty AV, wrecked by the game's own visual damage. Placed only out of V's sight, so it may take a
    // few tries; the black box does not wait for it.
    this.m_av = CyberbaneAPI.RequestVehicle(game, MMDownedAv(this.corp), ev.at, true);
    let spec = new CBSpawnSpec();
    spec.faction = n"Wraiths";
    spec.records = MMWraithCrew();
    spec.count = MMConfig.StarSalvagers();
    spec.place = CBApiPlaceAt();
    spec.at = new Vector4(ev.at.X + 10.0, ev.at.Y + 6.0, ev.at.Z, 1.0);
    spec.onVsSide = false;
    spec.grade = CBApiGradeCrew();
    this.m_salv = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_salv <= 0 {
      return 0;
    }
    MMLog.Info(s"A downed AV is in the hills (hired raffen: \(this.hired)).");
    return this.m_salv;
  }

  public func Watch(game: GameInstance, ev: ref<CBStreetEvent>, handle: Int32) -> Bool {
    this.m_ticks += 1;
    if this.m_av <= 0 && this.m_ticks % 3 == 0 {
      this.m_av = CyberbaneAPI.RequestVehicle(game, MMDownedAv(this.corp), ev.at, true);
    }
    let salvAlive = CyberbaneAPI.GroupAlive(game, this.m_salv);
    if this.m_rec <= 0 && (this.m_ticks >= MMConfig.StarRecoveryTicks() || salvAlive <= 1) {
      this.Recovery(game, ev);
    }
    let recAlive = this.m_rec > 0 ? CyberbaneAPI.GroupAlive(game, this.m_rec) : 0;
    let player = GetPlayer(game);
    if salvAlive == 0 && recAlive == 0 && IsDefined(player)
       && Vector4.Distance(player.GetWorldPosition(), ev.at) <= MMConfig.StarBoxReach() {
      if CyberbaneAPI.DropLoot(game, ev.at, MMConfig.StarLootTier()) {
        this.m_recovered = true;
        return true;
      }
    }
    return false;
  }

  private func Recovery(game: GameInstance, ev: ref<CBStreetEvent>) -> Void {
    let spec = new CBSpawnSpec();
    spec.faction = MMCorpFaction(this.corp);
    spec.records = MMRecoveryCrew(this.corp);
    spec.count = MMConfig.StarRecovery();
    spec.place = CBApiPlaceAt();
    spec.at = new Vector4(ev.at.X - 50.0, ev.at.Y + 30.0, ev.at.Z, 1.0);
    spec.onVsSide = false;
    spec.grade = CBApiGradeCrew();
    this.m_rec = CyberbaneAPI.RequestGroup(game, spec);
    if this.m_rec <= 0 {
      this.m_rec = -1;   // tried; the box can still be had from the salvagers alone
      return;
    }
    if this.hired {
      CyberbaneAPI.SetGroupsNeutral(game, this.m_salv, this.m_rec);
    } else {
      CyberbaneAPI.SetGroupsHostile(game, this.m_salv, this.m_rec);
    }
    let s = MMSystem.Get(game);
    if IsDefined(s) && s.Settings().texts {
      let line = this.hired ? MMTf(n"CyberbaneMadmax-Star-Hired", [MMT(MMCorpNameKey(this.corp))])
                            : MMTf(n"CyberbaneMadmax-Star-Recovery", [MMT(MMCorpNameKey(this.corp))]);
      CyberbaneAPI.SendAside(game, MMNationSender(MMNationIndex(n"MetaCorp")), line);
    }
  }

  public func Ended(game: GameInstance, ev: ref<CBStreetEvent>, placed: Bool) -> Void {
    if this.m_av > 0 {
      CyberbaneAPI.ReleaseVehicle(game, this.m_av);
    }
    if this.m_rec > 0 {
      CyberbaneAPI.ReleaseGroup(game, this.m_rec);
    }
    let recovered = this.m_recovered;
    this.Clear();
    let j = this.jobs;
    if IsDefined(j) {
      j.EventEnded(game, MMJobStar(), placed, recovered);
    }
  }
}
