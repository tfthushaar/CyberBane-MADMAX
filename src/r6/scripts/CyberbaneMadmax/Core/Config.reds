module CyberbaneMadmax

// Every number MADMAX tunes, in one place.
public abstract class MMConfig {
  // The session's tick, in real seconds.
  public static func TickSeconds() -> Float = 2.0
  // Ticks to wait before applying the head start to a playthrough MADMAX meets with none recorded, so Cyberbane's own
  // first settled tick (which may start a playthrough over) comes first.
  public static func HeadStartWaitTicks() -> Int32 = 5
  // A fight is over for the word on the road once no kill that counts here has come for this many ticks (20 s).
  public static func SettleQuietTicks() -> Int32 = 10
  // How often the bands and the Hub card are looked at, in ticks.
  public static func WatchEveryTicks() -> Int32 = 5
  // At most one nation's first word to V per this many ticks, so a jump in standing never lands four texts at once.
  public static func IntroGapTicks() -> Int32 = 30

  // Raffen word: standing with every nation for each Wraith V puts in the dirt, and the most one fight can earn.
  public static func RaffenWordPerKill() -> Float = 0.6
  public static func RaffenWordCap() -> Float = 6.0
  // Nomad blood: standing lost with every nation for each Aldecaldo V kills, and the most one fight can cost.
  public static func NomadBloodPerKill() -> Float = 1.0
  public static func NomadBloodCap() -> Float = 10.0
  // How many raffen a fight needs before the road talks about it.
  public static func RaffenWordTextMin() -> Int32 = 2

  // The head start: a Nomad is known to every nation; a Corpo starts a little cold.
  public static func HeadStartNomad() -> Float = 15.0
  public static func HeadStartCorpo() -> Float = -5.0

  // The bands of standing with a nation (nomad.md 6.2). Standing is Cyberbane's own, -100 to 100.
  public static func BandShutOut() -> Float = -40.0
  public static func BandKnown() -> Float = 10.0
  public static func BandTrusted() -> Float = 40.0
  public static func BandFamily() -> Float = 75.0

  // Nations remember: their standing drifts back at half the usual pace (Cyberbane's code "forgive").
  public static func NationForgive() -> Float = 0.5

  public static func SecondsPerDay() -> Float = 86400.0

  // ---- The road's jobs (all times in game seconds; the game clock runs about eight times real time) ----
  // The first job after V first comes out to the Badlands, and the gap after one ends (divided by How often).
  public static func JobFirstDelay() -> Float = 1800.0
  public static func JobGapSeconds() -> Float = 21600.0
  public static func JobDeclinedGap() -> Float = 7200.0
  public static func JobRetryGap() -> Float = 1800.0
  // How often the road looks for a job to offer, in Cyberbane ticks (OnTick, about two real seconds each).
  public static func JobLookEveryTicks() -> Int32 = 15
  // How long a question by text waits for V's answer.
  public static func JobAnswerWait() -> Float = 3600.0
  // A second nation bidding on the same job.
  public static func BidChance() -> Float = 0.25

  // Convoys and hauls: from the text to setting off, how long the job stays open after, and its pace on the road.
  public static func ConvoyLeadSeconds() -> Float = 1200.0
  public static func ConvoyWindowSeconds() -> Float = 7200.0
  public static func ConvoySpeed() -> Float = 14.0
  // Where a route starts (metres from V: close enough to get there by the time), and how far on it goes.
  public static func RouteStartMin() -> Float = 200.0
  public static func RouteStartMax() -> Float = 900.0
  public static func RouteEndMin() -> Float = 700.0
  public static func PlacesMax() -> Float = 3500.0
  // The Share a nation takes of a cargo it tipped V off to, and how long V has to pay it.
  public static func ShareFraction() -> Float = 0.25
  public static func ShareDays() -> Float = 3.0
  public static func ShareAskGap() -> Float = 86400.0
  // A broken convoy's loot is laid where its lead stopped; tried again for this many ticks if V is not near enough yet.
  public static func LootRetryTicks() -> Int32 = 60
  // A haul counts as escorted when V was near it for this many ticks of its run.
  public static func HaulNearTicks() -> Int32 = 20
  public static func HaulAmbushReach() -> Float = 300.0
  public static func HaulAmbushers() -> Int32 = 4
  public static func HaulPay() -> Int32 = 3000

  // A camp raid: the camp's people, the warband, and when it comes (from the text).
  public static func CampLeadSeconds() -> Float = 900.0
  public static func CampDefenders() -> Int32 = 3
  public static func CampRaiders() -> Int32 = 4
  public static func CampPlaceMin() -> Float = 250.0
  public static func CampPlaceMax() -> Float = 1200.0

  // A downed AV: when it is due, the salvagers, the recovery team and how near V has to be to take the black box.
  public static func StarLeadSeconds() -> Float = 1800.0
  public static func StarPlaceMin() -> Float = 400.0
  public static func StarPlaceMax() -> Float = 1500.0
  public static func StarSalvagers() -> Int32 = 3
  public static func StarRecovery() -> Int32 = 3
  public static func StarRecoveryTicks() -> Int32 = 40
  public static func StarBoxReach() -> Float = 15.0
  public static func StarHiredChance() -> Float = 0.25
  public static func StarLootTier() -> Int32 = 4

  // A raffen hunt: days to do it, the bounty, and how close a Wraith kill by V must be to the Rival's death to be V's.
  public static func HuntDays() -> Float = 3.0
  public static func HuntBountyBase() -> Int32 = 1500
  public static func HuntBountyPerRank() -> Int32 = 750
  public static func HuntCreditTicks() -> Int32 = 2

  // Standing for how a job ends, with the nation (or the Aldecaldos) that offered it.
  public static func JobKept() -> Float = 6.0
  public static func JobFailed() -> Float = -2.0
  public static func JobBroken() -> Float = -8.0
  // A broken promise reaches every other nation at half strength.
  public static func JobBrokenOthers() -> Float = -4.0
  public static func BidderCool() -> Float = 5.0
  public static func CampHeldNations() -> Float = 2.0
  public static func HuntKeptNations() -> Float = 3.0
  public static func SharePaid() -> Float = 3.0
  public static func BoxChosen() -> Float = 6.0
  public static func BoxPassedOver() -> Float = -3.0
}
