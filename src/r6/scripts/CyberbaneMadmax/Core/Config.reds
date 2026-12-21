module CyberbaneMadmax

// Every number MADMAX tunes. Times are game seconds unless they say ticks; the game clock runs about eight times real
// time. Pay sits on the same money ladder as Cyberbane's and the Corpo Expansion's.
public abstract class MMConfig {
  public static func TickSeconds() -> Float = 2.0
  // One unasked-for offer an in-game hour from all of MADMAX.
  public static func OfferGapSeconds() -> Float = 3600.0
  public static func HeadStartWaitTicks() -> Int32 = 5
  // The word on the road goes out once no kill that counts here has come for this many ticks.
  public static func SettleQuietTicks() -> Int32 = 10
  public static func WatchEveryTicks() -> Int32 = 5
  // At most one nation's first word to V this many ticks apart.
  public static func IntroGapTicks() -> Int32 = 30

  public static func RaffenWordPerKill() -> Float = 0.6
  public static func RaffenWordCap() -> Float = 6.0
  public static func NomadBloodPerKill() -> Float = 1.0
  public static func NomadBloodCap() -> Float = 10.0
  public static func RaffenWordTextMin() -> Int32 = 2

  public static func HeadStartNomad() -> Float = 15.0
  public static func HeadStartCorpo() -> Float = -5.0

  // Bands of standing with a nation, on Cyberbane's -100 to 100.
  public static func BandShutOut() -> Float = -40.0
  public static func BandKnown() -> Float = 10.0
  public static func BandTrusted() -> Float = 40.0
  public static func BandFamily() -> Float = 75.0

  // The nations remember: their standing drifts back at half the usual pace.
  public static func NationForgive() -> Float = 0.5

  public static func SecondsPerDay() -> Float = 86400.0

  // ---- Pace of the road's work. A turned-down job waits three game hours, over the family's twenty real minutes.
  public static func JobFirstDelay() -> Float = 1800.0
  public static func JobGapSeconds() -> Float = 21600.0
  public static func JobDeclinedGap() -> Float = 10800.0
  public static func JobRetryGap() -> Float = 1800.0
  public static func JobLookEveryTicks() -> Int32 = 15
  public static func JobAnswerWait() -> Float = 3600.0
  // A yes counts only while V can still make the job: its hours at least this far from out (Road/Jobs.reds,
  // StillReachable).
  public static func JobAnswerLead() -> Float = 600.0
  public static func BidChance() -> Float = 0.25

  // ---- Convoys and hauls: they set off from a named place at a named time, and V meets them there.
  public static func ConvoyLeadSeconds() -> Float = 1200.0
  public static func ConvoyWindowSeconds() -> Float = 7200.0
  public static func ConvoySpeed() -> Float = 14.0
  // It waits at its start through the window, and Cyberbane is asked for it once V is this near (Cyberbane puts a convoy
  // on the road within 300 m). Past its window with V there, it is held this much longer, this many times. Once on the
  // road it has at least this long to get where it is going (game seconds; a real minute is 480).
  public static func ConvoyAskReach() -> Float = 280.0
  public static func ConvoyLateSeconds() -> Float = 3600.0
  public static func ConvoyLateWaits() -> Int32 = 2
  public static func ConvoyRoadSeconds() -> Float = 5400.0
  // On paper this far past its start it goes back there, and is asked for again this many ticks on.
  public static func ConvoyStartSlack() -> Float = 90.0
  public static func ConvoyAskAgainTicks() -> Int32 = 10
  // An event job lost to a load, while Cyberbane has another event on: asked for again this many ticks on, with at least
  // this much of its hours left.
  public static func EventAskAgainTicks() -> Int32 = 20
  public static func EventWindowLeast() -> Float = 1800.0
  // In a sandstorm the road crawls.
  public static func StormConvoySpeed() -> Float = 9.0
  public static func RouteStartMin() -> Float = 200.0
  public static func RouteStartMax() -> Float = 900.0
  public static func RouteEndMin() -> Float = 700.0
  public static func PlacesMax() -> Float = 3500.0
  public static func ShareFraction() -> Float = 0.25
  public static func ShareDays() -> Float = 3.0
  public static func ShareAskGap() -> Float = 86400.0
  public static func LootRetryTicks() -> Int32 = 60
  public static func HaulNearTicks() -> Int32 = 20
  public static func HaulAmbushReach() -> Float = 300.0
  public static func HaulAmbushers() -> Int32 = 4
  public static func HaulPay() -> Int32 = 3000
  public static func StormRunPay() -> Int32 = 4500
  public static func BorderRunPay() -> Int32 = 5000
  public static func ExodusPay() -> Int32 = 4000
  // A haul's escort car, once Cyberbane can send a convoy on V's side.
  public static func HaulEscortChance() -> Float = 0.6

  // ---- A border run: the Jodes' truck to the SoCal crossing, with Militech's company cars waiting on the last stretch.
  public static func BorderPlace() -> CName = n"Badlands_SoCalBorderCrossing"
  public static func BorderEndMax() -> Float = 700.0
  public static func BorderRouteMin() -> Float = 400.0
  public static func BorderAmbushNear() -> Float = 900.0
  public static func BorderInterceptors() -> Int32 = 4

