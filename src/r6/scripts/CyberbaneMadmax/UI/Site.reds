module CyberbaneMadmax

@if(ModuleExists("BrowserExtension.Classes"))
import BrowserExtension.Classes.*
@if(ModuleExists("BrowserExtension.DataStructures"))
import BrowserExtension.DataStructures.*
@if(ModuleExists("BrowserExtension.System"))
import BrowserExtension.System.*

// The Nomad Relay: MADMAX's site on every computer's browser, through the Browser Extension Framework.
// Its pages are MADMAX's own data (MMPage), drawn fresh each time one is opened and let go when the browser moves on.
// Nothing of the game's own pages is touched, and a button only runs on the next frame, never inside the click.

public func MMSiteAddress() -> String = "NETdir://nomadrelay.net"

public func MMSiteAddressOf(page: Int32) -> String {
  if page == MMPageRoad() { return MMSiteAddress() + "/road"; }
  if page == MMPageClans() { return MMSiteAddress() + "/clans"; }
  return MMSiteAddress();
}

public func MMSitePageOf(address: String) -> Int32 {
  if StrContains(address, "/road") { return MMPageRoad(); }
  if StrContains(address, "/clans") { return MMPageClans(); }
  return MMPageNations();
}

public func MMSiteNavKey(page: Int32) -> CName {
  if page == MMPageRoad() { return n"CyberbaneMadmax-Site-NavRoad"; }
  if page == MMPageClans() { return n"CyberbaneMadmax-Site-NavClans"; }
  return n"CyberbaneMadmax-Site-NavNations";
}

@if(ModuleExists("BrowserExtension.System") && ModuleExists("Cyberbane.Api"))
public class MMRelaySite extends BrowserEventsListener {
  private let m_page: Int32;
  private let m_address: String;
  private let m_links: array<String>;

  public func Init(logic: ref<BrowserGameController>) {
    super.Init(logic);
    this.m_siteData.address = MMSiteAddress();
    this.m_siteData.shortName = MMT(n"CyberbaneMadmax-Site-Name");
  }

  public func GetWebPage(address: String) -> ref<inkCompoundWidget> {
    let page = MMSitePageOf(address);
    this.m_page = page;
    this.m_address = address;
    let game = GetGameInstance();
    let sys = MMSystem.Get(game);
    let core = IsDefined(sys) ? sys.Core() : null;
    let data = IsDefined(core) && sys.Settings().enabled ? core.SitePage(game, page) : null;
    return this.Draw(page, data);
  }

  // A button or a link, run on the next frame: the page it sits on is replaced by the reload.
  public func Run(page: Int32, action: Int32, address: String) -> Void {
    let game = GetGameInstance();
    if action >= 0 {
      let sys = MMSystem.Get(game);
      let core = IsDefined(sys) ? sys.Core() : null;
      if IsDefined(core) {
        core.SiteAction(game, page, action);
      }
    }
    let browser = this.m_deviceLogicController;
    if IsDefined(browser) {
      browser.LoadPageByAddress(address);
    }
  }

  // ---- Drawing ------------------------------------------------------------------------------------------------

