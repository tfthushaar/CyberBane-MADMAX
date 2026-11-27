module CyberbaneMadmax

@if(ModuleExists("BrowserExtension.System"))
import BrowserExtension.System.*

// The one place the always-compiled half meets the guarded half.
// Each function comes as a pair, the real one when its module is in the build and a stand-in when it isn't, so the
// caller compiles either way. A stand-in that has to name a Cyberbane type is kept to builds that have one.

@if(ModuleExists("Cyberbane.Api"))
public func MMMakeCore() -> ref<MMCoreBase> {
  return new MMCore();
}

@if(!ModuleExists("Cyberbane.Api"))
public func MMMakeCore() -> ref<MMCoreBase> {
  return null;
}

// The road's work needs API level 2: its tick, places, sides, vehicles and loot.
@if(ModuleExists("Cyberbane.Api2"))
public func MMMakeJobs() -> ref<MMJobsBase> {
  return new MMJobs();
}

@if(!ModuleExists("Cyberbane.Api2"))
public func MMMakeJobs() -> ref<MMJobsBase> {
  return null;
}

// ---- API level 3 ----------------------------------------------------------------------------------------------------

// Whether this build has Cyberbane's level 3, for the few choices that differ by more than one call.
@if(ModuleExists("Cyberbane.Api3"))
public func MMLevel3() -> Bool = true

@if(!ModuleExists("Cyberbane.Api3"))
public func MMLevel3() -> Bool = false

