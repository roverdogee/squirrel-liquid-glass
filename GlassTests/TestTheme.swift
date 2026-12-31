import AppKit
import Foundation

@main
struct TestTheme {
  static func main() {
    let args = CommandLine.arguments
    guard args.count == 4 else { fatalError("expected shared-dir, user-dir and test name") }
    let api: RimeApi_stdbool = rime_get_api_stdbool().pointee
    var traits = RimeTraits.rimeStructInit()
    traits.setCString(args[1], to: \.shared_data_dir)
    traits.setCString(args[2], to: \.user_data_dir)
    traits.setCString(args[2], to: \.log_dir)
    traits.setCString("rime.liquidglass-test", to: \.app_name)
    api.setup(&traits)
    api.deployer_initialize(nil)
    api.initialize(nil)
    defer { api.finalize() }
    precondition(api.deploy_config_file("squirrel.yaml", "config_version"), "config deployment failed")
    let cfg = SquirrelConfig()
    precondition(cfg.openBaseConfig(), "config open failed")
    defer { cfg.close() }
    let light = SquirrelTheme()
    let dark = SquirrelTheme()
    light.load(config: cfg, dark: false)
    dark.load(config: cfg, dark: true)
    func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.0001 }
    switch args[3] {
    case "default":
      for theme in [light, dark] {
        precondition(theme.available && !theme.native && !theme.linear && theme.translucency)
        precondition(theme.linespace == 8 && near(theme.glassAlpha, 0.91))
        precondition(near(theme.borderLineWidth, 0.4) && theme.borderColor != nil)
        precondition(near(theme.alpha, 1))
        precondition(near(theme.highlightedBackColor!.alphaComponent, CGFloat(235) / 255))
      }
      precondition(light.backgroundColor != dark.backgroundColor)
    case "horizontal":
      for theme in [light, dark] {
        precondition(theme.available && theme.translucency && theme.linear && theme.linespace == 1)
        precondition(near(theme.glassAlpha, 0.68) && near(theme.borderLineWidth, 0.75))
        precondition(near(theme.alpha, 1))
      }
    case "precedence":
      precondition(light.glassAlpha == 0 && light.borderLineWidth == 0)
      precondition(dark.glassAlpha == 1 && near(dark.borderLineWidth, 0.6))
    case "thirdparty":
      precondition(light.glassAlpha == 1 && light.borderLineWidth == 3)
      precondition(!light.translucency && !dark.available && light.linespace == 6)
    default: fatalError("unknown test")
    }
    print("PASS \(args[3])  light alpha=\(light.glassAlpha) width=\(light.borderLineWidth) dark available=\(dark.available)")
  }
}
