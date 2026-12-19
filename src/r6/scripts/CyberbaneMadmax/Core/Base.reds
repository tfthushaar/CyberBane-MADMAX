module CyberbaneMadmax

// CyberBane MADMAX: the part that always compiles.
// Nothing here names a Cyberbane type, so an install without Cyberbane still compiles; the guarded core does the work
// and the bridge hands this session nothing when Cyberbane's API is missing.

public abstract class MMCoreBase extends IScriptable {
  public func Start(game: GameInstance) -> Void {}
  public func Tick(game: GameInstance) -> Void {}
  public func Stop(game: GameInstance) -> Void {}
  // A page of the Nomad Relay site on a computer's browser, and one of its buttons pressed.
  public func SitePage(game: GameInstance, page: Int32) -> ref<MMPage> { return null; }
  public func SiteAction(game: GameInstance, page: Int32, action: Int32) -> Void {}
}

// What a page shows, as data: the same title, lines and buttons a Hub card carries. The site only draws it.
public class MMPage extends IScriptable {
  public let title: String;
  public let subtitle: String;
  public let lines: array<String>;
  public let actions: array<String>;
  // Links out to another site, drawn only where that site is on the same browser.
  public let links: array<String>;
  public let linkTo: array<String>;
}

// The Nomad Relay site's pages.
public func MMPageNations() -> Int32 = 0
public func MMPageRoad() -> Int32 = 1
public func MMPageClans() -> Int32 = 2
public func MMPageCount() -> Int32 = 3

// Lines go to CET's gamelog.log, beside Cyberbane's. English only: they are for bug reports.
public abstract class MMLog {
  public static func Info(message: String) -> Void {
    FTLog(s"[MADMAX] \(message)");
  }
}

// A line the player reads, by its key. The game's own lookup, so Cyberbane's Hub and phone read MADMAX's keys too.
public func MMT(key: CName) -> String {
  let s = GetLocalizedTextByKey(key);
  if StrLen(s) > 0 {
    return s;
  }
  if MMTextsDown() {
    let own = MMOwnText(key);
    if StrLen(own) > 0 {
      return own;
    }
  }
  return NameToString(key);
}

public func MMTf(key: CName, slots: array<String>) -> String {
  let out = MMT(key);
  let i = 0;
  let n = ArraySize(slots);
  while i < n {
    out = StrReplaceAll(out, "{" + IntToString(i) + "}", slots[i]);
    i += 1;
  }
  return out;
}

public func MMPick(keys: array<CName>) -> String {
  let n = ArraySize(keys);
  return n > 0 ? MMT(keys[RandRange(0, n)]) : "";
}

public func MMGameSeconds(game: GameInstance) -> Float {
  let ts = GameInstance.GetTimeSystem(game);
  return IsDefined(ts) ? ts.GetGameTimeStamp() : 0.0;
}

// The clock every MADMAX deadline and pace is kept on: game time, less the time Cyberbane's clocks stood still for the
// story, a scene or V down. Convoys and events keep Cyberbane's own game time, since Cyberbane runs them.
public func MMRoadNow(game: GameInstance) -> Float {
  let clock = MMClockBook.Get(game);
  return MMGameSeconds(game) - (IsDefined(clock) ? clock.Held() : 0.0);
}

// V's lifepath as the game's gamedataLifePath value, or -1 before V is in the world.
public func MMLifePath(game: GameInstance) -> Int32 {
  let player = GetPlayer(game);
  let c = GameInstance.GetScriptableSystemsContainer(game);
  if !IsDefined(player) || !IsDefined(c) {
    return -1;
  }
  let pds = c.Get(n"PlayerDevelopmentSystem") as PlayerDevelopmentSystem;
  if !IsDefined(pds) {
    return -1;
  }
  return EnumInt(pds.GetLifePath(player));
}

// The titles MADMAX gives, through Cyberbane's Titles page. Without Cyberbane's API level 3 there are none.
public class MMTitlesBase extends IScriptable {
  public func Register(game: GameInstance) -> Void {}
  public func Check(game: GameInstance) -> Void {}
}

// The Fire and the dog-soldiers. Without Cyberbane's API level 5 there is neither.
public class MMFireBase extends IScriptable {
  public let jobs: wref<MMJobsBase>;
  public func Start(game: GameInstance) -> Void {}
  public func Stop(game: GameInstance) -> Void {}
  public func Tick(game: GameInstance) -> Void {}
  // A camp V held from a raid: a fire V is welcome at for a while.
  public func CampHeld(game: GameInstance, at: Vector4) -> Void {}
}

// The family and the long road (kin in V's crew, road warlords, the Badlands held). Nothing without API level 6.
public class MMFamilyBase extends IScriptable {
  public let jobs: wref<MMJobsBase>;
  public func Start(game: GameInstance) -> Void {}
  public func Stop(game: GameInstance) -> Void {}
  public func Tick(game: GameInstance) -> Void {}
  public func NoteSignal(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {}
  public func NoteRival(game: GameInstance, rivalId: Int32, kind: CName) -> Void {}
  // One of the Aldecaldos joined V's crew through MADMAX.
  public func KinJoined(game: GameInstance, member: Int32) -> Void {}
  // An answer to one of the family's questions; false when the token isn't one of them.
  public func Answered(game: GameInstance, token: Int32, choice: Int32) -> Bool { return false; }
  // The Fire: whether tonight's has to be lit (a pyre is due), and V among its people.
  public func FireWanted(game: GameInstance) -> Bool { return false; }
  public func AtFire(game: GameInstance, speaker: EntityID) -> Void {}
}

// Lives as long as the game does, across loads: what has to be handed to Cyberbane once a launch.
public class MMLaunch extends ScriptableService {
  public let titlesGiven: Bool;
  // Whether the game hands MADMAX its texts (MMTextsDown): 0 not known yet, 1 it does, 2 it does not. The English
  // package, built when first needed (MMOwnText).
  public let locState: Int32;
  public let englishPack: ref<IScriptable>;

