module CyberbaneMadmax

import Codeware.Localization.*

// MADMAX's text, through a Codeware localization provider of its own.
// English is the package in en-us/English.reds; any other language is a translator's package found by its class name
// (CyberbaneMadmaxText_ and the language with an underscore, as English.reds explains), so a translation is a mod of its own and
// updating MADMAX never touches it. A language without one falls back to English, line by line.

public class MMLocalizationProvider extends ModLocalizationProvider {
  // Each package is made once a session: Codeware asks for a language's package more than once.
  private let m_english: ref<ModLocalizationPackage>;
  private let m_langs: array<CName>;
  private let m_packs: array<ref<ModLocalizationPackage>>;
  private let m_checked: Bool;

  public func GetPackage(language: CName) -> ref<ModLocalizationPackage> {
    if !this.m_checked {
      this.m_checked = true;
      MMTranslationCheck();
    }
    if Equals(language, n"en-us") {
      if !IsDefined(this.m_english) {
        this.m_english = new MMLocalizationEnUs();
      }
      return this.m_english;
    }
    let i = ArrayFindFirst(this.m_langs, language);
    if i >= 0 && i < ArraySize(this.m_packs) {
      return this.m_packs[i];
    }
    let found = MMFindTranslation(language, false);
    ArrayPush(this.m_langs, language);
    ArrayPush(this.m_packs, found);
    return found;
  }

  public func GetFallback() -> CName {
    return n"en-us";
  }
}

// A line without asking the game (MMT, when the game hands back nothing at all: on a setup whose mod texts never
// load the player read keys instead of words). Codeware's own table first, which holds the player's language and is
// filled by script even when the game's lookup is not (GetText answers the key itself for a key it lacks), then this
// mod's English, read from its own package, built once a launch and kept. "" for a key the English does not have.
public func MMOwnText(key: CName) -> String {
  let k = NameToString(key);
  let ls = LocalizationSystem.GetInstance(GetGameInstance());
  if IsDefined(ls) {
    let own = ls.GetText(k);
    if StrLen(own) > 0 && NotEquals(own, k) {
      return own;
    }
  }
  let pack = MMEnglishPack();
  if !IsDefined(pack) {
    return "";
  }
  let entries = pack.GetEntries(EntryType.Interface);
  let entry = IsDefined(entries) ? entries.Get(LocalizationEntry.Hash(k)) as LocalizationEntry : null;
  return IsDefined(entry) ? entry.GetVariant(PlayerGender.Default) : "";
}

// This mod's English package, built once a launch when first needed and kept (null during a world transition).
func MMEnglishPack() -> ref<ModLocalizationPackage> {
  let launch = MMLaunch.Get();
  if !IsDefined(launch) {
    return null;
  }
  let pack = launch.englishPack as ModLocalizationPackage;
  if !IsDefined(pack) {
    pack = new MMLocalizationEnUs();
    launch.englishPack = pack;
  }
  return pack;
}

// What a translator needs after an update, in the log as their package loads: how much of the English it covers, the
// lines still in English, keys the English does not have (misspelt, or lines MADMAX dropped), and lines that lost
// or gained a numbered slot, where a name or a number would go missing or {1} show as it is. The full lists:
// tools/translate.py check.
func MMTranslationReport(language: CName, pkg: ref<ModLocalizationPackage>) -> Void {
  let english = MMEnglishPack();
  if !IsDefined(english) || !IsDefined(pkg) {
    return;
  }
  let ours = english.GetEntries(EntryType.Interface);
  let theirs = pkg.GetEntries(EntryType.Interface);
  if !IsDefined(ours) || !IsDefined(theirs) {
    return;
  }
  let lang = NameToString(language);
  let total = 0;
  let missing = 0;
  let missingList = "";
  let slots = 0;
  let slotList = "";
  let englishLines = english.GetEntriesList(EntryType.Interface);   // a local, never a temporary (crash rules)
  for value in englishLines {
    let e = value as LocalizationEntry;
    if IsDefined(e) {
      total += 1;
      let hash = LocalizationEntry.Hash(e.GetKey());
      if !theirs.KeyExist(hash) {
        missing += 1;
        if missing <= 25 {
          missingList += (missing > 1 ? ", " : "") + e.GetKey();
        }
      } else {
        let t = theirs.Get(hash) as LocalizationEntry;
        let gap = "";
        if IsDefined(t) {
          gap = MMSlotGap(e.GetVariant(PlayerGender.Default), t.GetVariant(PlayerGender.Female));
          if StrLen(gap) == 0 {
            gap = MMSlotGap(e.GetVariant(PlayerGender.Default), t.GetVariant(PlayerGender.Male));
          }
        }
        if StrLen(gap) > 0 {
          slots += 1;
          if slots <= 25 {
            slotList += (slots > 1 ? ", " : "") + e.GetKey() + " (" + gap + ")";
          }
        }
      }
    }
  }
  let extra = 0;
  let extraList = "";
  let theirLines = pkg.GetEntriesList(EntryType.Interface);
  for value in theirLines {
    let t = value as LocalizationEntry;
    if IsDefined(t) && !ours.KeyExist(LocalizationEntry.Hash(t.GetKey())) {
      extra += 1;
      if extra <= 25 {
        extraList += (extra > 1 ? ", " : "") + t.GetKey();
      }
    }
  }
  MMLog.Info(s"\(lang): \(total - missing) of \(total) lines translated, \(missing) still in English.");
  if missing > 0 {
    MMLog.Info(s"\(lang), still in English\(missing > 25 ? " (the first 25)" : ""): \(missingList)");
  }
  if extra > 0 {
    MMLog.Info(s"\(lang), \(extra) keys MADMAX does not have (misspelt, or lines it dropped)\(extra > 25 ? ", the first 25" : ""): \(extraList)");
  }
  if slots > 0 {
    MMLog.Info(s"\(lang), \(slots) lines whose numbered slots differ from the English\(slots > 25 ? ", the first 25" : ""): \(slotList)");
  }
}

