module CyberbaneMadmax

import Codeware.Localization.*

// MADMAX's text, through Codeware's localization: a provider of its own with its own keys (CyberbaneMadmax-<Area>-<Id>),
// so it never writes over Cyberbane's. The game's lookup is shared, which is how Cyberbane's Hub, History and phone show
// MADMAX's lines from the keys MADMAX hands them.
//
// English only for now, and the fallback for every language: a key a later translation lacks shows in English.

public class MMLocalizationProvider extends ModLocalizationProvider {
  private let m_english: ref<ModLocalizationPackage>;

  public func GetPackage(language: CName) -> ref<ModLocalizationPackage> {
    if !IsDefined(this.m_english) {
      this.m_english = new MMLocalizationEnUs();
    }
    return this.m_english;
  }

  public func GetFallback() -> CName {
    return n"en-us";
  }
}