  // ---- Somebody's way out of the city: the pursuers cut the road ahead of the truck.
  public static func ExodusChance() -> Float = 0.15
  public static func ExodusPursuers() -> Int32 = 4

  // ---- Event windows (game seconds): how long Cyberbane holds each event open once its time has come.
  public static func CampWindow() -> Float = 3600.0
  public static func StarWindow() -> Float = 5400.0
  public static func RansomWindow() -> Float = 7200.0
  public static func FieldsWindow() -> Float = 5400.0

  // ---- A camp raid.
  public static func CampLeadSeconds() -> Float = 900.0
  public static func CampDefenders() -> Int32 = 3
  public static func CampRaiders() -> Int32 = 4
  public static func CampPlaceMin() -> Float = 250.0
  public static func CampPlaceMax() -> Float = 1200.0

  // ---- A downed AV.
  public static func StarLeadSeconds() -> Float = 1800.0
  public static func StarPlaceMin() -> Float = 400.0
  public static func StarPlaceMax() -> Float = 1500.0
  public static func StarSalvagers() -> Int32 = 3
  public static func StarRecovery() -> Int32 = 3
  public static func StarRecoveryTicks() -> Int32 = 40
  public static func StarBoxReach() -> Float = 15.0
  public static func StarHiredChance() -> Float = 0.25
  public static func StarLootTier() -> Int32 = 4

  // ---- Biotechnica Flats: a field crew and its hired guns, worked while V is out at the flats.
  public static func FieldsPlace() -> CName = n"Badlands_BiotechnicaFlats"
  public static func FieldsLeadSeconds() -> Float = 900.0
  public static func FieldsPlaceMin() -> Float = 150.0
  public static func FieldsPlaceMax() -> Float = 900.0
  public static func FieldsGuards() -> Int32 = 5
  public static func FieldsLootTier() -> Int32 = 3
  public static func FieldsStanding() -> Float = -6.0
  public static func FieldsPetrochem() -> Float = 3.0

  // ---- A raffen hunt.
  public static func HuntDays() -> Float = 3.0
  public static func HuntBountyBase() -> Int32 = 1500
  public static func HuntBountyPerRank() -> Int32 = 750
  public static func HuntCreditTicks() -> Int32 = 2

  // ---- Holding a wreck for a nation until its truck comes.
  public static func ClaimChance() -> Float = 0.5
  public static func ClaimSeconds() -> Float = 3600.0
  public static func ClaimReach() -> Float = 80.0
  public static func ClaimAwayTicks() -> Int32 = 30
  public static func ClaimScavengers() -> Int32 = 3
  public static func ClaimLootTier() -> Int32 = 2

  // ---- A ransom: what the raffen ask, where they hold the captive, and how much likelier the next one is once paid.
  public static func RansomPrice() -> Int32 = 3000
  public static func RansomLeadSeconds() -> Float = 1200.0
  public static func RansomPlaceMin() -> Float = 400.0
  public static func RansomPlaceMax() -> Float = 1500.0
  public static func RansomKeepers() -> Int32 = 4

  // ---- Blood price for an Aldecaldo life: what it costs, what paying gives back, how long it is open, and the
  // month inside which a second killing gets no price.
  public static func BloodPricePerLife() -> Int32 = 2000
  public static func BloodLivesMax() -> Int32 = 3
  public static func BloodRestorePerLife() -> Float = 3.0
  public static func BloodDays() -> Float = 2.0
  public static func BloodMonthDays() -> Float = 30.0

  // ---- Caravans: how often one sets out near V, how near V has to ride, and what riding with or saving it is worth.
  public static func CaravanGap() -> Float = 14400.0
  public static func CaravanChance() -> Float = 0.35
  public static func CaravanNearTicks() -> Int32 = 15
  public static func CaravanAmbushChance() -> Float = 0.3
  public static func CaravanRode() -> Float = 2.0
  public static func CaravanSaved() -> Float = 3.0
  public static func CaravanSpeed() -> Float = 12.0

  // ---- Standing for how a job ends with whoever offered it; a broken promise reaches every other nation at half.
  public static func JobKept() -> Float = 6.0
  public static func JobFailed() -> Float = -2.0
  public static func JobBroken() -> Float = -8.0
  public static func JobBrokenOthers() -> Float = -4.0
  public static func BidderCool() -> Float = 5.0
  public static func CampHeldNations() -> Float = 2.0
  public static func HuntKeptNations() -> Float = 3.0
  public static func SharePaid() -> Float = 3.0
  public static func BoxChosen() -> Float = 6.0
  // What MetaCorp gives for a black box after the Corpo Expansion says V made peace with a big corporation: a share of
  // the usual, once.
  public static func BoxColdShare() -> Float = 0.5
  // Biotechnica's standing when V breaks one of its convoys, once the Corpo Expansion has registered it.
  public static func BiotechConvoyStanding() -> Float = -8.0
  public static func BoxPassedOver() -> Float = -3.0