// The numbered slots ({0} to {9}) one line has and the other does not, as "{1} {2}"; "" when they match.
func MMSlotGap(english: String, theirs: String) -> String {
  let out = "";
  let i = 0;
  while i < 10 {
    let mark = "{" + IntToString(i) + "}";
    if NotEquals(StrContains(english, mark), StrContains(theirs, mark)) {
      out += (StrLen(out) > 0 ? " " : "") + mark;
    }
    i += 1;
  }
  return out;
}

// Is the game not handing mods their texts at all? Asked of a line every language has, once V is in the world (before
// the game's localization has loaded the answer is empty everywhere). Settled once a launch either way.
public func MMTextsDown() -> Bool {
  let launch = MMLaunch.Get();
  if !IsDefined(launch) {
    return false;
  }
  if launch.locState == 0 {
    if StrLen(GetLocalizedTextByKey(n"CyberbaneMadmax-Probe")) > 0 {
      launch.locState = 1;
    } else {
      let player = GetPlayer(GetGameInstance());
      if IsDefined(player) && player.IsAttached() {
        launch.locState = 2;
        FTLog("[MADMAX] The game is not handing mods their texts: lines are read from Codeware's table, or the English.");
      }
    }
  }
  return launch.locState == 2;
}

// A translator's package for a language, or null: a package class whose name ends in CyberbaneMadmaxText_<language>,
// whatever module it is in.
public func MMFindTranslation(language: CName, quiet: Bool) -> ref<ModLocalizationPackage> {
  let wanted = "CyberbaneMadmaxText_" + StrReplaceAll(NameToString(language), "-", "_");
  let classes = Reflection.GetDerivedClasses(n"Codeware.Localization.ModLocalizationPackage");
  if ArraySize(classes) == 0 {
    classes = Reflection.GetDerivedClasses(n"ModLocalizationPackage");
  }
  for cls in classes {
    if IsDefined(cls) && !cls.IsAbstract() && !cls.IsNative() && StrEndsWith(NameToString(cls.GetName()), wanted) {
      // MakeHandle is declared to return an ISerializable, which 2.5's declarations don't relate to the package, so the
      // compiler warns this cast "cannot succeed" (Cyberbane's loader carries the same warning). `as` checks the real
      // class when it runs, and MMTranslationCheck proves it once a launch.
      let pkg = cls.MakeHandle() as ModLocalizationPackage;
      if IsDefined(pkg) {
        if !quiet {
          MMLog.Info(s"Translation for \(NameToString(language)) loaded from \(NameToString(cls.GetName())).");
          MMTranslationReport(language, pkg);
        }
        return pkg;
      }
      if !quiet {
        MMLog.Info(s"Translation class \(NameToString(cls.GetName())) found for \(NameToString(language)), but it could not be made: English stays.");
      }
    }
  }
  return null;
}

// Once a launch: MADMAX's own one-line package, found and made the way a translation is, so the log says whether
// translations can load on this setup before anybody ships one.
public func MMTranslationCheck() -> Void {
  if IsDefined(MMFindTranslation(n"mm-check", true)) {
    MMLog.Info("Translations can load here: MADMAX's test package was made the way a translation is.");
  } else {
    MMLog.Info("Translations cannot load here: MADMAX's test package could not be made. Please report this with your log.");
  }
}

public class CyberbaneMadmaxText_mm_check extends ModLocalizationPackage {
  protected func DefineTexts() -> Void {
    this.Text("CyberbaneMadmax-LoaderCheck", "ok");
  }
}