  public static func Get() -> ref<MMLaunch> {
    let c = GameInstance.GetScriptableServiceContainer();
    return IsDefined(c) ? c.GetService(n"CyberbaneMadmax.MMLaunch") as MMLaunch : null;
  }
}

public class MMTickCallback extends DelayCallback {
  public let game: GameInstance;
  public let generation: Int32;

  public func Call() -> Void {
    let sys = MMSystem.Get(this.game);
    if IsDefined(sys) {
      sys.OnTick(this.generation);
    }
  }
}

// The session: settings, the core, and a tick every couple of seconds while V is in the world. The tick only keeps books
// and asks Cyberbane for things; Cyberbane decides whether anything happens in the world.
public class MMSystem extends ScriptableSystem {
  private let m_core: ref<MMCoreBase>;
  private let m_settings: ref<MMSettings>;
  private let m_generation: Int32;
  private let m_playerCb: Uint32;
  private let m_started: Bool;
  // The road clock's last look: when, and whether Cyberbane's clocks were held then.
  private let m_clockAt: Float;
  private let m_clockWasHeld: Bool;
  // The last unasked-for offer or question MADMAX sent this session (road time).
  private let m_offerAt: Float;

  public static func Get(game: GameInstance) -> ref<MMSystem> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneMadmax.MMSystem") as MMSystem : null;
  }

  // At most one unasked-for offer an in-game hour from all of MADMAX, whoever is asking: a job, a reminder of the Share,
  // the clan's errand for the crew, a place in V's crew. Answers to what V did (a black box, a wreck to hold, a blood
  // price) are not offers.
  public func MayOffer(game: GameInstance) -> Bool {
    let now = MMRoadNow(game);
    return this.m_offerAt <= 0.0 || now < this.m_offerAt || now - this.m_offerAt >= MMConfig.OfferGapSeconds();
  }

  public func NoteOffer(game: GameInstance) -> Void {
    this.m_offerAt = MMRoadNow(game);
  }

  public func Core() -> ref<MMCoreBase> {
    return this.m_core;
  }

  public func Settings() -> ref<MMSettings> {
    if !IsDefined(this.m_settings) {
      this.m_settings = new MMSettings();
    }
    return this.m_settings;
  }

  private func OnAttach() -> Void {
    this.m_settings = new MMSettings();
    MMSettingsListen(this.m_settings);
    let ps = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(ps) {
      this.m_playerCb = ps.RegisterPlayerPuppetAttachedCallback(this, n"OnMMPlayerAttached");
    }
  }

  private func OnDetach() -> Void {
    let game = this.GetGameInstance();
    this.m_generation += 1;   // a tick already queued finds itself stale and stops
    if IsDefined(this.m_core) {
      this.m_core.Stop(game);
    }
    this.m_core = null;
    this.m_started = false;
    MMSettingsUnlisten(this.m_settings);
    let ps = GameInstance.GetPlayerSystem(game);
    if IsDefined(ps) && this.m_playerCb != 0u {
      ps.UnregisterPlayerPuppetAttachedCallback(this.m_playerCb);
    }
    this.m_playerCb = 0u;
  }

  // V can be attached more than once in a session (a replacer, Johnny); the session starts once.
  private func OnMMPlayerAttached(player: ref<GameObject>) -> Void {
    if this.m_started {
      return;
    }
    let game = this.GetGameInstance();
    this.m_core = MMMakeCore();
    if !IsDefined(this.m_core) {
      MMLog.Info(s"MADMAX \(MMVersion()): Cyberbane's extension API (Cyberbane 2.7.4 or later) is not installed, so MADMAX does nothing.");
      return;
    }
    this.m_started = true;
    this.m_core.Start(game);
    this.m_generation += 1;
    this.ScheduleTick();
  }

  private func ScheduleTick() -> Void {
    let ds = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    let cb = new MMTickCallback();
    cb.game = this.GetGameInstance();
    cb.generation = this.m_generation;
    ds.DelayCallback(cb, MMConfig.TickSeconds(), false);
  }

  public func OnTick(generation: Int32) -> Void {
    if generation != this.m_generation || !IsDefined(this.m_core) {
      return;
    }
    let game = this.GetGameInstance();
    this.ClockTick(game);
    if this.Settings().enabled && IsDefined(GetPlayer(game)) {
      this.m_core.Tick(game);
    }
    this.ScheduleTick();
  }

  // Game time that passed while Cyberbane's clocks stood still, held on either side of it, comes off the road clock.
  private func ClockTick(game: GameInstance) -> Void {
    let now = MMGameSeconds(game);
    let held = MMClockHeld(game);
    let clock = MMClockBook.Get(game);
    if this.m_clockAt > 0.0 && now > this.m_clockAt && (held || this.m_clockWasHeld) && IsDefined(clock) {
      clock.AddHeld(now - this.m_clockAt);
    }
    this.m_clockAt = now;
    this.m_clockWasHeld = held;
  }
}
