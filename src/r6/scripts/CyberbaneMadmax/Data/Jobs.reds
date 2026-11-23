module CyberbaneMadmax

// The road's jobs (nomad.md 8): what kinds there are, who offers them, how they end, and the raffen's crimes.

// ---- Kinds --------------------------------------------------------------------------------------------------------

public func MMJobNone() -> Int32 = 0
public func MMJobConvoy() -> Int32 = 1
public func MMJobCamp() -> Int32 = 2
public func MMJobStar() -> Int32 = 3
public func MMJobHaul() -> Int32 = 4
public func MMJobHunt() -> Int32 = 5
public func MMJobKinds() -> Int32 = 6   // one past the last, for per-kind counts

// The event kinds registered with Cyberbane's gang-life engine (its pin, clock and holds).
public func MMEventCamp() -> CName = n"MadmaxCampRaid"
public func MMEventStar() -> CName = n"MadmaxFallingStar"

public func MMJobNameKey(kind: Int32) -> CName {
  switch kind {
    case 1: return n"CyberbaneMadmax-Job-Convoy";
    case 2: return n"CyberbaneMadmax-Job-Camp";
    case 3: return n"CyberbaneMadmax-Job-Star";
    case 4: return n"CyberbaneMadmax-Job-Haul";
    case 5: return n"CyberbaneMadmax-Job-Hunt";
    default: return n"CyberbaneMadmax-Job-None";
  }
}

// ---- States -------------------------------------------------------------------------------------------------------

public func MMJobOffered() -> Int32 = 1    // asked by text, no answer yet
public func MMJobAccepted() -> Int32 = 2   // on: waiting for its time, or under way

// ---- How a job ends -----------------------------------------------------------------------------------------------

public func MMEndKept() -> Int32 = 1       // done
public func MMEndFailed() -> Int32 = 2     // V tried, and it went wrong
public func MMEndBroken() -> Int32 = 3     // V said yes and never came, or walked away
public func MMEndLost() -> Int32 = 4       // the road moved on: a load, the place gone, somebody else's hand; nobody's fault
public func MMEndDeclined() -> Int32 = 5   // V said no

// ---- Who offers it ------------------------------------------------------------------------------------------------
//
// Saved as a number: 1 to 4 a nation (its index plus one), 5 Dust, 6 the Aldecaldos. Never 0 for a live job.

public func MMOffererDust() -> Int32 = 5
public func MMOffererAldecaldos() -> Int32 = 6

public func MMOffererOfNation(nation: Int32) -> Int32 {
  return nation + 1;
}

// The nation behind an offerer, -1 for Dust and the Aldecaldos.
public func MMOffererNation(offerer: Int32) -> Int32 {
  return offerer >= 1 && offerer <= MMNationCount() ? offerer - 1 : -1;
}

// The Cyberbane faction whose standing a job moves: a nation's, the Aldecaldos', or none for Dust.
public func MMOffererFaction(offerer: Int32) -> CName {
  if offerer == MMOffererAldecaldos() {
    return n"Aldecaldos";
  }
  let nation = MMOffererNation(offerer);
  return nation >= 0 ? MMNationAt(nation) : n"";
}

public func MMAldecaldosSender() -> CName = n"MMAldecaldos"

public func MMOffererSender(offerer: Int32) -> CName {
  if offerer == MMOffererAldecaldos() {
    return MMAldecaldosSender();
  }
  if offerer == MMOffererDust() {
    return MMDustSender();
  }
  let nation = MMOffererNation(offerer);
  return nation >= 0 ? MMNationSender(nation) : MMDustSender();
}

// ---- The raffen's crimes (nomad.md 10.1) --------------------------------------------------------------------------
//
// Why a Wraith Rival was cast out of their clan. Worked out from the Rival's id, so it needs nothing saved and never
// changes for that Rival; a Start over gives new Rivals new ids, and with them new crimes.

public func MMCrimeCount() -> Int32 = 5

public func MMCrimeOf(rivalId: Int32) -> Int32 {
  return (Max(rivalId, 0) * 7 + 3) % MMCrimeCount();
}

public func MMCrimeKey(crime: Int32) -> CName {
  switch crime {
    case 0: return n"CyberbaneMadmax-Crime-Kin";
    case 1: return n"CyberbaneMadmax-Crime-Caravan";
    case 2: return n"CyberbaneMadmax-Crime-Water";
    case 3: return n"CyberbaneMadmax-Crime-Truce";
    default: return n"CyberbaneMadmax-Crime-Ran";
  }
}

// What the clan pays for one, by crime: killing kin is paid for best.
public func MMCrimeBountyMult(crime: Int32) -> Float {
  if crime == 0 { return 1.5; }
  if crime == 1 { return 1.25; }
  return 1.0;
}
