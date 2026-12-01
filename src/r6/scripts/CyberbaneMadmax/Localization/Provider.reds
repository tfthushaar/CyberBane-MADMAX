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
