module CyberbaneMadmax

// The Nomad Nations and the bands of standing with them.
// The nations have no people of their own in the game, so they are standing-only factions registered with Cyberbane;
// around Night City their work rides with the Aldecaldos. A nation is saved by its position here: add only at the end.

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

// What a nation's contact is called on V's phone.
public func MMNationSenderKey(i: Int32) -> CName {
  switch i {
    case 0: return n"CyberbaneMadmax-Sender-SnakeNation";
    case 1: return n"CyberbaneMadmax-Sender-MetaCorp";
    case 2: return n"CyberbaneMadmax-Sender-Jodes";
    case 3: return n"CyberbaneMadmax-Sender-Thelas";
    default: return n"";
  }
}

public func MMNationNameKey(i: Int32) -> CName {
  switch i {
    case 0: return n"CyberbaneMadmax-Nation-SnakeNation";
    case 1: return n"CyberbaneMadmax-Nation-MetaCorp";
    case 2: return n"CyberbaneMadmax-Nation-Jodes";
    case 3: return n"CyberbaneMadmax-Nation-Thelas";
    default: return n"";
  }
}

public func MMNationSender(i: Int32) -> CName {
  switch i {
    case 0: return n"MMSnakeNation";
    case 1: return n"MMMetaCorp";
    case 2: return n"MMJodes";
    case 3: return n"MMThelas";
    default: return n"";
  }
}

// What each nation respects, shown on its row the way Cyberbane shows a gang's code.
public func MMNationRespectKey(i: Int32) -> CName {
  switch i {
    case 0: return n"CyberbaneMadmax-Code-SnakeRespect";
    case 1: return n"CyberbaneMadmax-Code-MetaRespect";
    case 2: return n"CyberbaneMadmax-Code-JodesRespect";
    case 3: return n"CyberbaneMadmax-Code-ThelasRespect";
    default: return n"";
  }
}

// The work each nation brings, said on the Hub.
public func MMNationWorkKey(i: Int32) -> CName {
  switch i {
    case 0: return n"CyberbaneMadmax-Work-Snake";
    case 1: return n"CyberbaneMadmax-Work-Meta";
    case 2: return n"CyberbaneMadmax-Work-Jodes";
    case 3: return n"CyberbaneMadmax-Work-Thelas";
    default: return n"";
  }
}

// MADMAX's word from the road: a nomad radio relay that passes news between the clans. Its own contact, never
// Cyberbane's Badlands broker.
public func MMRelaySender() -> CName = n"MMRelay"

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

public func MMBandMeansKey(band: Int32) -> CName {
  switch band {
    case 0: return n"CyberbaneMadmax-Band-ShutOutMeans";
    case 1: return n"CyberbaneMadmax-Band-StrangerMeans";
    case 2: return n"CyberbaneMadmax-Band-KnownMeans";
    case 3: return n"CyberbaneMadmax-Band-TrustedMeans";
    default: return n"CyberbaneMadmax-Band-FamilyMeans";
  }
}

// The bit a band is remembered by once reached; 0 for the bands below Known.
public func MMBandBit(band: Int32) -> Int32 {
  if band == MMBandKnown() { return 1; }
  if band == MMBandTrusted() { return 2; }
  if band == MMBandFamily() { return 4; }
  return 0;
}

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

// A nation as one bit of a set of them, kept in an Int32 (the cold shoulder's nations).
public func MMNationBit(i: Int32) -> Int32 {
  switch i {
    case 0: return 1;
    case 1: return 2;
    case 2: return 4;
    case 3: return 8;
    default: return 0;
  }
}

public func MMAllNationsMask() -> Int32 = 15

public func MMMaskHas(mask: Int32, bit: Int32) -> Bool {
  return bit > 0 && (mask / bit) % 2 == 1;
}
