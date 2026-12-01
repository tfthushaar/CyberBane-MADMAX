module CyberbaneMadmax

// Who and what the road puts in the world: the game's own records, each checked against its TweakDB by script.
// People are generic combat records, never a story character's; cars are the ones Cyberbane already sends each faction
// in, plus the game's own freight trucks.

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

// The corporation's id in the signals between the expansions, whether or not anybody registered it.
public func MMCorpSignalId(corp: Int32) -> CName {
  switch corp {
    case 0: return n"Militech";
    case 1: return n"Biotechnica";
    case 2: return n"Arasaka";
    default: return n"KangTao";
  }
}

// The convoy corporation a signal names, -1 for any other.
public func MMCorpOfSignal(faction: CName) -> Int32 {
  let i = 0;
  while i < 4 {
    if Equals(MMCorpSignalId(i), faction) {
      return i;
    }
    i += 1;
  }
  return -1;
}

// Any corporation a signal names, by its own name: the four with freight on the road, and Petrochem.
public func MMCorpLabel(corp: CName) -> String {
  let i = MMCorpOfSignal(corp);
  if i >= 0 {
    return MMT(MMCorpNameKey(i));
  }
  return Equals(corp, n"Petrochem") ? MMT(n"CyberbaneMadmax-Corp-Petrochem") : NameToString(corp);
}

public func MMCorpNameKey(corp: Int32) -> CName {
  switch corp {
    case 0: return n"CyberbaneMadmax-Corp-Militech";
    case 1: return n"CyberbaneMadmax-Corp-Biotechnica";
    case 2: return n"CyberbaneMadmax-Corp-Arasaka";
    default: return n"CyberbaneMadmax-Corp-KangTao";
  }
}

// The band with the offering nation a convoy of this corporation needs.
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

// A nomad freight truck, driven by Aldecaldos for another nation, with an escort car when the convoy can be on V's side
// (otherwise its escorts would be turned on V in a fight).
public func MMNomadHaul(escort: Bool) -> array<TweakDBID> {
  let v: array<TweakDBID>;
  ArrayPush(v, t"Vehicle.v_utility4_kaukaz_zeya_freight");
  if escort {
    ArrayPush(v, t"Vehicle.cs_savable_thorton_colby_nomad");
  }
  return v;
}

// An Aldecaldo caravan between camps, in the clan's own cars: two or three when the convoy can be on V's side, one
// otherwise.
public func MMCaravanCars(full: Bool) -> array<TweakDBID> {
  let v: array<TweakDBID>;
  ArrayPush(v, t"Vehicle.cs_savable_thorton_galena_nomad");
  if full {
    ArrayPush(v, t"Vehicle.cs_savable_thorton_colby_nomad");
    if RandF() < 0.5 {
      ArrayPush(v, t"Vehicle.cs_savable_quadra_type66_nomad");
    }
  }
  return v;
}

// The one the raffen took from a camp, held at their hold-out until V pays or comes for them.
public func MMCaptive() -> array<TweakDBID> {
  let c: array<TweakDBID>;
  ArrayPush(c, t"Character.adelcaldos_grunt1_ranged1_nova_wa");
  return c;
}

// Who the Aldecaldos send to ride in V's crew once V is kin: one of their fighters, as one of Cyberbane's own members.
public func MMKinRecord(roll: Int32) -> TweakDBID {
  return roll % 2 == 0 ? t"Character.adelcaldos_grunt2_ranged2_copperhead_ma" : t"Character.adelcaldos_grunt1_ranged1_pulsar_wa";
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

// ---- Biotechnica's field crew in the flats: its hired security, who count for no corporation in the game ----------

public func MMFieldGuards() -> array<TweakDBID> {
  return MMConvoyCrew(MMCorpBiotechnica());
}

// Whose people chase a truck carrying somebody out of the city: the corporation's own, or Militech's contractors for one
// with none of its own on the road.
public func MMPursuerCorp(corp: CName) -> Int32 {
  if Equals(corp, n"Arasaka") { return MMCorpArasaka(); }
  if Equals(corp, n"KangTao") { return MMCorpKangTao(); }
  return MMCorpMilitech();
}

// Somebody on their way out of the city, walking with V to the truck: a corporate employee who can hold a pistol, or a
// worker from a family in trouble.
public func MMExodusPerson(corpo: Bool, roll: Int32) -> TweakDBID {
  if corpo {
    return roll % 2 == 0 ? t"Character.civilianguard_corporat_ranged1_ma" : t"Character.civilianguard_corporat_ranged1_wa";
  }
  return t"Character.civilianguard_service_worker_ranged1_ma";
}

// The corporation each nation hates most, as the Corpo Expansion has it too.
public func MMNationHates(nation: Int32) -> CName {
  switch nation {
    case 1: return n"Arasaka";
    case 3: return n"Biotechnica";
    default: return n"Militech";
  }
}

// A corporation's page on the Corpo Expansion's Partner Net site.
public func MMPartnerNetAddress(corp: CName) -> String {
  return "NETdir://partners.net/" + StrLower(NameToString(corp));
}