  private func Draw(page: Int32, data: ref<MMPage>) -> ref<inkCompoundWidget> {
    let root = new inkCanvas();
    root.SetName(n"mmRelay");
    root.SetAnchor(inkEAnchor.Fill);
    let back = new inkRectangle();
    back.SetAnchor(inkEAnchor.Fill);
    back.SetTintColor(new HDRColor(0.035, 0.045, 0.06, 1.0));
    back.SetInteractive(false);
    back.Reparent(root, -1);
    let col = new inkVerticalPanel();
    col.SetAnchor(inkEAnchor.TopLeft);
    col.SetMargin(new inkMargin(120.0, 90.0, 0.0, 0.0));
    col.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 18.0));
    col.Reparent(root, -1);
    this.Text(col, MMT(n"CyberbaneMadmax-Site-Name"), 84, n"Semibold", MMSiteCyan());
    this.Text(col, MMT(n"CyberbaneMadmax-Site-Tagline"), 40, n"Medium", MMSiteDim());
    let nav = new inkHorizontalPanel();
    nav.SetChildMargin(new inkMargin(0.0, 0.0, 70.0, 0.0));
    nav.SetMargin(new inkMargin(0.0, 24.0, 0.0, 36.0));
    nav.Reparent(col, -1);
    let i = 0;
    while i < MMPageCount() {
      let link = this.Text(nav, MMT(MMSiteNavKey(i)), 48, n"Semibold", i == page ? MMSiteAmber() : MMSiteCyan());
      if i != page {
        this.Hook(link, StringToName("mmnav" + IntToString(i)));
      }
      i += 1;
    }
    if !IsDefined(data) {
      this.Line(col, MMT(n"CyberbaneMadmax-Site-Off"), MMSiteText());
      return root;
    }
    this.Text(col, data.title, 66, n"Semibold", MMSiteText());
    if StrLen(data.subtitle) > 0 {
      this.Text(col, data.subtitle, 46, n"Medium", MMSiteAmber());
    }
    for line in data.lines {
      this.Line(col, line, MMSiteText());
    }
    let k = 0;
    for label in data.actions {
      let button = this.Text(col, MMTf(n"CyberbaneMadmax-Site-Button", [label]), 48, n"Semibold", MMSiteAmber());
      button.SetMargin(new inkMargin(0.0, 24.0, 0.0, 0.0));
      this.Hook(button, StringToName("mmact" + IntToString(k)));
      k += 1;
    }
    // Another expansion's data stays on its own site: a link to it, only where that site is on this browser.
    this.m_links = data.linkTo;
    let n = Min(ArraySize(data.links), ArraySize(data.linkTo));
    let l = 0;
    while l < n {
      if this.SiteHere(data.linkTo[l]) {
        let link = this.Text(col, data.links[l], 44, n"Medium", MMSiteCyan());
        link.SetMargin(new inkMargin(0.0, 20.0, 0.0, 0.0));
        this.Hook(link, StringToName("mmlink" + IntToString(l)));
      }
      l += 1;
    }
    return root;
  }

  private func SiteHere(address: String) -> Bool {
    let device = this.m_deviceObject;
    if !IsDefined(device) {
      return false;
    }
    let sys = BrowserExtensionSystem.GetInstance(device);
    if !IsDefined(sys) {
      return false;
    }
    let sites = sys.GetSitesData(device);
    for site in sites {
      if StrLen(site.address) > 0 && StrBeginsWith(address, site.address) {
        return true;
      }
    }
    return false;
  }

  private func Text(parent: ref<inkCompoundWidget>, text: String, size: Int32, style: CName, tint: HDRColor) -> ref<inkText> {
    let t = new inkText();
    t.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    t.SetFontStyle(style);
    t.SetFontSize(size);
    t.SetTintColor(tint);
    t.SetText(text);
    t.SetAnchor(inkEAnchor.TopLeft);
    t.SetInteractive(false);
    t.Reparent(parent, -1);
    return t;
  }

  private func Line(parent: ref<inkCompoundWidget>, text: String, tint: HDRColor) -> Void {
    let t = this.Text(parent, text, 42, n"Medium", tint);
    t.SetWrapping(true, 1900.0);
  }

  private func Hook(w: ref<inkWidget>, name: CName) -> Void {
    w.SetName(name);
    w.SetInteractive(true);
    w.RegisterToCallback(n"OnRelease", this, n"MMOnSiteClick");
    w.RegisterToCallback(n"OnHoverOver", this, n"MMOnSiteHoverOver");
    w.RegisterToCallback(n"OnHoverOut", this, n"MMOnSiteHoverOut");
  }

  // ---- Input --------------------------------------------------------------------------------------------------

  protected cb func MMOnSiteClick(e: ref<inkPointerEvent>) -> Bool {
    // `click` only: a release comes once for every action bound to the button.
    if !IsDefined(e) || !e.IsAction(n"click") {
      return false;
    }
    let target = e.GetCurrentTarget();
    if !IsDefined(target) {
      return false;
    }
    let name = NameToString(target.GetName());
    let later = new MMSiteLater();
    later.site = this;
    later.page = this.m_page;
    later.action = -1;
    later.address = this.m_address;
    if StrBeginsWith(name, "mmnav") {
      later.address = MMSiteAddressOf(StringToInt(StrAfterFirst(name, "mmnav"), 0));
    } else if StrBeginsWith(name, "mmlink") {
      let l = StringToInt(StrAfterFirst(name, "mmlink"), -1);
      if l < 0 || l >= ArraySize(this.m_links) {
        return false;
      }
      later.address = this.m_links[l];
    } else {
      if !StrBeginsWith(name, "mmact") {
        return false;
      }
      later.action = StringToInt(StrAfterFirst(name, "mmact"), -1);
    }
    e.Handle();
    let browser = this.m_deviceLogicController;
    if IsDefined(browser) {
      browser.PlaySound(n"Button", n"OnPress");
    }
    let ds = GameInstance.GetDelaySystem(GetGameInstance());
    if IsDefined(ds) {
      ds.DelayCallbackNextFrame(later);
    }
    return true;
  }

  protected cb func MMOnSiteHoverOver(e: ref<inkPointerEvent>) -> Bool {
    let target = IsDefined(e) ? e.GetCurrentTarget() : null;
    if IsDefined(target) {
      target.SetOpacity(0.7);
    }
    return false;
  }

  protected cb func MMOnSiteHoverOut(e: ref<inkPointerEvent>) -> Bool {
    let target = IsDefined(e) ? e.GetCurrentTarget() : null;
    if IsDefined(target) {
      target.SetOpacity(1.0);
    }
    return false;
  }
}

