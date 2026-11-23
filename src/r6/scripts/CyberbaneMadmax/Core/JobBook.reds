module CyberbaneMadmax

// The job on the road, kept in the save (one at a time, as Cyberbane runs one event at a time).
//
// What happens in the world (a convoy's cars, a camp's people, a question on the phone) lives only for a session in
// Cyberbane's own registries; this book keeps what the job is, so after a load a job that had not started yet can be asked
// for again, and one that was under way ends as lost, nobody's fault (MMEndLost). Its own book: nothing in the nations'
// book or the Code changes shape for it.

public class MMJobBook extends ScriptableSystem {
  // Every job offered takes the next number; a question's answer is matched to its job by it.
  private persistent let m_serial: Int32;
  private persistent let m_kind: Int32;
  private persistent let m_state: Int32;
  private persistent let m_offerer: Int32;
  // A second nation that wanted the same job (Two Bids, nomad.md 8.9): its index plus one, 0 for none.
  private persistent let m_bidder: Int32;
  private persistent let m_corp: Int32;
  private persistent let m_rival: Int32;
  private persistent let m_promised: Bool;
  private persistent let m_engaged: Bool;
  private persistent let m_heavy: Bool;
  private persistent let m_offeredAt: Float;
  private persistent let m_from: Float;
  private persistent let m_until: Float;
  // The place, or a route's points in order, in step.
  private persistent let m_x: array<Float>;
  private persistent let m_y: array<Float>;
  private persistent let m_z: array<Float>;
  // The earliest the road offers the next job (game seconds); 0 until V is first in the Badlands.
  private persistent let m_nextAt: Float;
  // Jobs kept, per kind (titles and the Hub).
  private persistent let m_done: array<Int32>;

  public static func Get(game: GameInstance) -> ref<MMJobBook> {
    let c = GameInstance.GetScriptableSystemsContainer(game);
    return IsDefined(c) ? c.Get(n"CyberbaneMadmax.MMJobBook") as MMJobBook : null;
  }

  // A new playthrough (Start over in Cyberbane).
  public func Clear() -> Void {
    this.End();
    this.m_nextAt = 0.0;
    ArrayClear(this.m_done);
  }

  // The job is over, however it went. The serial keeps counting, so an old question's answer never matches a new job.
  public func End() -> Void {
    this.m_kind = MMJobNone();
    this.m_state = 0;
    this.m_offerer = 0;
    this.m_bidder = 0;
    this.m_corp = 0;
    this.m_rival = 0;
    this.m_promised = false;
    this.m_engaged = false;
    this.m_heavy = false;
    this.m_offeredAt = 0.0;
    this.m_from = 0.0;
    this.m_until = 0.0;
    ArrayClear(this.m_x);
    ArrayClear(this.m_y);
    ArrayClear(this.m_z);
  }

  public func Begin(kind: Int32, offerer: Int32, now: Float, from: Float, until: Float) -> Int32 {
    this.End();
    this.m_serial += 1;
    this.m_kind = kind;
    this.m_state = MMJobOffered();
    this.m_offerer = offerer;
    this.m_offeredAt = now;
    this.m_from = from;
    this.m_until = until;
    return this.m_serial;
  }

  public func Serial() -> Int32 { return this.m_serial; }
  public func Kind() -> Int32 { return this.m_kind; }
  public func State() -> Int32 { return this.m_state; }
  public func SetState(s: Int32) -> Void { this.m_state = s; }
  public func Offerer() -> Int32 { return this.m_offerer; }
  public func Bidder() -> Int32 { return this.m_bidder; }
  public func SetBidder(nation: Int32) -> Void { this.m_bidder = nation >= 0 ? nation + 1 : 0; }
  public func Corp() -> Int32 { return this.m_corp; }
  public func SetCorp(c: Int32) -> Void { this.m_corp = c; }
  public func Rival() -> Int32 { return this.m_rival; }
  public func SetRival(r: Int32) -> Void { this.m_rival = r; }
  public func Promised() -> Bool { return this.m_promised; }
  public func SetPromised(p: Bool) -> Void { this.m_promised = p; }
  public func Engaged() -> Bool { return this.m_engaged; }
  public func SetEngaged() -> Void { this.m_engaged = true; }
  public func Heavy() -> Bool { return this.m_heavy; }
  public func SetHeavy(h: Bool) -> Void { this.m_heavy = h; }
  public func OfferedAt() -> Float { return this.m_offeredAt; }
  public func From() -> Float { return this.m_from; }
  public func Until() -> Float { return this.m_until; }
  public func NextAt() -> Float { return this.m_nextAt; }
  public func SetNextAt(t: Float) -> Void { this.m_nextAt = t; }

  public func AddPoint(p: Vector4) -> Void {
    ArrayPush(this.m_x, p.X);
    ArrayPush(this.m_y, p.Y);
    ArrayPush(this.m_z, p.Z);
  }

  public func PointCount() -> Int32 {
    return Min(Min(ArraySize(this.m_x), ArraySize(this.m_y)), ArraySize(this.m_z));
  }

  public func Point(i: Int32) -> Vector4 {
    if i < 0 || i >= this.PointCount() {
      return new Vector4(0.0, 0.0, 0.0, 1.0);
    }
    return new Vector4(this.m_x[i], this.m_y[i], this.m_z[i], 1.0);
  }

  public func Done(kind: Int32) -> Int32 {
    return kind >= 0 && kind < ArraySize(this.m_done) ? this.m_done[kind] : 0;
  }

  public func AddDone(kind: Int32) -> Void {
    while ArraySize(this.m_done) < MMJobKinds() {
      ArrayPush(this.m_done, 0);
    }
    if kind >= 0 && kind < ArraySize(this.m_done) {
      this.m_done[kind] += 1;
    }
  }
}

// What the guarded job director does with a session (Road/Jobs.reds). Needs Cyberbane's API level 2; on level 1 there is
// no director and the road offers no jobs, while everything of the first milestone still works.
public abstract class MMJobsBase extends IScriptable {
  public func Start(game: GameInstance) -> Void {}
  public func Stop(game: GameInstance) -> Void {}
  public func Reset(game: GameInstance) -> Void {}
}
