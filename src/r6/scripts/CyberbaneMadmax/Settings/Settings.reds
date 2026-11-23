module CyberbaneMadmax

// MADMAX's own page in Mod Settings, "CyberBane MADMAX". Mod Settings finds this class by its annotations; MMSystem makes
// one each session and registers it (Core/Bridge.reds, only when Mod Settings is installed). Without Mod Settings every value
// is its default. Each setting is one block, its annotations straight above its field: an annotation binds to the next
// field declared, so nothing may ever be put between them.
//
// Cyberbane's own switches still apply on top of these: its master switch, Where messages go, How much you hear and Freeze
// reputation.

public class MMSettings {
  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-Enabled")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-Enabled-Desc")
  public let enabled: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-General")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-Texts")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-Texts-Desc")
  public let texts: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Nations")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-Nations")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-Nations-Desc")
  public let nations: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Nations")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-RaffenWord")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-RaffenWord-Desc")
  public let raffenWord: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Nations")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-NomadBlood")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-NomadBlood-Desc")
  public let nomadBlood: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Nations")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-NationScale")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-NationScale-Desc")
  @runtimeProperty("ModSettings.step", "0.25")
  @runtimeProperty("ModSettings.min", "0.25")
  @runtimeProperty("ModSettings.max", "3.0")
  public let nationScale: Float = 1.0;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-Jobs")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-Jobs-Desc")
  public let jobs: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-JobOften")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-JobOften-Desc")
  @runtimeProperty("ModSettings.step", "0.25")
  @runtimeProperty("ModSettings.min", "0.25")
  @runtimeProperty("ModSettings.max", "3.0")
  public let jobOften: Float = 1.0;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-JobConvoys")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-JobConvoys-Desc")
  public let jobConvoys: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-JobCamps")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-JobCamps-Desc")
  public let jobCamps: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-NightRaids")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-NightRaids-Desc")
  public let nightRaids: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-JobStars")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-JobStars-Desc")
  public let jobStars: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-JobHauls")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-JobHauls-Desc")
  public let jobHauls: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-JobHunts")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-JobHunts-Desc")
  public let jobHunts: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-Share")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-Share-Desc")
  public let share: Bool = true;
}