@if(ModuleExists("BrowserExtension.System") && ModuleExists("Cyberbane.Api"))
public class MMSiteLater extends DelayCallback {
  public let site: wref<MMRelaySite>;
  public let page: Int32;
  public let action: Int32;
  public let address: String;

  public func Call() -> Void {
    let s = this.site;
    if IsDefined(s) {
      s.Run(this.page, this.action, this.address);
    }
  }
}

public func MMSiteCyan() -> HDRColor = new HDRColor(0.3686, 0.9647, 1.1888, 1.0)
public func MMSiteAmber() -> HDRColor = new HDRColor(1.0, 0.70, 0.30, 1.0)
public func MMSiteText() -> HDRColor = new HDRColor(0.86, 0.88, 0.90, 1.0)
public func MMSiteDim() -> HDRColor = new HDRColor(0.45, 0.55, 0.60, 1.0)

// Every computer's browser carries the site while it is open, and lets it go when it closes, so nothing builds up.
@if(ModuleExists("BrowserExtension.System") && ModuleExists("Cyberbane.Api"))
@addField(BrowserGameController)
private let m_mmRelay: ref<MMRelaySite>;

@if(ModuleExists("BrowserExtension.System") && ModuleExists("Cyberbane.Api"))
@wrapMethod(BrowserGameController)
protected cb func OnInitialize() -> Bool {
  wrappedMethod();   // as a statement: never typed off what the game's event returns
  if IsDefined(this.GetOwnerEntity() as GameObject) {
    this.m_mmRelay = new MMRelaySite();
    this.m_mmRelay.Init(this);
  }
  return true;
}

@if(ModuleExists("BrowserExtension.System") && ModuleExists("Cyberbane.Api"))
@wrapMethod(BrowserGameController)
protected cb func OnUninitialize() -> Bool {
  wrappedMethod();
  if IsDefined(this.m_mmRelay) {
    this.m_mmRelay.Uninit();
    this.m_mmRelay = null;
  }
  return true;
}
