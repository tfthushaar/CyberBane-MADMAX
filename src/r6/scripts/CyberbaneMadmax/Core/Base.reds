module CyberbaneMadmax

// CyberBane MADMAX - Nomad Expansion: the part that always compiles.
//
// MADMAX is an add-on to Cyberbane and talks to it only through Cyberbane's extension API (README, "For mod authors").
// redscript compiles every installed mod together, so a reference to Cyberbane's API on an install without it would stop
// every script mod from loading. Everything that names a Cyberbane type therefore lives in classes guarded by
// @if(ModuleExists("Cyberbane.Api")) (Core/Core.reds). What is here names none of them: the system that owns the session
// and its tick, the base class the guarded core extends, the log and the text lookup. Without Cyberbane, MMMakeCore hands
// back nothing (Core/Bridge.reds), the system never ticks, and MADMAX does nothing at all.

// What the guarded core does with a session. The base does nothing, so a build without Cyberbane has nothing to run.
public abstract class MMCoreBase extends IScriptable {
  public func Start(game: GameInstance) -> Void {}
  public func Tick(game: GameInstance) -> Void {}
  public func Stop(game: GameInstance) -> Void {}
}

// Log lines reach bin\x64\plugins\cyber_engine_tweaks\gamelog.log wherever Cyber Engine Tweaks is installed, beside
// Cyberbane's own. English only: they are for bug reports.
public abstract class MMLog {
  public static func Info(message: String) -> Void {
    FTLog(s"[MADMAX] \(message)");
  }
}

// A line the player reads, by its key (Localization/en-us/English.reds). The game's own lookup, which Codeware fills from
// every mod's provider, so Cyberbane's Hub, History and phone read MADMAX's keys the same way.
public func MMT(key: CName) -> String {
  let s = GetLocalizedTextByKey(key);
  return StrLen(s) > 0 ? s : NameToString(key);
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

// One of several lines, by a roll.
public func MMPick(keys: array<CName>) -> String {
  let n = ArraySize(keys);
  return n > 0 ? MMT(keys[RandRange(0, n)]) : "";
}

public func MMGameSeconds(game: GameInstance) -> Float {
  let ts = GameInstance.GetTimeSystem(game);
  return IsDefined(ts) ? ts.GetGameTimeStamp() : 0.0;
}

// V's lifepath, the game's gamedataLifePath value, or -1 before V is in the world. The game's own question
// (PlayerDevelopmentSystem.GetLifePath), the one Cyberbane asks for its head start.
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

// The session: settings, the core, and a tick every couple of seconds while V is in the world.
//
// The tick only keeps books and asks Cyberbane for things; Cyberbane decides whether and when anything happens in the world
// (its gates, its room, its tick). So the tick has no world-state gate of its own beyond V being there.
public class MMSystem extends ScriptableSystem {
  private let m_core: ref<MMCoreBase>;
  private let m_settings: ref<MMSettings>;
  private let m_generation: Int32;
  private let m_playerCb: Uint32;
  private let m_started: Bool;

  public static func Get(game: GameInstance) -> ref<MMSystem> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneMadmax.MMSystem") as MMSystem : null;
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

  // V can be attached more than once in a session (a scene's replacer, Johnny); the session starts once.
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
    if this.Settings().enabled && IsDefined(GetPlayer(game)) {
      this.m_core.Tick(game);
    }
    this.ScheduleTick();
  }
}
