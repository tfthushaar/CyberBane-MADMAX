module CyberbaneMadmax

// The road's jobs: their kinds, who offers them, how they end, and the raffen's crimes.
// Kinds and offerers are saved as numbers, so new ones only ever go on the end.

public func MMJobNone() -> Int32 = 0
public func MMJobConvoy() -> Int32 = 1
public func MMJobCamp() -> Int32 = 2
public func MMJobStar() -> Int32 = 3
public func MMJobHaul() -> Int32 = 4
public func MMJobHunt() -> Int32 = 5
public func MMJobClaim() -> Int32 = 6
public func MMJobRansom() -> Int32 = 7
public func MMJobStorm() -> Int32 = 8
public func MMJobFields() -> Int32 = 9
public func MMJobBorder() -> Int32 = 10
public func MMJobExodus() -> Int32 = 11
public func MMJobStranded() -> Int32 = 12
public func MMJobKinds() -> Int32 = 13   // one past the last, for per-kind counts

// A truck V rides with: the Jodes' long haul, a Storm Run through a sandstorm, a border run, or somebody's way out.
public func MMJobIsHaul(kind: Int32) -> Bool {
  return kind == MMJobHaul() || kind == MMJobStorm() || kind == MMJobBorder() || kind == MMJobExodus();
}

// Kinds on Cyberbane's event engine (its pin, its clock, its holds and its one slot).
public func MMEventCamp() -> CName = n"MadmaxCampRaid"
public func MMEventStar() -> CName = n"MadmaxFallingStar"
public func MMEventRansom() -> CName = n"MadmaxRansom"
public func MMEventFields() -> CName = n"MadmaxFieldCrew"

public func MMJobIsEvent(kind: Int32) -> Bool {
  return kind == MMJobCamp() || kind == MMJobStar() || kind == MMJobRansom() || kind == MMJobFields();
}

public func MMEventOfJob(kind: Int32) -> CName {
  switch kind {
    case 2: return MMEventCamp();
    case 3: return MMEventStar();
    case 7: return MMEventRansom();
    case 9: return MMEventFields();
    default: return n"";
  }
}

public func MMJobNameKey(kind: Int32) -> CName {
  switch kind {
    case 1: return n"CyberbaneMadmax-Job-Convoy";
    case 2: return n"CyberbaneMadmax-Job-Camp";
    case 3: return n"CyberbaneMadmax-Job-Star";
    case 4: return n"CyberbaneMadmax-Job-Haul";
    case 5: return n"CyberbaneMadmax-Job-Hunt";
    case 6: return n"CyberbaneMadmax-Job-Claim";
    case 7: return n"CyberbaneMadmax-Job-Ransom";
    case 8: return n"CyberbaneMadmax-Job-Storm";
    case 9: return n"CyberbaneMadmax-Job-Fields";
    case 10: return n"CyberbaneMadmax-Job-Border";
    case 11: return n"CyberbaneMadmax-Job-Exodus";
    case 12: return n"CyberbaneMadmax-Job-Stranded";
    default: return n"CyberbaneMadmax-Job-None";
  }
}

public func MMJobOffered() -> Int32 = 1    // asked by text, no answer yet
public func MMJobAccepted() -> Int32 = 2   // on: waiting for its time, or under way

public func MMEndKept() -> Int32 = 1       // done
public func MMEndFailed() -> Int32 = 2     // V tried, and it went wrong
public func MMEndBroken() -> Int32 = 3     // V said yes and never came, or walked away
public func MMEndLost() -> Int32 = 4       // nobody's fault: a load, the place gone, somebody else's hand
public func MMEndDeclined() -> Int32 = 5   // V said no

// Who offers a job: 1 to 4 a nation (its index plus one), 5 the Nomad Relay, 6 the Aldecaldos.
public func MMOffererRelay() -> Int32 = 5
public func MMOffererAldecaldos() -> Int32 = 6

public func MMOffererOfNation(nation: Int32) -> Int32 {
  return nation + 1;
}

public func MMOffererNation(offerer: Int32) -> Int32 {
  return offerer >= 1 && offerer <= MMNationCount() ? offerer - 1 : -1;
}

// The Cyberbane faction whose standing a job moves; none for the relay.
public func MMOffererFaction(offerer: Int32) -> CName {
  if offerer == MMOffererAldecaldos() {
    return n"Aldecaldos";
  }
  let nation = MMOffererNation(offerer);
  return nation >= 0 ? MMNationAt(nation) : n"";
}

// MADMAX's own contacts. Each is a thread of its own: an expansion never writes into Cyberbane's threads.
public func MMAldecaldosSender() -> CName = n"MMAldecaldoCamp"
public func MMBakkerSender() -> CName = n"MMBakker"

public func MMOffererSender(offerer: Int32) -> CName {
  if offerer == MMOffererAldecaldos() {
    return MMAldecaldosSender();
  }
  if offerer == MMOffererRelay() {
    return MMRelaySender();
  }
  let nation = MMOffererNation(offerer);
  return nation >= 0 ? MMNationSender(nation) : MMRelaySender();
}

// Who asks V about a job, and hears V's answer: Icarus, the road's fixer (the Nomad Relay's contact), carries every
// nation's work and the camp's to V; the people it is for speak for themselves once it is over. A ransom is the camp's
// own plea, with its price, and stays theirs.
public func MMJobAsker(kind: Int32) -> CName {
  return kind == MMJobRansom() ? MMAldecaldosSender() : MMRelaySender();
}

// A job question waiting in the Aldecaldo camp's own thread (only a ransom, since Icarus asks the rest). The thread holds
// one question, so the camp's blood price and kin offer wait for it.
public func MMCampJobAsking(game: GameInstance) -> Bool {
  let jobs = MMJobBook.Get(game);
  return IsDefined(jobs) && jobs.State() == MMJobOffered() && Equals(MMJobAsker(jobs.Kind()), MMAldecaldosSender());
}

// Who Icarus says the work is for, ahead of it: "Word from the Jodes camp."
public func MMIcarusClient(offerer: Int32) -> String {
  if offerer == MMOffererRelay() {
    return MMT(n"CyberbaneMadmax-Icarus-FromNobody");
  }
  let nation = MMOffererNation(offerer);
  let key = offerer == MMOffererAldecaldos() ? n"CyberbaneMadmax-Sender-Aldecaldos" : (nation >= 0 ? MMNationSenderKey(nation) : n"");
  return IsNameValid(key) ? MMTf(n"CyberbaneMadmax-Icarus-From", [MMT(key)]) : "";
}

public func MMOffererNameKey(offerer: Int32) -> CName {
  if offerer == MMOffererAldecaldos() {
    return n"CyberbaneMadmax-Sender-Aldecaldos";
  }
  let nation = MMOffererNation(offerer);
  return nation >= 0 ? MMNationNameKey(nation) : n"CyberbaneMadmax-Sender-Relay";
}

// Question tokens beyond a job's own serial.
public func MMTokenBox() -> Int32 = 900000
public func MMTokenBlood() -> Int32 = 905000
public func MMTokenKin() -> Int32 = 906000
public func MMTokenShare() -> Int32 = 910000

// Why a Wraith Rival was cast out. Worked out from the Rival's id, so nothing is saved and it never changes for them.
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

// Killing kin is paid for best.
public func MMCrimeBountyMult(crime: Int32) -> Float {
  if crime == 0 { return 1.5; }
  if crime == 1 { return 1.25; }
  return 1.0;
}
