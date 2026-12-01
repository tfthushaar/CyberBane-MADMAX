module CyberbaneMadmax

// MADMAX's own page in Mod Settings, "CyberBane MADMAX".
// Each setting is one block with its annotations straight above its field, since an annotation binds to the next field
// declared. Without Mod Settings every value is its default; Cyberbane's own switches still apply on top.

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

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-Claims")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-Claims-Desc")
  public let claims: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-Ransoms")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-Ransoms-Desc")
  public let ransoms: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-Storms")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-Storms-Desc")
  public let storms: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-JobBorder")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-JobBorder-Desc")
  public let jobBorder: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-JobExodus")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-JobExodus-Desc")
  public let jobExodus: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Road")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-JobFields")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-JobFields-Desc")
  public let jobFields: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Nations")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-BloodPrice")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-BloodPrice-Desc")
  public let bloodPrice: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Nations")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-Caravans")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-Caravans-Desc")
  public let caravans: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Nations")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-Fire")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-Fire-Desc")
  public let fire: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Nations")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-DogSoldiers")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-DogSoldiers-Desc")
  public let dogSoldiers: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Nations")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-CrewKin")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-CrewKin-Desc")
  public let crewKin: Bool = true;

  @runtimeProperty("ModSettings.mod", "CyberBane MADMAX")
  @runtimeProperty("ModSettings.category", "CyberbaneMadmax-Settings-Category-Nations")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.displayName", "CyberbaneMadmax-Settings-Warlords")
  @runtimeProperty("ModSettings.description", "CyberbaneMadmax-Settings-Warlords-Desc")
  public let warlords: Bool = true;
}
