module CyberbaneMadmax

import Codeware.Localization.*

// MADMAX's text, through a Codeware localization provider of its own.
// Its keys never collide with Cyberbane's, and the game's lookup is shared, so Cyberbane's Hub and phone show MADMAX's
// lines from the keys it hands them. English for every language until a translation exists.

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
