module CyberbaneMadmax

// The clans' book: blood prices, ransoms, the lifepath threads, kinship and the cold shoulder.
// Its own book, so the nations', the Code's and the job's books keep their shape.

public class MMClanBook extends ScriptableSystem {
  // A blood price waiting for V's answer: how many lives, what it costs, and when it was opened (road time, 0 for none).
  private persistent let m_bloodLives: Int32;
  private persistent let m_bloodPrice: Int32;
  private persistent let m_bloodAt: Float;
  // When each blood price was opened, to tell a second one inside a month (no price then, only the grudge).
  private persistent let m_bloodTimes: array<Float>;
  // Ransoms V has paid: the raffen come back sooner for a payer.
  private persistent let m_ransomsPaid: Int32;
  // A Nomad V's Bakker thread, step by step (0 none yet), and whether a Corpo V has had the nations' cold first word.
  private persistent let m_bakkerStep: Int32;
  private persistent let m_coldSent: Bool;
  // The Aldecaldos named V kin, and whether one of them has been offered a place in V's crew.
  private persistent let m_kin: Bool;
  private persistent let m_kinOffered: Bool;
  // Wraith Rivals V ended with V's own hand.
  private persistent let m_raffenEnded: Int32;
  // The cold shoulder while V works for a corporation: Cyberbane's handles for the nations' layers, and when they run out
  // (game time). Kept so a layer can be taken off after a load.
  private persistent let m_coldLayers: array<Int32>;
  private persistent let m_coldUntil: Float;
  // Which nations are cold (a bit each, by their position), so a load neither repeats the word nor loses it.
  private persistent let m_coldMask: Int32;
  // A camp V held from a raid: its fire welcomes V until then (road time; 0 for none).
  private persistent let m_fireX: Float;
  private persistent let m_fireY: Float;
  private persistent let m_fireZ: Float;
  private persistent let m_fireUntil: Float;
  // Priced questions MADMAX has asked and nobody has answered yet: the token and what Cyberbane takes for the first
  // answer. Cyberbane takes it the moment V answers, so a price taken for something already settled is paid back.
  private persistent let m_askTokens: array<Int32>;
  private persistent let m_askPrices: array<Int32>;

  public static func Get(game: GameInstance) -> ref<MMClanBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneMadmax.MMClanBook") as MMClanBook : null;
  }

  public func Clear() -> Void {
    this.CloseBlood();
    ArrayClear(this.m_bloodTimes);
    this.m_ransomsPaid = 0;
    this.m_bakkerStep = 0;
    this.m_coldSent = false;
    this.m_kin = false;
    this.m_kinOffered = false;
    this.m_raffenEnded = 0;
    this.ClearCold();   // Cyberbane drops every layer when it starts over
    ArrayClear(this.m_askTokens);
    ArrayClear(this.m_askPrices);
    this.m_fireUntil = 0.0;
  }

  public func BloodOpen() -> Bool { return this.m_bloodAt > 0.0 && this.m_bloodPrice > 0; }
  public func BloodLives() -> Int32 { return this.m_bloodLives; }
  public func BloodPriceOpen() -> Int32 { return this.m_bloodPrice; }
  public func BloodAt() -> Float { return this.m_bloodAt; }

  public func OpenBlood(lives: Int32, price: Int32, now: Float) -> Void {
    this.m_bloodLives = lives;
    this.m_bloodPrice = price;
    this.m_bloodAt = now;
    ArrayPush(this.m_bloodTimes, now);
  }

  public func CloseBlood() -> Void {
    this.m_bloodLives = 0;
    this.m_bloodPrice = 0;
    this.m_bloodAt = 0.0;
  }

  // Blood prices opened since a given time.
  public func BloodSince(t: Float) -> Int32 {
    let n = 0;
    for at in this.m_bloodTimes {
      if at >= t {
        n += 1;
      }
    }
    return n;
  }

  public func RansomsPaid() -> Int32 { return this.m_ransomsPaid; }
  public func AddRansomPaid() -> Void { this.m_ransomsPaid += 1; }
  public func BakkerStep() -> Int32 { return this.m_bakkerStep; }
  public func SetBakkerStep(s: Int32) -> Void { this.m_bakkerStep = s; }
  public func ColdSent() -> Bool { return this.m_coldSent; }
  public func SetColdSent() -> Void { this.m_coldSent = true; }

  public func Kin() -> Bool { return this.m_kin; }
  public func SetKin() -> Void { this.m_kin = true; }
  public func KinOffered() -> Bool { return this.m_kinOffered; }
  public func SetKinOffered() -> Void { this.m_kinOffered = true; }
  public func ClearKinOffered() -> Void { this.m_kinOffered = false; }
  public func RaffenEnded() -> Int32 { return this.m_raffenEnded; }
  public func AddRaffenEnded() -> Void { this.m_raffenEnded += 1; }

  public func ColdLayers() -> array<Int32> { return this.m_coldLayers; }
  public func ColdUntil() -> Float { return this.m_coldUntil; }

  public func ColdMask() -> Int32 { return this.m_coldMask; }

  public func SetCold(handles: array<Int32>, until: Float, mask: Int32) -> Void {
    this.m_coldLayers = handles;
    this.m_coldUntil = until;
    this.m_coldMask = mask;
  }

  public func ClearCold() -> Void {
    ArrayClear(this.m_coldLayers);
    this.m_coldUntil = 0.0;
    this.m_coldMask = 0;
  }

  public func FireUntil() -> Float { return this.m_fireUntil; }
  public func FireAt() -> Vector4 { return new Vector4(this.m_fireX, this.m_fireY, this.m_fireZ, 1.0); }

  public func SetFire(at: Vector4, until: Float) -> Void {
    this.m_fireX = at.X;
    this.m_fireY = at.Y;
    this.m_fireZ = at.Z;
    this.m_fireUntil = until;
  }

  // A priced question asked: a later one with the same token replaces it, and only the last few are kept.
  public func NoteAsk(token: Int32, price: Int32) -> Void {
    this.TakeAsk(token);
    if price <= 0 {
      return;
    }
    ArrayPush(this.m_askTokens, token);
    ArrayPush(this.m_askPrices, price);
    while ArraySize(this.m_askTokens) > 16 && ArraySize(this.m_askPrices) > 0 {
      ArrayErase(this.m_askTokens, 0);
      ArrayErase(this.m_askPrices, 0);
    }
  }

  // What the question with this token cost, forgotten now that it is answered; 0 when it was free or unknown.
  public func TakeAsk(token: Int32) -> Int32 {
    let n = Min(ArraySize(this.m_askTokens), ArraySize(this.m_askPrices));
    let i = 0;
    while i < n {
      if this.m_askTokens[i] == token {
        let price = this.m_askPrices[i];
        ArrayErase(this.m_askTokens, i);
        ArrayErase(this.m_askPrices, i);
        return price;
      }
      i += 1;
    }
    return 0;
  }
}
