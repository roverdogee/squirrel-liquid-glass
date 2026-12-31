import AppKit
import Foundation

@main
struct TestAppearance {
  static func main() throws {
    let args = CommandLine.arguments
    let bundle = URL(fileURLWithPath: args[1], isDirectory: true)
    let user = URL(fileURLWithPath: args[2], isDirectory: true)
    let fm = FileManager.default
    let original = try Data(contentsOf: user.appendingPathComponent("squirrel.custom.yaml"))
    let store = GlassFirstLaunch(userDir: user, supportDir: user.deletingLastPathComponent().appendingPathComponent("Appearance"))
    let prepared = try store.prepare()
    precondition(prepared)
    let api = rime_get_api_stdbool().pointee
    var traits = RimeTraits.rimeStructInit()
    traits.setCString(bundle.path, to: \.shared_data_dir)
    traits.setCString(user.path, to: \.user_data_dir)
    traits.setCString(user.path, to: \.log_dir)
    traits.setCString("rime.glass-appearance-test", to: \.app_name)
    api.setup(&traits)
    api.deployer_initialize(nil)
    api.initialize(nil)
    defer { api.finalize() }
    let skipVersion = fm.fileExists(atPath: user.appendingPathComponent("squirrel.yaml").path)
    precondition(api.deploy_config_file("squirrel.yaml", skipVersion ? "" : "config_version"))
    let config = SquirrelConfig()
    precondition(config.openBaseConfig())
    defer { config.close() }
    let lightName = config.getString("style/color_scheme")
    let darkName = config.getString("style/color_scheme_dark")
    let old = SquirrelTheme()
    old.load(config: config, dark: false)
    let switched = try config.applyInitialAppearance(store, bundle: bundle)
    precondition(switched && config.glassPalette != nil)
    let day = SquirrelTheme(), night = SquirrelTheme()
    day.load(config: config, dark: false)
    night.load(config: config, dark: true)
    precondition(!day.linear && day.translucency && night.translucency && night.available)
    precondition(day.backgroundColor != night.backgroundColor)
    precondition(day.linespace == 8 && night.linespace == 8)
    precondition(config.getString("style/color_scheme") == lightName && config.getString("style/color_scheme_dark") == darkName)
    let saved = try Data(contentsOf: store.backupURL.appendingPathComponent("squirrel.custom.yaml"))
    let live = try Data(contentsOf: user.appendingPathComponent("squirrel.custom.yaml"))
    precondition(saved == original && live == original)
    print("PASS original configuration unchanged, backup identical, distinct glass palettes in memory")
    config.close()
    let again = try store.prepare()
    precondition(again && config.openBaseConfig())
    let second = try config.applyInitialAppearance(store, bundle: bundle)
    precondition(second)
    try store.restore()
    config.close()
    let after = try store.prepare()
    precondition(!after && config.openBaseConfig())
    let restored = SquirrelTheme()
    restored.load(config: config, dark: false)
    precondition(config.glassPalette == nil && restored.linear == old.linear && restored.backgroundColor == old.backgroundColor)
    precondition(config.getString("style/color_scheme") == lightName)
    let alternate = GlassFirstLaunch(userDir: user, supportDir: user.deletingLastPathComponent().appendingPathComponent("AnotherAccount"))
    let values = try [alternate.prepare(),
                      alternate.keepAppearance(light: lightName,dark: darkName),
                      alternate.keepAppearance(light: "different-theme",dark: nil),
                      alternate.keepAppearance(light: lightName,dark: darkName), alternate.prepare()]
    precondition(values == [true,true,false,false,false])
    print("PASS restart, restore, account isolation, and later manual choice takes precedence")
  }
}
