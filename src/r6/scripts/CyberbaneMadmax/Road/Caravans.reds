module CyberbaneMadmax

// Aldecaldo caravans: now and then, between jobs, the clan's cars drive between camps near V.
// Never a job and never a promise. Riding along for a stretch, or seeing off the raffen who jump it, is noticed by the
// clan. Session only: a load forgets a caravan on the road, which costs nobody anything.

@if(ModuleExists("Cyberbane.Api2"))
public class MMCaravans extends IScriptable {
  public let jobs: wref<MMJobs>;
  private let m_convoy: Int32;
  private let m_ambush: Int32;
  private let m_pin: Int32;
  private let m_nearTicks: Int32;
  private let m_ambushNear: Bool;
  private let m_nextAt: Float;
  private let m_end: Vector4;

  public func Out() -> Bool {
    return this.m_convoy > 0;
  }

  // `busy`: a job's convoy is out, or the story has the stage; either way no caravan sets out now.
  public func Tick(game: GameInstance, s: ref<MMSettings>, busy: Bool, ticks: Int32) -> Void {
    if this.m_convoy > 0 {
      this.Watch(game);
      return;
    }
    // Nobody sets out while the Corpo Expansion's meeting is on in the Badlands (Corpo/Meeting).
    if !s.caravans || busy || ticks % 30 != 11 || this.jobs.CorpoMeeting() || !CyberbaneAPI.FactionOn(n"Aldecaldos")
       || CyberbaneAPI.GetStanding(game, n"Aldecaldos") <= -20.0 || !Equals(CyberbaneAPI.CurrentDistrict(game), n"Badlands") {
      return;
    }
    let now = MMRoadNow(game);
    if this.m_nextAt <= 0.0 {
      this.m_nextAt = now + MMConfig.CaravanGap() * 0.5;
      return;
    }
    if now < this.m_nextAt {
      return;
    }
    this.m_nextAt = now + MMConfig.CaravanGap();
    if RandF() >= MMConfig.CaravanChance() {
      return;
    }
    this.SetOut(game);
  }

  private func SetOut(game: GameInstance) -> Void {
    let j = this.jobs;
    let start: Vector4;
    let end: Vector4;
    let startName: String;
    let endName: String;
    if !IsDefined(j) || !j.PickRoute(game, start, startName, end, endName) {
      return;
    }
    let route: array<Vector4>;
    ArrayPush(route, start);
    ArrayPush(route, end);
    let spec = new CBConvoySpec();
    spec.faction = n"Aldecaldos";
    spec.vehicles = MMCaravanCars(MMConvoyFriendly(spec));
    spec.crew = MMAldecaldoCrew();
    spec.route = route;
    spec.startsIn = MMConfig.ConvoyLeadSeconds();   // time to ride to where it sets off, as a job's convoy gives
    spec.speed = MMRoadSpeed(MMConfig.CaravanSpeed());
    spec.hostile = false;
    spec.rams = false;
    spec.leadFlees = false;
    this.m_convoy = CyberbaneAPI.RequestConvoy(game, spec);
    if this.m_convoy <= 0 {
      this.m_convoy = 0;
      return;
    }
    this.m_ambush = 0;
    this.m_nearTicks = 0;
    this.m_ambushNear = false;
    this.m_end = end;
    this.m_pin = MMPin(game, n"CyberbaneMadmax-Pin-Caravan", n"CyberbaneMadmax-PinWhy-Caravan", start, MMGameSeconds(game) + 7200.0);
    MMLog.Info("An Aldecaldo caravan set out.");
  }

  private func Watch(game: GameInstance) -> Void {
    let h = this.m_convoy;
    let outcome = CyberbaneAPI.ConvoyOutcome(game, h);
    let where = CyberbaneAPI.ConvoyWhere(game, h);
    let player = GetPlayer(game);
    let near = IsDefined(player) && Vector4.Distance(player.GetWorldPosition(), where) <= MMConfig.HaulAmbushReach();
    let state = CyberbaneAPI.ConvoyState(game, h);
    if outcome == CBConvoyOutcomeRunning() {
      // Where it is, on paper too: left at its start, the pin stood on an empty road once the caravan had gone.
      if this.m_pin > 0 {
        CyberbaneAPI.MovePin(game, this.m_pin, where);
      }
      if near && state >= CBConvoyDriving() {
        this.m_nearTicks += 1;
      }
      let j = this.jobs;
      if this.m_ambush == 0 && near && state == CBConvoyDriving() && CyberbaneAPI.FactionOn(n"Wraiths") && IsDefined(j) {
        this.m_ambush = RandF() < MMConfig.CaravanAmbushChance() ? j.AmbushAhead(game, where, this.m_end, 3, h, n"Wraiths", MMWraithCrew()) : -1;
      }
      if this.m_ambush > 0 && near {
        this.m_ambushNear = true;
      }
      // The raffen who jumped it are down and the caravan's people still stand: V saw them off.
      if this.m_ambush > 0 && this.m_ambushNear && CyberbaneAPI.GroupAlive(game, this.m_ambush) == 0
         && CyberbaneAPI.ConvoyAlive(game, h) > 0 {
        CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", MMConfig.CaravanSaved(), n"CyberbaneMadmax-History-CaravanSaved");
        if IsDefined(j) {
          j.ConvoyLaw(game, this.m_ambush);
        }
        CyberbaneAPI.ReleaseGroup(game, this.m_ambush);
        this.m_ambush = -1;
      }
      return;
    }
    if outcome == CBConvoyOutcomeArrived() && this.m_nearTicks >= MMConfig.CaravanNearTicks() {
      CyberbaneAPI.AdjustStanding(game, n"Aldecaldos", MMConfig.CaravanRode(), n"CyberbaneMadmax-History-CaravanRode");
    }
    this.Release(game);
  }

  // A caravan that has ended is left to Cyberbane, which takes it off the road once V is away.
  public func Release(game: GameInstance) -> Void {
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
  }
}
