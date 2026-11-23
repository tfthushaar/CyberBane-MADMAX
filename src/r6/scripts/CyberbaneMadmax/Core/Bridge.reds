module CyberbaneMadmax

// The one place the always-compiled half meets the guarded half.
//
// Each function comes as a pair: the real one when Cyberbane's API module is in the build, and one that does nothing when
// it is not, so the code calling it compiles either way. Mod Settings is optional the same way: without it MADMAX runs on
// its defaults, and the settings class still exists for any menu that reads its annotations.

@if(ModuleExists("Cyberbane.Api"))
public func MMMakeCore() -> ref<MMCoreBase> {
  return new MMCore();
}

@if(!ModuleExists("Cyberbane.Api"))
public func MMMakeCore() -> ref<MMCoreBase> {
  return null;
}

// The road's jobs need API level 2 (Cyberbane 2.7.5): its tick, places, sides, vehicles and loot.
@if(ModuleExists("Cyberbane.Api2"))
public func MMMakeJobs() -> ref<MMJobsBase> {
  return new MMJobs();
}

@if(!ModuleExists("Cyberbane.Api2"))
public func MMMakeJobs() -> ref<MMJobsBase> {
  return null;
}

@if(ModuleExists("ModSettingsModule"))
public func MMSettingsListen(s: ref<IScriptable>) -> Void {
  if IsDefined(s) {
    ModSettings.RegisterListenerToClass(s);
    ModSettings.RegisterListenerToModifications(s);
  }
}

@if(!ModuleExists("ModSettingsModule"))
public func MMSettingsListen(s: ref<IScriptable>) -> Void {
}

@if(ModuleExists("ModSettingsModule"))
public func MMSettingsUnlisten(s: ref<IScriptable>) -> Void {
  if IsDefined(s) {
    ModSettings.UnregisterListenerToClass(s);
    ModSettings.UnregisterListenerToModifications(s);
  }
}

@if(!ModuleExists("ModSettingsModule"))
public func MMSettingsUnlisten(s: ref<IScriptable>) -> Void {
}
