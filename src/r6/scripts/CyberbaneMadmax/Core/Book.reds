module CyberbaneMadmax

// What MADMAX keeps in the save, in books of its own.
//
// Adding or removing a persistent field on a class wipes that class's saved data, so once MADMAX ships these layouts are
// frozen: a new feature gets a new book, never a field here. Nothing of Cyberbane's is ever written by MADMAX except
// through its API, so installing, updating or removing MADMAX never touches Cyberbane's own saved state. No strings are
// saved; nations are positions in the table (Data/Nations.reds), which only ever grows at the end.

// The nations: which playthrough this book belongs to, the head start, the word on the road, and the bands V has reached.
public class MMBook extends ScriptableSystem {
  private persistent let m_seen: Bool;
  // Cyberbane's Start-over count when this book was last in step with it (CyberbaneAPI.PlaythroughEpoch).
  private persistent let m_epoch: Int32;
  private persistent let m_bornApplied: Bool;
  // Kills not yet turned into word on the road, and every one there has been.
  private persistent let m_raffenPending: Int32;
  private persistent let m_bloodPending: Int32;
  private persistent let m_raffenTotal: Int32;
  private persistent let m_bloodTotal: Int32;
  // When the road last talked about it (game seconds), so it does not talk about every fight.
  private persistent let m_raffenTextAt: Float;
  private persistent let m_bloodTextAt: Float;
  // Per nation: the bands V has reached with it, as bits (MMBandBit), so each nation says hello once per band.
  private persistent let m_bands: array<Int32>;

  public static func Get(game: GameInstance) -> ref<MMBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneMadmax.MMBook") as MMBook : null;
  }

  public func Seen() -> Bool { return this.m_seen; }
  public func Epoch() -> Int32 { return this.m_epoch; }

  public func MarkSeen(epoch: Int32) -> Void {
    this.m_seen = true;
    this.m_epoch = epoch;
  }

  // A new playthrough (Start over in Cyberbane): nothing here belongs to it.
  public func ResetFor(epoch: Int32) -> Void {
    this.m_seen = true;
    this.m_epoch = epoch;
    this.m_bornApplied = false;
    this.m_raffenPending = 0;
    this.m_bloodPending = 0;
    this.m_raffenTotal = 0;
    this.m_bloodTotal = 0;
    this.m_raffenTextAt = 0.0;
    this.m_bloodTextAt = 0.0;
    ArrayClear(this.m_bands);
  }

  public func BornApplied() -> Bool { return this.m_bornApplied; }
  public func SetBornApplied() -> Void { this.m_bornApplied = true; }

  public func AddRaffen() -> Void {
    this.m_raffenPending += 1;
    this.m_raffenTotal += 1;
  }

  public func AddBlood() -> Void {
    this.m_bloodPending += 1;
    this.m_bloodTotal += 1;
  }

  public func RaffenPending() -> Int32 { return this.m_raffenPending; }
  public func BloodPending() -> Int32 { return this.m_bloodPending; }
  public func RaffenTotal() -> Int32 { return this.m_raffenTotal; }
  public func BloodTotal() -> Int32 { return this.m_bloodTotal; }

  public func ClearPending() -> Void {
    this.m_raffenPending = 0;
    this.m_bloodPending = 0;
  }

  public func RaffenTextAt() -> Float { return this.m_raffenTextAt; }
  public func BloodTextAt() -> Float { return this.m_bloodTextAt; }
  public func SetRaffenTextAt(t: Float) -> Void { this.m_raffenTextAt = t; }
  public func SetBloodTextAt(t: Float) -> Void { this.m_bloodTextAt = t; }

  private func EnsureBands() -> Void {
    while ArraySize(this.m_bands) < MMNationCount() {
      ArrayPush(this.m_bands, 0);
    }
  }

  public func HasBand(nation: Int32, bit: Int32) -> Bool {
    this.EnsureBands();
    return nation >= 0 && nation < ArraySize(this.m_bands) && (this.m_bands[nation] & bit) != 0;
  }

  public func SetBand(nation: Int32, bit: Int32) -> Void {
    this.EnsureBands();
    if nation >= 0 && nation < ArraySize(this.m_bands) {
      this.m_bands[nation] = this.m_bands[nation] | bit;
    }
  }
}

