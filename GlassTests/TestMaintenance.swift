import AppKit
import Foundation

@main struct TestMaintenance {
  static func main() throws {
    let args = CommandLine.arguments
    let bundled = URL(fileURLWithPath: args[1], isDirectory: true)
    let user = URL(fileURLWithPath: args[2], isDirectory: true)
    let fm = FileManager.default
    let view = RimeSharedFiles(bundled: bundled, user: user)
    defer { withExtendedLifetime(view) {} }
    let files = try fm.contentsOfDirectory(at: user, includingPropertiesForKeys: nil).filter {
      $0.pathExtension == "yaml" && !["installation.yaml", "user.yaml"].contains($0.lastPathComponent)
    }
    let before = try files.map { try Data(contentsOf:$0) }
    let api = rime_get_api_stdbool().pointee
    var traits = RimeTraits.rimeStructInit()
    traits.setCString(bundled.path, to: \.shared_data_dir)
    traits.setCString(user.path, to: \.user_data_dir)
    traits.setCString(user.deletingLastPathComponent().path, to: \.log_dir)
    traits.setCString("Squirrel", to: \.distribution_code_name)
    traits.setCString("1.1.2.2", to: \.distribution_version)
    traits.setCString("rime.glass-maintenance-test", to: \.app_name)
    api.setup(&traits)
    try view.refresh()
    var paths = RimeTraits.rimeStructInit()
    paths.setCString(view.url.path, to: \.shared_data_dir)
    paths.setCString(user.path, to: \.user_data_dir)
    api.initialize(&paths)
    defer { api.finalize() }
    precondition(api.start_maintenance(true))
    let local = user.appendingPathComponent("squirrel.yaml")
    precondition(api.deploy_config_file("squirrel.yaml", fm.fileExists(atPath: local.path) ? "" : "config_version"))
    api.join_maintenance_thread()
    let after = try files.map { try Data(contentsOf:$0) }
    precondition(before == after)
    print("PASS full Rime deployment preserved all", files.count, "top-level user YAML files")
    let cfg = SquirrelConfig()
    precondition(cfg.openBaseConfig())
    defer {cfg.close()}
    guard args.count > 3 else {return}
    let session = api.create_session()
    precondition(session != 0)
    defer {_ = api.destroy_session(session)}
    for arg in args.dropFirst(3) {
      let pair = arg.components(separatedBy:":")
      precondition(api.select_schema(session, pair[0]))
      api.set_option(session, "ascii_mode", false)
      for c in pair[1].utf8 { _ = api.process_key(session, Int32(c), 0) }
      var context = RimeContext_stdbool.rimeStructInit()
      precondition(api.get_context(session, &context))
      let count = context.menu.num_candidates
      _ = api.free_context(&context)
      api.clear_composition(session)
      precondition(count > 0)
      print("PASS input",pair[0],"candidates",count)
    }
  }
}
