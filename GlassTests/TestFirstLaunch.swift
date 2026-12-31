import Foundation
import Darwin

@main struct TestFirst {
  static func main() throws {
    let fm = FileManager.default
    let root = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try fm.createDirectory(at: root, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
    defer { try? fm.removeItem(at: root) }
    let user = root.appendingPathComponent("Rime")
    let build = user.appendingPathComponent("build")
    let custom = user.appendingPathComponent("squirrel.custom.yaml")
    let yaml = user.appendingPathComponent("squirrel.yaml")
    let generated = build.appendingPathComponent("squirrel.yaml")
    func subject(_ name: String) -> GlassFirstLaunch {
      GlassFirstLaunch(userDir: user, supportDir: root.appendingPathComponent(name))
    }
    func test(_ condition: Bool, _ name: String) {
      precondition(condition, name)
      print("PASS " + name)
    }
    func rejected(_ item: GlassFirstLaunch, _ name: String) {
      do { _ = try item.prepare(); fatalError(name + " incorrectly accepted") }
      catch { print("PASS rejected " + name + " " + String(describing: error)) }
    }
    func mkdir(_ path: URL) throws {
      try fm.createDirectory(at: path, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
    }
    func mode(_ path: URL) throws -> Int {
      (try fm.attributesOfItem(atPath: path.path)[.posixPermissions] as! NSNumber).intValue
    }
    let absent = subject("absent")
    test(try absent.prepare(), "absent user directory")
    test(!fm.fileExists(atPath: user.path), "never created a user directory")
    try mkdir(user)
    let empty = subject("empty")
    test(try empty.prepare(), "empty directory")
    let early = subject("early")
    try early.restore()
    test(try !early.prepare(), "restore before prepare")
    try mkdir(build)
    let original = Data([0, 255, 1, 3, 5] + Array(repeating: 97, count: 140_000))
    try original.write(to: custom)
    try Data("squirrel".utf8).write(to: yaml)
    try Data().write(to: generated)
    test(try empty.prepare(), "empty snapshot remains valid")
    test(!fm.fileExists(atPath: empty.backupURL.appendingPathComponent("squirrel.custom.yaml").path), "never add newly created files")
    let full = subject("full")
    test(try full.prepare(), "initial snapshot")
    for name in ["squirrel.custom.yaml", "squirrel.yaml", "build/squirrel.yaml"] {
      let backup = full.backupURL.appendingPathComponent(name)
      test(try Data(contentsOf: backup) == Data(contentsOf: user.appendingPathComponent(name)), "byte match " + name)
      test(try mode(backup) == 0o600, "private " + name)
    }
    test(try mode(full.backupURL) == 0o700 && mode(full.backupURL.appendingPathComponent("build")) == 0o700, "private folders")
    let later = Data("user edits".utf8)
    try later.write(to: custom)
    test(try full.prepare() && Data(contentsOf: full.backupURL.appendingPathComponent("squirrel.custom.yaml")) == original, "unchanged after edits")
    try full.restore()
    try full.restore()
    test(try !subject("full").prepare() && Data(contentsOf: custom) == later, "restore idempotent, preserves edits across launches")
    let other = subject("other")
    try mkdir(other.supportDir)
    try mkdir(other.backupURL)
    try original.write(to: other.backupURL.appendingPathComponent("original"))
    rejected(other, "unrelated previous backup")
    test(try Data(contentsOf: other.backupURL.appendingPathComponent("original")) == original, "unrelated backup unchanged")
    let corrupt = subject("corrupt")
    _ = try corrupt.prepare()
    try original.write(to: corrupt.backupURL.appendingPathComponent("squirrel.custom.yaml"))
    rejected(corrupt, "altered backup")
    let concurrent = subject("concurrent")
    DispatchQueue.concurrentPerform(iterations: 24) { _ in
      let value = try! concurrent.prepare()
      precondition(value)
    }
    test(try fm.contentsOfDirectory(atPath: concurrent.supportDir.path) == ["FirstLaunch"], "24 competing launches")
    let unsafe = subject("unsafe")
    try fm.removeItem(at: custom)
    try fm.createSymbolicLink(at: custom, withDestinationURL: yaml)
    rejected(unsafe, "symbolic file")
    try fm.removeItem(at: custom)
    try fm.linkItem(at: yaml, to: custom)
    rejected(unsafe, "hard link")
    try fm.removeItem(at: custom)
    precondition(mkfifo(custom.path, 0o600) == 0)
    rejected(unsafe, "FIFO")
    try fm.removeItem(at: custom)
    try later.write(to: custom)
    try fm.setAttributes([.posixPermissions: 0o666], ofItemAtPath: custom.path)
    rejected(unsafe, "world-writable YAML")
    try fm.removeItem(at: custom)
    try fm.removeItem(at: build)
    try fm.createSymbolicLink(at: build, withDestinationURL: root)
    rejected(unsafe, "build symlink")
    test(!fm.fileExists(atPath: unsafe.backupURL.path), "no backup published on failure")
    try fm.removeItem(at: build)
    try fm.createSymbolicLink(at: subject("linked").supportDir, withDestinationURL: user)
    rejected(subject("linked"), "support symlink")
    try fm.createSymbolicLink(at: unsafe.backupURL, withDestinationURL: user)
    rejected(unsafe, "snapshot symlink")
    try fm.removeItem(at: user)
    try fm.createSymbolicLink(at: user, withDestinationURL: root)
    rejected(subject("user-symlink"), "user symlink")
    test(try !full.prepare(), "disabled persists regardless of user directory")
    print("ALL PASSED")
  }
}