// The Nomad Code: promises kept and broken, and the Share owed to each nation (nomad.md 7). Its own book, so the jobs that
// make promises (later milestones) never change the nations' book.
public class MMCodeBook extends ScriptableSystem {
  private persistent let m_kept: Int32;
  private persistent let m_failed: Int32;
  private persistent let m_broken: Int32;
  // Per nation, in step: eddies owed, since when (game seconds), and whether the debt has already been counted as a
  // broken promise (once per debt), and when V was last asked for it.
  private persistent let m_owed: array<Int32>;
  private persistent let m_owedSince: array<Float>;
  private persistent let m_owedBroken: array<Bool>;
  private persistent let m_askedAt: array<Float>;

  public static func Get(game: GameInstance) -> ref<MMCodeBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneMadmax.MMCodeBook") as MMCodeBook : null;
  }

  public func Clear() -> Void {
    this.m_kept = 0;
    this.m_failed = 0;
    this.m_broken = 0;
    ArrayClear(this.m_owed);
    ArrayClear(this.m_owedSince);
    ArrayClear(this.m_owedBroken);
    ArrayClear(this.m_askedAt);
  }

  public func Kept() -> Int32 { return this.m_kept; }
  public func Failed() -> Int32 { return this.m_failed; }
  public func Broken() -> Int32 { return this.m_broken; }
  public func AddKept() -> Void { this.m_kept += 1; }
  public func AddFailed() -> Void { this.m_failed += 1; }
  public func AddBroken() -> Void { this.m_broken += 1; }

  // The four arrays grow together, so a read is always in step (the shortest is the count).
  private func Ensure() -> Void {
    while ArraySize(this.m_owed) < MMNationCount() { ArrayPush(this.m_owed, 0); }
    while ArraySize(this.m_owedSince) < MMNationCount() { ArrayPush(this.m_owedSince, 0.0); }
    while ArraySize(this.m_owedBroken) < MMNationCount() { ArrayPush(this.m_owedBroken, false); }
    while ArraySize(this.m_askedAt) < MMNationCount() { ArrayPush(this.m_askedAt, 0.0); }
  }

  private func Ok(nation: Int32) -> Bool {
    this.Ensure();
    return nation >= 0 && nation < ArraySize(this.m_owed) && nation < ArraySize(this.m_owedSince)
        && nation < ArraySize(this.m_owedBroken) && nation < ArraySize(this.m_askedAt);
  }

  public func Owed(nation: Int32) -> Int32 {
    return this.Ok(nation) ? this.m_owed[nation] : 0;
  }

  public func OwedSince(nation: Int32) -> Float {
    return this.Ok(nation) ? this.m_owedSince[nation] : 0.0;
  }

  public func OwedBroken(nation: Int32) -> Bool {
    return this.Ok(nation) && this.m_owedBroken[nation];
  }

  public func AskedAt(nation: Int32) -> Float {
    return this.Ok(nation) ? this.m_askedAt[nation] : 0.0;
  }

  public func SetAskedAt(nation: Int32, t: Float) -> Void {
    if this.Ok(nation) {
      this.m_askedAt[nation] = t;
    }
  }

  // A new debt starts the clock only if there was none: owing more does not buy more time.
  public func AddOwed(nation: Int32, amount: Int32, now: Float) -> Void {
    if !this.Ok(nation) || amount <= 0 {
      return;
    }
    if this.m_owed[nation] <= 0 {
      this.m_owedSince[nation] = now;
      this.m_owedBroken[nation] = false;
      this.m_askedAt[nation] = 0.0;
    }
    this.m_owed[nation] += amount;
  }

  public func Pay(nation: Int32) -> Void {
    if this.Ok(nation) {
      this.m_owed[nation] = 0;
      this.m_owedSince[nation] = 0.0;
      this.m_owedBroken[nation] = false;
      this.m_askedAt[nation] = 0.0;
    }
  }

  public func MarkOwedBroken(nation: Int32) -> Void {
    if this.Ok(nation) {
      this.m_owedBroken[nation] = true;
    }
  }

  public func OwedTotal() -> Int32 {
    let total = 0;
    for v in this.m_owed {
      total += v;
    }
    return total;
  }
}
