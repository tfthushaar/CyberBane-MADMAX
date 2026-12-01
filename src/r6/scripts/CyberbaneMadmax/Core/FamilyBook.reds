module CyberbaneMadmax

// The family's book: road warlords and their tolls, the clan's errands for V's crew, a pyre owed, offers made for kin,
// and the road's word when V comes out. Its own book, so every older book keeps its shape. Times are road time.

public class MMFamilyBook extends ScriptableSystem {
  // The warlord holding a toll now (Cyberbane's Rival id, 0 for none), when the next may set up, and tolls V broke.
  private persistent let m_warlord: Int32;
  // When the warlord's week ends (game time, as Cyberbane holds it).
  private persistent let m_warlordUntil: Float;
  private persistent let m_nextWarlordAt: Float;
  private persistent let m_tollsBroken: Int32;
  // The next time a nation may ask for one of V's crew, and the nation whose question waits (its index plus one).
  private persistent let m_crewAskAt: Float;
  private persistent let m_crewAsking: Int32;
  // A pyre for kin who fell in V's crew: due by then (0 for none).
  private persistent let m_pyreDue: Float;
  // The next offer a corporation makes for kin in V's crew, and the last time the road said V was out.
  private persistent let m_headhuntAt: Float;
  private persistent let m_roadSaidAt: Float;
  // V's kinship spoken aloud at a fire, once.
  private persistent let m_kinNamed: Bool;
  // Crew members MADMAX has given a nomad car, so a car chosen for them later is never taken back.
  private persistent let m_carsGiven: array<Int32>;

  public static func Get(game: GameInstance) -> ref<MMFamilyBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneMadmax.MMFamilyBook") as MMFamilyBook : null;
  }

  public func Clear() -> Void {
    this.m_warlord = 0;
    this.m_warlordUntil = 0.0;
    this.m_nextWarlordAt = 0.0;
    this.m_tollsBroken = 0;
    this.m_crewAskAt = 0.0;
    this.m_crewAsking = 0;
    this.m_pyreDue = 0.0;
    this.m_headhuntAt = 0.0;
    this.m_roadSaidAt = 0.0;
    this.m_kinNamed = false;
    ArrayClear(this.m_carsGiven);
  }

  public func Warlord() -> Int32 { return this.m_warlord; }
  public func SetWarlord(id: Int32) -> Void { this.m_warlord = id; }
  public func WarlordUntil() -> Float { return this.m_warlordUntil; }
  public func SetWarlordUntil(t: Float) -> Void { this.m_warlordUntil = t; }
  public func NextWarlordAt() -> Float { return this.m_nextWarlordAt; }
  public func SetNextWarlordAt(t: Float) -> Void { this.m_nextWarlordAt = t; }
  public func TollsBroken() -> Int32 { return this.m_tollsBroken; }
  public func AddTollBroken() -> Void { this.m_tollsBroken += 1; }
  public func CrewAskAt() -> Float { return this.m_crewAskAt; }
  public func SetCrewAskAt(t: Float) -> Void { this.m_crewAskAt = t; }
  public func CrewAsking() -> Int32 { return this.m_crewAsking; }
  public func SetCrewAsking(n: Int32) -> Void { this.m_crewAsking = n; }
  public func PyreDue() -> Float { return this.m_pyreDue; }
  public func SetPyreDue(t: Float) -> Void { this.m_pyreDue = t; }
  public func HeadhuntAt() -> Float { return this.m_headhuntAt; }
  public func SetHeadhuntAt(t: Float) -> Void { this.m_headhuntAt = t; }
  public func RoadSaidAt() -> Float { return this.m_roadSaidAt; }
  public func SetRoadSaidAt(t: Float) -> Void { this.m_roadSaidAt = t; }
  public func KinNamed() -> Bool { return this.m_kinNamed; }
  public func SetKinNamed() -> Void { this.m_kinNamed = true; }

  public func CarGiven(member: Int32) -> Bool {
    return ArrayContains(this.m_carsGiven, member);
  }

  public func NoteCarGiven(member: Int32) -> Void {
    if !ArrayContains(this.m_carsGiven, member) {
      ArrayPush(this.m_carsGiven, member);
    }
  }
}
