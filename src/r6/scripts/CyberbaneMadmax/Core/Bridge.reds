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

// ---- API level 5 ----------------------------------------------------------------------------------------------------

// Takes back an open question in a contact's thread, so a late answer neither shows nor costs anything. False when it
// can't (no such question waiting, or no level 5): the price kept for it then pays V back if V answers anyway.
@if(ModuleExists("Cyberbane.Api5"))
public func MMWithdrawAsk(game: GameInstance, sender: CName, token: Int32) -> Bool {
  return CyberbaneAPI.WithdrawAsk(game, sender, token);
}

@if(!ModuleExists("Cyberbane.Api5"))
public func MMWithdrawAsk(game: GameInstance, sender: CName, token: Int32) -> Bool {
  return false;
}

// A faction kept off the Gangs list (MADMAX shows its nations on the Nomad Relay instead), or put back. Session only.
@if(ModuleExists("Cyberbane.Api5"))
public func MMSetListed(game: GameInstance, id: CName, listed: Bool) -> Void {
  CyberbaneAPI.SetFactionListed(game, id, listed);
}

@if(!ModuleExists("Cyberbane.Api5"))
public func MMSetListed(game: GameInstance, id: CName, listed: Bool) -> Void {
}

// Whether this build can send somebody walking with V (level 5), for work that needs it.
@if(ModuleExists("Cyberbane.Api5"))
public func MMEscortsOn() -> Bool = true

@if(!ModuleExists("Cyberbane.Api5"))
public func MMEscortsOn() -> Bool = false

// One person walking with V on V's side: the group's handle, or 0.
@if(ModuleExists("Cyberbane.Api5"))
public func MMRequestEscort(game: GameInstance, record: TweakDBID, untilFightEnds: Bool) -> Int32 {
  return CyberbaneAPI.RequestEscort(game, record, untilFightEnds);
}

@if(!ModuleExists("Cyberbane.Api5"))
public func MMRequestEscort(game: GameInstance, record: TweakDBID, untilFightEnds: Bool) -> Int32 {
  return 0;
}

@if(ModuleExists("Cyberbane.Api5"))
public func MMEscortActive(game: GameInstance, handle: Int32) -> Bool {
  return handle > 0 && CyberbaneAPI.EscortActive(game, handle);
}

@if(!ModuleExists("Cyberbane.Api5"))
public func MMEscortActive(game: GameInstance, handle: Int32) -> Bool {
  return false;
}

@if(ModuleExists("Cyberbane.Api5"))
public func MMReleaseEscort(game: GameInstance, handle: Int32) -> Void {
  if handle > 0 {
    CyberbaneAPI.ReleaseEscort(game, handle);
  }
}

@if(!ModuleExists("Cyberbane.Api5"))
public func MMReleaseEscort(game: GameInstance, handle: Int32) -> Void {
}

// The Fire: Aldecaldos at a road camp at night, with lines of MADMAX's in street talk with them.
@if(ModuleExists("Cyberbane.Api5"))
public func MMMakeFire() -> ref<MMFireBase> {
  return new MMFire();
}

@if(!ModuleExists("Cyberbane.Api5"))
public func MMMakeFire() -> ref<MMFireBase> {
  return new MMFireBase();
}

// ---- API level 6 ----------------------------------------------------------------------------------------------------

// The family and the long road: kin in V's crew, road warlords, the Badlands held.
@if(ModuleExists("Cyberbane.Api6"))
public func MMMakeFamily() -> ref<MMFamilyBase> {
  return new MMFamily();
}

@if(!ModuleExists("Cyberbane.Api6"))
public func MMMakeFamily() -> ref<MMFamilyBase> {
  return new MMFamilyBase();
}

// Goods V carries and sells through Cyberbane's talk, owned by whoever lost them. False where that can't be had.
@if(ModuleExists("Cyberbane.Api6"))
public func MMGiveGoods(game: GameInstance, owner: CName, worth: Int32) -> Bool {
  return IsNameValid(owner) && CyberbaneAPI.GiveGoods(game, owner, worth);
}

@if(!ModuleExists("Cyberbane.Api6"))
public func MMGiveGoods(game: GameInstance, owner: CName, worth: Int32) -> Bool {
  return false;
}

// Of these bodies, how many were V's kills somebody saw (Cyberbane's kill report); 0 where it can't say.
@if(ModuleExists("Cyberbane.Api6"))
public func MMWitnessedKills(game: GameInstance, bodies: array<EntityID>) -> Int32 {
  let n = 0;
  for body in bodies {
    let witnessed: Bool;
    let stealth: Bool;
    let lethal: Bool;
    let method: Int32;
    if CyberbaneAPI.KillReport(game, body, witnessed, stealth, lethal, method) && witnessed && lethal {
      n += 1;
    }
  }
  return n;
}

@if(!ModuleExists("Cyberbane.Api6"))
public func MMWitnessedKills(game: GameInstance, bodies: array<EntityID>) -> Int32 {
  return 0;
}

// A story the street tells, kept in the History.
@if(ModuleExists("Cyberbane.Api6"))
public func MMHeadline(game: GameInstance, key: CName, faction: CName) -> Bool {
  return CyberbaneAPI.FileHeadline(game, key, faction);
}

@if(!ModuleExists("Cyberbane.Api6"))
public func MMHeadline(game: GameInstance, key: CName, faction: CName) -> Bool {
  return false;
}

// A line said out loud by somebody in the world.
@if(ModuleExists("Cyberbane.Api6"))
public func MMSayAloud(game: GameInstance, speaker: EntityID, text: String) -> Bool {
  return CyberbaneAPI.SayAloud(game, speaker, text);
}