// Signals to the rest of the family. Without level 3 nothing is sent.
@if(ModuleExists("Cyberbane.Api3"))
public func MMEmit(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
  CyberbaneAPI.Emit(game, name, faction, value);
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMEmit(game: GameInstance, name: CName, faction: CName, value: Int32) -> Void {
}

// Cyberbane's own clocks stand still: a load or a menu, the story on stage, V down.
@if(ModuleExists("Cyberbane.Api3"))
public func MMClockHeld(game: GameInstance) -> Bool {
  return CyberbaneAPI.ClockHeld(game);
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMClockHeld(game: GameInstance) -> Bool {
  return false;
}

// Where V is, as the game's district name ("Badlands_BiotechnicaFlats"); n"" when nobody can say.
@if(ModuleExists("Cyberbane.Api3"))
public func MMPlaceId(game: GameInstance) -> CName {
  return CyberbaneAPI.PlaceId(game);
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMPlaceId(game: GameInstance) -> CName {
  return n"";
}

// Fast-travel points filed under one of the game's districts (or one inside it), between two distances from V.
@if(ModuleExists("Cyberbane.Api3"))
public func MMFindPlacesIn(game: GameInstance, placeId: CName, minD: Float, maxD: Float, out positions: array<Vector4>,
                           out names: array<String>) -> Int32 {
  return CyberbaneAPI.FindPlacesIn(game, placeId, minD, maxD, positions, names);
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMFindPlacesIn(game: GameInstance, placeId: CName, minD: Float, maxD: Float, out positions: array<Vector4>,
                           out names: array<String>) -> Int32 {
  ArrayClear(positions);
  ArrayClear(names);
  return 0;
}

// Whether a faction id is registered: 1 yes, 0 no, -1 when Cyberbane can't say (the caller then asks another way).
@if(ModuleExists("Cyberbane.Api3"))
public func MMFactionKnown(id: CName) -> Int32 {
  return CyberbaneAPI.FactionRegistered(id) ? 1 : 0;
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMFactionKnown(id: CName) -> Int32 {
  return -1;
}

// Out in a sandstorm. Cyberbane reads it the same way MADMAX always has: the game's Sandstorm effect on V, never an NPC.
@if(ModuleExists("Cyberbane.Api3"))
public func MMInSandstorm(game: GameInstance) -> Bool {
  return CyberbaneAPI.IsSandstorm(game);
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMInSandstorm(game: GameInstance) -> Bool {
  let player = GetPlayer(game);
  return IsDefined(player) && StatusEffectHelper.HasStatusEffectWithTagConst(player, n"Sandstorm");
}

// An event with a window of its own: 1 set, 0 refused, -1 when only the older start is there.
@if(ModuleExists("Cyberbane.Api3"))
public func MMStartEventFor(game: GameInstance, kind: CName, side: CName, at: Vector4, lead: Float, sender: CName,
                            window: Float) -> Int32 {
  return CyberbaneAPI.StartEventFromFor(game, kind, side, at, lead, sender, window) ? 1 : 0;
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMStartEventFor(game: GameInstance, kind: CName, side: CName, at: Vector4, lead: Float, sender: CName,
                            window: Float) -> Int32 {
  return -1;
}

// MADMAX's own event, ended now. Without level 3 it runs until its window closes.
@if(ModuleExists("Cyberbane.Api3"))
public func MMEndEvent(game: GameInstance, kind: CName) -> Bool {
  return CyberbaneAPI.EndEvent(game, kind);
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMEndEvent(game: GameInstance, kind: CName) -> Bool {
  return false;
}

@if(ModuleExists("Cyberbane.Api3"))
public func MMEventSlotBusy(game: GameInstance) -> Bool {
  return CyberbaneAPI.EventSlotBusy(game);
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMEventSlotBusy(game: GameInstance) -> Bool {
  return false;
}

// How a faction acts towards V, moved for a while without touching what V earned. A handle, or 0.
@if(ModuleExists("Cyberbane.Api3"))
public func MMAddLayer(game: GameInstance, faction: CName, delta: Float, until: Float, reasonKey: CName) -> Int32 {
  return CyberbaneAPI.AddPostureLayer(game, faction, delta, until, reasonKey);
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMAddLayer(game: GameInstance, faction: CName, delta: Float, until: Float, reasonKey: CName) -> Int32 {
  return 0;
}

@if(ModuleExists("Cyberbane.Api3"))
public func MMRemoveLayer(game: GameInstance, handle: Int32) -> Void {
  CyberbaneAPI.RemovePostureLayer(game, handle);
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMRemoveLayer(game: GameInstance, handle: Int32) -> Void {
}

// The titles MADMAX gives: registered once a launch, unlocked by Cyberbane on MADMAX's word.
@if(ModuleExists("Cyberbane.Api3"))
public func MMMakeTitles() -> ref<MMTitlesBase> {
  return new MMTitles();
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMMakeTitles() -> ref<MMTitlesBase> {
  return new MMTitlesBase();
}

// A convoy on V's side: its escorts defend it in a fight instead of being turned on V. False where that can't be had,
// so the caller sends a single car.
@if(ModuleExists("Cyberbane.Api3"))
public func MMConvoyFriendly(spec: ref<CBConvoySpec>) -> Bool {
  spec.friendly = true;
  return true;
}

@if(ModuleExists("Cyberbane.Api") && !ModuleExists("Cyberbane.Api3"))
public func MMConvoyFriendly(spec: ref<CBConvoySpec>) -> Bool {
  return false;
}

// Where a card sits among the add-ons' cards on the Gangs page: Cyberbane's gangs, then MADMAX's, then Corpo's.
@if(ModuleExists("Cyberbane.Api3"))
public func MMCardOrder(card: ref<CBHubCardSpec>, order: Int32) -> Void {
  card.order = order;
}

@if(ModuleExists("Cyberbane.Api") && !ModuleExists("Cyberbane.Api3"))
public func MMCardOrder(card: ref<CBHubCardSpec>, order: Int32) -> Void {
}

// ---- API level 4 ----------------------------------------------------------------------------------------------------

// Why this person can't join V's crew now, "" when they can.
@if(ModuleExists("Cyberbane.Api4"))
public func MMCrewJoinBlocked(game: GameInstance, record: TweakDBID) -> String {
  return CyberbaneAPI.CrewJoinBlocked(game, record);
}

@if(!ModuleExists("Cyberbane.Api4"))
public func MMCrewJoinBlocked(game: GameInstance, record: TweakDBID) -> String {
  return "Cyberbane 2.8.2 or later is needed for this";
}

// One of the family into V's crew, as one of Cyberbane's own members. Their id, or 0.
@if(ModuleExists("Cyberbane.Api4"))
public func MMJoinCrew(game: GameInstance, record: TweakDBID, name: String, loyalty: Int32) -> Int32 {
  return CyberbaneAPI.JoinCrew(game, record, n"", name, n"CyberbaneMadmax", loyalty);
}

@if(!ModuleExists("Cyberbane.Api4"))
public func MMJoinCrew(game: GameInstance, record: TweakDBID, name: String, loyalty: Int32) -> Int32 {
  return 0;
}

// ---- Browser Extension Framework ----------------------------------------------------------------------------------

// The Nomad Relay site is on every computer's browser: the Hub then keeps only what V needs on the road.
@if(ModuleExists("Cyberbane.Api") && ModuleExists("BrowserExtension.System"))
public func MMSiteOn(game: GameInstance) -> Bool {
  let c = GameInstance.GetScriptableSystemsContainer(game);
  let sys = IsDefined(c) ? c.Get(n"BrowserExtension.System.BrowserExtensionSystem") as BrowserExtensionSystem : null;
  return IsDefined(sys) && sys.IsEnabled();
}

@if(ModuleExists("Cyberbane.Api") && !ModuleExists("BrowserExtension.System"))
public func MMSiteOn(game: GameInstance) -> Bool {
  return false;
}

// ---- Mod Settings ---------------------------------------------------------------------------------------------------

@if(ModuleExists("ModSettingsModule"))
public func MMSettingsListen(s: ref<IScriptable>) -> Void {
  if IsDefined(s) {
    ModSettings.RegisterListenerToClass(s);
    ModSettings.RegisterListenerToModifications(s);
  }
}

@if(!ModuleExists("ModSettingsModule"))
public func MMSettingsListen(s: ref<IScriptable>) -> Void {
}

@if(ModuleExists("ModSettingsModule"))
public func MMSettingsUnlisten(s: ref<IScriptable>) -> Void {
  if IsDefined(s) {
    ModSettings.UnregisterListenerToClass(s);
    ModSettings.UnregisterListenerToModifications(s);
  }
}

@if(!ModuleExists("ModSettingsModule"))
public func MMSettingsUnlisten(s: ref<IScriptable>) -> Void {
}
