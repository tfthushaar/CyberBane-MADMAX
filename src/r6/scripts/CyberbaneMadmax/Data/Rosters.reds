module CyberbaneMadmax

// Who and what the road's jobs put in the world: the game's own records only (nomad.md 4), each checked against the
// game's TweakDB by script before it went in. People are generic combat records (never a story character's); cars are the
// ones Cyberbane already sends each faction in (Data/FactionProfiles.reds), plus the game's own freight trucks.

// ---- The corporations a convoy can belong to ----------------------------------------------------------------------

public func MMCorpMilitech() -> Int32 = 0
public func MMCorpBiotechnica() -> Int32 = 1
public func MMCorpArasaka() -> Int32 = 2
public func MMCorpKangTao() -> Int32 = 3

// Cyberbane's faction for a convoy's people (whose grudge it feeds), n"" for Biotechnica's hired guards.
public func MMCorpFaction(corp: Int32) -> CName {
  switch corp {
    case 0: return n"Militech";
    case 2: return n"Arasaka";
    case 3: return n"KangTao";
    default: return n"";
  }
}

public func MMCorpNameKey(corp: Int32) -> CName {
  switch corp {
    case 0: return n"CyberbaneMadmax-Corp-Militech";
    case 1: return n"CyberbaneMadmax-Corp-Biotechnica";
    case 2: return n"CyberbaneMadmax-Corp-Arasaka";
    default: return n"CyberbaneMadmax-Corp-KangTao";
  }
}

// The band of standing with the offering nation a convoy of this corporation needs (nomad.md 8.11).
public func MMCorpBandNeeded(corp: Int32) -> Int32 {
  switch corp {
    case 1: return MMBandStranger();
    case 3: return MMBandTrusted();
    default: return MMBandKnown();
  }
}

// The loot tier a broken convoy leaves (Cyberbane's tiers, 1 to 5).
public func MMCorpLootTier(corp: Int32) -> Int32 {
  switch corp {
    case 1: return 2;
    case 3: return 4;
    default: return 3;
  }
}

// What a convoy's cargo is worth to the nation that tipped V off, in eddies: the Share is a part of it.
public func MMCorpCargoValue(corp: Int32) -> Int32 {
  switch corp {
    case 1: return 4000;
    case 3: return 12000;
    default: return 8000;
  }
}

// The lead truck, then the escorts, by corporation. A heavier lead once V is Trusted with the nation.
public func MMConvoyVehicles(corp: Int32, heavy: Bool) -> array<TweakDBID> {
  let v: array<TweakDBID>;
  if corp == MMCorpMilitech() {
    ArrayPush(v, heavy ? t"Vehicle.v_utility4_militech_behemoth" : t"Vehicle.cs_savable_kaukaz_bratsk_containers");
    ArrayPush(v, t"Vehicle.v_standard3_chevalier_emperor_militech");
    if heavy {
      ArrayPush(v, t"Vehicle.v_standard3_militech_hellhound");
    }
    return v;
  }
  if corp == MMCorpBiotechnica() {
    ArrayPush(v, t"Vehicle.v_utility4_kaukaz_zeya_barrels");
    ArrayPush(v, t"Vehicle.cs_savable_villefort_columbus");
    return v;
  }
  if corp == MMCorpArasaka() {
    ArrayPush(v, t"Vehicle.cs_savable_kaukaz_zeya_container");
    ArrayPush(v, t"Vehicle.cs_savable_villefort_columbus_arasaka");
    if heavy {
      ArrayPush(v, t"Vehicle.v_standard2_villefort_cortes_arasaka");
    }
    return v;
  }
  ArrayPush(v, t"Vehicle.v_utility4_militech_behemoth_kangtao");
  ArrayPush(v, t"Vehicle.cs_savable_villefort_columbus_kangtao");
  ArrayPush(v, t"Vehicle.cs_savable_villefort_cortes_kangtao");
  return v;
}