@if(!ModuleExists("Cyberbane.Api6"))
public func MMSayAloud(game: GameInstance, speaker: EntityID, text: String) -> Bool {
  return false;
}

// What the people of a district think of V, 0 to 100; -1 where Cyberbane can't say.
@if(ModuleExists("Cyberbane.Api6"))
public func MMEsteem(game: GameInstance, district: CName) -> Float {
  return CyberbaneAPI.Esteem(game, district);
}

@if(!ModuleExists("Cyberbane.Api6"))
public func MMEsteem(game: GameInstance, district: CName) -> Float {
  return -1.0;
}

// A map pin that says what it is and why it is there, as Cyberbane's own pins do from 2.9.0; its name alone before that.
@if(ModuleExists("Cyberbane.Api6"))
public func MMPin(game: GameInstance, captionKey: CName, lineKey: CName, pos: Vector4, until: Float) -> Int32 {
  return CyberbaneAPI.PinPlaceWith(game, captionKey, lineKey, pos, until);
}

@if(ModuleExists("Cyberbane.Api") && !ModuleExists("Cyberbane.Api6"))
public func MMPin(game: GameInstance, captionKey: CName, lineKey: CName, pos: Vector4, until: Float) -> Int32 {
  return CyberbaneAPI.PinPlace(game, captionKey, pos, until);
}

// One of MADMAX's people on Cyberbane's health bar while V fights them, under their own name.
@if(ModuleExists("Cyberbane.Api6"))
public func MMTrackOnBar(game: GameInstance, body: EntityID) -> Bool {
  return CyberbaneAPI.TrackOnBar(game, body, n"");
}

@if(!ModuleExists("Cyberbane.Api6"))
public func MMTrackOnBar(game: GameInstance, body: EntityID) -> Bool {
  return false;
}

// The story has the stage (a quest scene, V down, a load): MADMAX starts nothing unasked, as Cyberbane keeps quiet in
// quests. What is already under way goes on.
@if(ModuleExists("Cyberbane.Api3"))
public func MMStoryHolds(game: GameInstance) -> Bool {
  return CyberbaneAPI.ClockHeld(game);
}

@if(!ModuleExists("Cyberbane.Api3"))
public func MMStoryHolds(game: GameInstance) -> Bool {
  return false;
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

// Pay for work on the road, by the player's "How much Cyberbane pays" where Cyberbane can apply it. What is handed back
// to V (a refund) goes through MMPay as it was.
@if(ModuleExists("Cyberbane.Api6"))
public func MMReward(game: GameInstance, amount: Int32) -> Void {
  CyberbaneAPI.PayV(game, amount);
}
@if(!ModuleExists("Cyberbane.Api6"))
public func MMReward(game: GameInstance, amount: Int32) -> Void {
  MMPay(game, amount);
}

// A convoy's speed in metres a second. Cyberbane before 2.8.1 moves it by the game's clock, about eight times faster, and
// it was gone before anybody could meet it.
@if(ModuleExists("Cyberbane.Api3"))
public func MMRoadSpeed(speed: Float) -> Float = speed
@if(!ModuleExists("Cyberbane.Api3"))
public func MMRoadSpeed(speed: Float) -> Float = speed / 8.0

// The Aldecaldos' offer to ride with V is no longer waiting for an answer (a load, another question in its place): put
// again later. Only while it was open: a no stays a no.
public func MMKinQuestionGone(game: GameInstance) -> Void {
  let clan = MMClanBook.Get(game);
  if IsDefined(clan) && clan.TakeAsk(MMTokenKin()) > 0 {
    clan.ClearKinOffered();
  }
}

// The corporation a whistleblower ran from, kept over a load in the clan book's list of open matters.
func MMExodusFactions() -> array<CName> {
  let out: array<CName> = [n"Militech", n"Arasaka", n"KangTao", n"Biotechnica", n"Petrochem"];
  return out;
}

public func MMKeepExodus(game: GameInstance, faction: CName) -> Void {
  let clan = MMClanBook.Get(game);
  let all = MMExodusFactions();
  if IsDefined(clan) {
    clan.NoteAsk(990001, ArrayFindFirst(all, faction) + 1);   // 0 forgets it
  }
}

public func MMKeptExodus(game: GameInstance) -> CName {
  let clan = MMClanBook.Get(game);
  let all = MMExodusFactions();
  let i = IsDefined(clan) ? clan.TakeAsk(990001) : 0;
  if i <= 0 || i > ArraySize(all) {
    return n"";
  }
  clan.NoteAsk(990001, i);
  return all[i - 1];
}

// What V earned with a faction (Cyberbane API level 7), for anything kept for good. On an older Cyberbane the standing it
// acts on (`acting`, read by the caller) stands in.
@if(ModuleExists("Cyberbane.Api7"))
public func MMEarnedStanding(game: GameInstance, faction: CName, acting: Float) -> Float {
  return CyberbaneAPI.EarnedStanding(game, faction);
}

@if(!ModuleExists("Cyberbane.Api7"))
public func MMEarnedStanding(game: GameInstance, faction: CName, acting: Float) -> Float {
  return acting;
}

// A page of the guide on Cyberbane's Hub (API level 8), under MADMAX's chapter, with a button to `card` (n"" for none).
@if(ModuleExists("Cyberbane.Api8"))
public func MMGuidePage(game: GameInstance, nameKey: CName, textKey: CName, card: CName) -> Void {
  CyberbaneAPI.AddGuidePage(game, n"CyberbaneMadmax-Guide-Chapter", nameKey, textKey, card);
}

@if(!ModuleExists("Cyberbane.Api8"))
public func MMGuidePage(game: GameInstance, nameKey: CName, textKey: CName, card: CName) -> Void {
}