  // ---- The cold shoulder while V works for a corporation: how far each nation cools, and how long a layer lasts before
  // it is renewed (it runs out on its own if nobody renews it).
  public static func ColdShoulderDelta() -> Float = -30.0
  public static func ColdShoulderSeconds() -> Float = 86400.0
  public static func ColdShoulderRenew() -> Float = 21600.0

  // ---- Convoy law: what each of V's kills the convoy's own people saw is worth with the clan, and at most how much.
  public static func ConvoyLawPerKill() -> Float = 0.5
  public static func ConvoyLawMax() -> Float = 3.0
  // In the dust the raiders strike closer to the truck.
  public static func AmbushAhead() -> Float = 120.0
  public static func StormAmbushAhead() -> Float = 60.0

  // ---- A family stranded in a sandstorm: how far out, how long V has to reach them, how long to keep them alive.
  public static func StrandedPlaceMin() -> Float = 300.0
  public static func StrandedPlaceMax() -> Float = 1200.0
  public static func StrandedHours() -> Float = 2.0
  public static func StrandedReach() -> Float = 40.0
  public static func StrandedHoldSeconds() -> Float = 3600.0
  public static func StrandedPay() -> Int32 = 2000
  public static func StrandedNoShow() -> Float = 600.0

  // ---- The Fire: one a night near V, its people placed once V is close and let go once V has left.
  public static func FireChance() -> Float = 0.5
  public static func FirePlaceMin() -> Float = 200.0
  public static func FirePlaceMax() -> Float = 900.0
  public static func FireNear() -> Float = 250.0
  public static func FireFar() -> Float = 600.0
  public static func FireHeldNear() -> Float = 1500.0
  public static func FireHeldDays() -> Float = 7.0
  public static func FirePeople() -> Int32 = 4
  public static func FireDusk() -> Int32 = 20
  public static func FireDawn() -> Int32 = 6

  // ---- Dog-soldiers: who rides with V for a night, from what standing, for what, and what losing one costs.
  public static func DogStanding() -> Float = 40.0
  public static func DogPrice() -> Int32 = 600
  public static func DogLost() -> Float = -3.0
  public static func DogFightTicks() -> Int32 = 10

  // ---- A board seat with the Corpo Expansion (rung 4 board, 5 control): the nation that hates that corporation most
  // keeps V at arm's length, and MetaCorp pays more for a black box from it.
  public static func BoardRung() -> Int32 = 4
  public static func BoxBoardShare() -> Float = 1.5

  // ---- Road warlords: a raffen Rival holding a toll for a week, how far out, how long before the next, and what breaking
  // one is worth.
  public static func WarlordDays() -> Float = 7.0
  public static func WarlordGapDays() -> Float = 3.0
  public static func WarlordRetry() -> Float = 21600.0
  public static func WarlordRank() -> Int32 = 3
  public static func TollPlaceMin() -> Float = 600.0
  public static func TollPlaceMax() -> Float = 2500.0
  public static func TollBrokenClan() -> Float = 5.0
  public static func TollBrokenNations() -> Float = 2.0

  // ---- The family and V's crew: the clan's errands, pyres, and what corporations offer for kin.
  public static func CrewAskGapDays() -> Float = 2.0
  public static func CrewJobHours() -> Float = 8.0
  public static func CrewJobPay() -> Int32 = 2000
  public static func CrewJobOdds() -> Float = 0.75
  public static func CrewJobDone() -> Float = 4.0
  public static func CrewJobMissed() -> Float = -2.0
  public static func PyreDays() -> Float = 2.0
  public static func PyreKept() -> Float = 3.0
  public static func PyreMissed() -> Float = -3.0
  public static func PyreMissedLoyalty() -> Int32 = -5
  public static func AtFireReach() -> Float = 25.0
  public static func HeadhuntGapDays() -> Float = 3.0
  public static func HeadhuntPrice() -> Int32 = 6000
  public static func KinSold() -> Float = -6.0
  public static func KinStayed() -> Float = 3.0
  public static func ClaimGoodsWorth() -> Int32 = 2500
  public static func RoadSaidGap() -> Float = 86400.0

  // ---- Kinship: the Aldecaldos' standing at which they name V kin, and how loyal the one who rides with V starts out.
  public static func KinStanding() -> Float = 75.0
  public static func KinLoyalty() -> Int32 = 70

  // ---- Where MADMAX's cards sit among the add-ons' cards on the Gangs page (Corpo's come after).
  public static func CardOrderNations() -> Int32 = 100
  public static func CardOrderRoad() -> Int32 = 101

  // ---- Titles: what each one takes.
  public static func TitleCamps() -> Int32 = 5
  public static func TitleConvoys() -> Int32 = 10
  public static func TitleRaffen() -> Int32 = 3
  public static func TitleStars() -> Int32 = 5
  public static func TitleWordKept() -> Int32 = 20
  public static func TitleRaffenWraiths() -> Float = 40.0
  public static func TitleRaffenClans() -> Float = -40.0
}
