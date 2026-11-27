module CyberbaneMadmax

// The road clock's book: how much game time has passed while Cyberbane's clocks stood still.
// Only ever grows, and is never cleared, since every road-time stamp in the other books is measured against it.

public class MMClockBook extends ScriptableSystem {
  private persistent let m_held: Float;

  public static func Get(game: GameInstance) -> ref<MMClockBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneMadmax.MMClockBook") as MMClockBook : null;
  }

  public func Held() -> Float { return this.m_held; }

  public func AddHeld(seconds: Float) -> Void {
    if seconds > 0.0 {
      this.m_held += seconds;
    }
  }
}