public func MMConvoyCrew(corp: Int32) -> array<TweakDBID> {
  let c: array<TweakDBID>;
  if corp == MMCorpMilitech() {
    ArrayPush(c, t"Character.militech_ranger1_ranged1_saratoga_ma");
    ArrayPush(c, t"Character.militech_ranger2_ranged2_ajax_ma");
    ArrayPush(c, t"Character.militech_ranger1_ranged1_lexington_ma");
    ArrayPush(c, t"Character.militech_enforcer2_shotgun2_tactician_mah_rare");
    return c;
  }
  if corp == MMCorpBiotechnica() {
    ArrayPush(c, t"Character.bls_se_security_security2_ranged2_ajax_ma");
    ArrayPush(c, t"Character.bls_se_security_guard1_ranged1_nue_wa");
    return c;
  }
  if corp == MMCorpArasaka() {
    ArrayPush(c, t"Character.arasaka_security1_ranged1_shingen_ma");
    ArrayPush(c, t"Character.arasaka_ranger1_ranged2_masamune_ma");
    ArrayPush(c, t"Character.arasaka_ranger1_ranged2_shingen_wa");
    ArrayPush(c, t"Character.arasaka_soldier2_shotgun2_tactician_mah_rare");
    return c;
  }
  ArrayPush(c, t"Character.kangtao_ranger1_ranged2_dian_ma");
  ArrayPush(c, t"Character.kangtao_soldier2_shotgun2_zhuo_mah_rare");
  ArrayPush(c, t"Character.kangtao_ranger1_ranged2_dian_ma");
  return c;
}

// ---- The clans ---------------------------------------------------------------------------------------------------

public func MMAldecaldoCrew() -> array<TweakDBID> {
  let c: array<TweakDBID>;
  ArrayPush(c, t"Character.adelcaldos_grunt1_ranged1_nova_ma");
  ArrayPush(c, t"Character.adelcaldos_grunt1_ranged1_pulsar_wa");
  ArrayPush(c, t"Character.adelcaldos_grunt2_ranged2_copperhead_ma");
  ArrayPush(c, t"Character.adelcaldos_driver_shotgun2_tactician_ma");
  ArrayPush(c, t"Character.adelcaldos_grunt1_ranged1_nova_wa");
  ArrayPush(c, t"Character.adelcaldos_grunt2_ranged2_sidewinder_ma");
  return c;
}

// A nomad freight truck, driven by Aldecaldos for another nation (nomad.md 6.1). One truck and no escort car: when a
// convoy comes to a fight its escorts are turned on V (CBConvoyContact), which is right for a corporation's convoy and
// wrong for the one V is riding with.
public func MMNomadHaul() -> array<TweakDBID> {
  let v: array<TweakDBID>;
  ArrayPush(v, t"Vehicle.v_utility4_kaukaz_zeya_freight");
  return v;
}

// ---- The raffen ---------------------------------------------------------------------------------------------------

public func MMWraithCrew() -> array<TweakDBID> {
  let c: array<TweakDBID>;
  ArrayPush(c, t"Character.wraiths_grunt1_ranged1_nova_ma");
  ArrayPush(c, t"Character.wraiths_grunt1_melee1_tireiron_ma");
  ArrayPush(c, t"Character.wraiths_grunt2_ranged2_copperhead_ma");
  ArrayPush(c, t"Character.wraiths_grunt1_ranged1_pulsar_wa");
  ArrayPush(c, t"Character.wraiths_grunt2_melee2_crowbar_wa");
  ArrayPush(c, t"Character.wraiths_operator3_shotgun2_crusher_ma_rare");
  return c;
}

// The one who leads a second wave, once V's name carries.
public func MMWraithElite(roll: Int32) -> TweakDBID {
  return roll % 2 == 0 ? t"Character.wraiths_strong_gunner3_hmg_mb_elite" : t"Character.wraiths_strongarms_hmelee3_fists_mb_elite";
}

// ---- A corporate recovery team, and the AV that came down -----------------------------------------------------------

public func MMRecoveryCrew(corp: Int32) -> array<TweakDBID> {
  return MMConvoyCrew(corp);
}

public func MMDownedAv(corp: Int32) -> TweakDBID {
  return corp == MMCorpMilitech() ? t"Vehicle.av_militech_manticore_no_thruster" : t"Vehicle.av_zetatech_atlus_no_thruster";
}
