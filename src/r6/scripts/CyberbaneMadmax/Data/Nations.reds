module CyberbaneMadmax

// The Nations (nomad.md 5.2 and 6).
//
// The game has people and cars only for the Aldecaldos and the Wraiths, which are Cyberbane's own factions. The other
// nations have no bodies to put in the world, so they are standing-only factions registered with Cyberbane: they have
// standing, decay and a posture with V, and never send anybody. Around Night City their work rides with the Aldecaldos.
//
// A nation is a position in this table, saved by position in MADMAX's books: only ever add at the end. Which nation does
// what is flavour (some of it from the idea sheet, low confidence until checked in game, spike S-10), kept here so a
// change is one line.

public func MMNationCount() -> Int32 = 4

public func MMNationAt(i: Int32) -> CName {
  switch i {
    case 0: return n"SnakeNation";
    case 1: return n"MetaCorp";
    case 2: return n"Jodes";
    case 3: return n"Thelas";
    default: return n"";
  }
}

public func MMNationIndex(id: CName) -> Int32 {
  let i = 0;
  while i < MMNationCount() {
    if Equals(MMNationAt(i), id) {
      return i;
    }
    i += 1;
  }
  return -1;
}

// The nation's name, as a contact and on the Hub.
public func MMNationNameKey(i: Int32) -> CName {
  switch i {
    case 0: return n"CyberbaneMadmax-Nation-SnakeNation";
    case 1: return n"CyberbaneMadmax-Nation-MetaCorp";
    case 2: return n"CyberbaneMadmax-Nation-Jodes";
    case 3: return n"CyberbaneMadmax-Nation-Thelas";
    default: return n"";
  }
}

// The phone contact a nation texts from: the nation itself, as Cyberbane's gangs text as themselves.
public func MMNationSender(i: Int32) -> CName {
  switch i {
    case 0: return n"MMSnakeNation";
    case 1: return n"MMMetaCorp";
    case 2: return n"MMJodes";
    case 3: return n"MMThelas";
    default: return n"";
  }
}

// What each nation respects, shown on its card the way Cyberbane shows a gang's code.
public func MMNationRespectKey(i: Int32) -> CName {
  switch i {
    case 0: return n"CyberbaneMadmax-Code-SnakeRespect";
    case 1: return n"CyberbaneMadmax-Code-MetaRespect";
    case 2: return n"CyberbaneMadmax-Code-JodesRespect";
    case 3: return n"CyberbaneMadmax-Code-ThelasRespect";
    default: return n"";
  }
}

// The work each nation will bring V (later milestones), said on the Hub so the player knows what to expect from whom.
public func MMNationWorkKey(i: Int32) -> CName {
  switch i {
    case 0: return n"CyberbaneMadmax-Work-Snake";
    case 1: return n"CyberbaneMadmax-Work-Meta";
    case 2: return n"CyberbaneMadmax-Work-Jodes";
    case 3: return n"CyberbaneMadmax-Work-Thelas";
    default: return n"";
  }
}

// Dust is Cyberbane's broker for the Badlands. MADMAX's word from the road comes from the same contact: the same name,
// so the same thread on the phone.
public func MMDustSender() -> CName = n"MMDust"

// ---- Bands (nomad.md 6.2) ----------------------------------------------------------------------------

public func MMBandShutOut() -> Int32 = 0
public func MMBandStranger() -> Int32 = 1
public func MMBandKnown() -> Int32 = 2
public func MMBandTrusted() -> Int32 = 3
public func MMBandFamily() -> Int32 = 4

public func MMBandOf(standing: Float) -> Int32 {
  if standing <= MMConfig.BandShutOut() { return MMBandShutOut(); }
  if standing < MMConfig.BandKnown() { return MMBandStranger(); }
  if standing < MMConfig.BandTrusted() { return MMBandKnown(); }
  if standing < MMConfig.BandFamily() { return MMBandTrusted(); }
  return MMBandFamily();
}

public func MMBandKey(band: Int32) -> CName {
  switch band {
    case 0: return n"CyberbaneMadmax-Band-ShutOut";
    case 1: return n"CyberbaneMadmax-Band-Stranger";
    case 2: return n"CyberbaneMadmax-Band-Known";
    case 3: return n"CyberbaneMadmax-Band-Trusted";
    default: return n"CyberbaneMadmax-Band-Family";
  }
}

// What a band means, in a few words, for the Hub.
public func MMBandMeansKey(band: Int32) -> CName {
  switch band {
    case 0: return n"CyberbaneMadmax-Band-ShutOutMeans";
    case 1: return n"CyberbaneMadmax-Band-StrangerMeans";
    case 2: return n"CyberbaneMadmax-Band-KnownMeans";
    case 3: return n"CyberbaneMadmax-Band-TrustedMeans";
    default: return n"CyberbaneMadmax-Band-FamilyMeans";
  }
}

// The bit a band is remembered by once reached (MMBook.HasBand), 0 for the bands below Known.
public func MMBandBit(band: Int32) -> Int32 {
  if band == MMBandKnown() { return 1; }
  if band == MMBandTrusted() { return 2; }
  if band == MMBandFamily() { return 4; }
  return 0;
}

// A nation's first word to V on reaching a band.
public func MMBandIntroKey(nation: Int32, band: Int32) -> CName {
  if band == MMBandFamily() {
    return n"CyberbaneMadmax-Intro-Family";
  }
  if band == MMBandTrusted() {
    return n"CyberbaneMadmax-Intro-Trusted";
  }
  switch nation {
    case 0: return n"CyberbaneMadmax-Intro-KnownSnake";
    case 1: return n"CyberbaneMadmax-Intro-KnownMeta";
    case 2: return n"CyberbaneMadmax-Intro-KnownJodes";
    default: return n"CyberbaneMadmax-Intro-KnownThelas";
  }
}
