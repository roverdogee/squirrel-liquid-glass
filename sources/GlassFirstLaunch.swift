import Foundation
import Darwin
import CryptoKit

/// Snapshots the original appearance files once. The active user directory is read-only here.
struct GlassFirstLaunch {
  let userDir: URL
  let supportDir: URL
  var backupURL: URL { supportDir.appendingPathComponent("FirstLaunch", isDirectory: true) }

  private static let names = ["squirrel.custom.yaml", "squirrel.yaml", "build/squirrel.yaml"]
  private static let manifest = ".manifest-v1"
  private static let restored = ".restored-v1"
  private static let directoryFlags = O_RDONLY | O_DIRECTORY | O_CLOEXEC
  private static let maxBytes = 16 * 1024 * 1024
  private typealias Files = [String: Data]
  private enum Failure: Error { case unsafeFile, incompleteBackup, changedDuringCopy }

  init(userDir: URL, supportDir: URL) {
    self.userDir = userDir
    self.supportDir = supportDir
  }

  /// Missing files are recorded by omission in the manifest, even when all three are absent.
  func prepare() throws -> Bool {
    let root = try support()
    defer { close(root) }
    if try disabled(root) { return false }
    let destination = backupURL.lastPathComponent
    if let old = try folder(root, destination, ownerOnly: true) {
      defer { close(old) }
      try verify(old)
      return true
    }

    let original = try snapshot()
    let temporary = ".backup-" + UUID().uuidString
    guard mkdirat(root, temporary, 0o700) == 0 else { throw systemError() }
    guard let stage = try folder(root, temporary, ownerOnly: true) else { throw Failure.incompleteBackup }
    var published = false
    defer {
      if !published {
        if let build = try? folder(stage, "build", ownerOnly: true) {
          unlinkat(build, "squirrel.yaml", 0)
          close(build)
          unlinkat(stage, "build", AT_REMOVEDIR)
        }
        for name in ["squirrel.yaml", "squirrel.custom.yaml", Self.manifest] { unlinkat(stage, name, 0) }
        unlinkat(root, temporary, AT_REMOVEDIR)
      }
      close(stage)
    }
    for (name, bytes) in original {
      if name == "build/squirrel.yaml" {
        guard mkdirat(stage, "build", 0o700) == 0 else { throw systemError() }
        guard let build = try folder(stage, "build", ownerOnly: true) else { throw Failure.incompleteBackup }
        defer { close(build) }
        try put(bytes, "squirrel.yaml", in: build)
      } else {
        try put(bytes, name, in: stage)
      }
    }
    try put(JSONEncoder().encode(digests(original)), Self.manifest, in: stage)
    try verify(stage)
    guard try snapshot() == original else { throw Failure.changedDuringCopy }
    guard renameatx_np(root, temporary, root, destination, UInt32(RENAME_EXCL)) == 0 else {
      throw systemError()
    }
    published = true
    return true
  }

  /// Disable the runtime override permanently. User edits always stay in place.
  func restore() throws {
    let root = try support()
    defer { close(root) }
    if try disabled(root) { return }
    try put(Data(), Self.restored, in: root)
  }

  private func disabled(_ root: Int32) throws -> Bool {
    try readFile(root, Self.restored, ownerOnly: true) != nil
  }

  private func snapshot() throws -> Files {
    guard let user = try folder(AT_FDCWD, path(userDir), ownerOnly: false) else { return [:] }
    defer { close(user) }
    return try contents(user, ownerOnly: false)
  }

  private func contents(_ dir: Int32, ownerOnly: Bool) throws -> Files {
    var files: Files = [:]
    for name in Self.names where !name.contains("/") {
      files[name] = try readFile(dir, name, ownerOnly: ownerOnly)
    }
    if let build = try folder(dir, "build", ownerOnly: ownerOnly) {
      defer { close(build) }
      files["build/squirrel.yaml"] = try readFile(build, "squirrel.yaml", ownerOnly: ownerOnly)
    }
    return files
  }

  private func digests(_ files: Files) -> [String: Data] {
    files.mapValues { Data(SHA256.hash(data: $0)) }
  }

  private func verify(_ dir: Int32) throws {
    guard let manifest = try readFile(dir, Self.manifest, ownerOnly: true),
          try JSONDecoder().decode([String: Data].self, from: manifest) == digests(contents(dir, ownerOnly: true))
    else { throw Failure.incompleteBackup }
  }

  private func path(_ url: URL) throws -> String {
    guard url.isFileURL, !url.pathComponents.contains("..") else { throw Failure.unsafeFile }
    // Normalize only macOS's built-in aliases, never resolve a user-supplied symlink.
    let value = url.path
    return value.hasPrefix("/var/") || value.hasPrefix("/tmp/") ? "/private" + value : value
  }

  private func support() throws -> Int32 {
    let parent = open(try path(supportDir.deletingLastPathComponent()), Self.directoryFlags | O_NOFOLLOW_ANY)
    guard parent >= 0 else { throw systemError() }
    defer { close(parent) }
    let name = supportDir.lastPathComponent
    guard name != ".", name != "..", !name.isEmpty, !name.contains("/") else { throw Failure.unsafeFile }
    if mkdirat(parent, name, 0o700) != 0 && errno != EEXIST { throw systemError() }
    guard let fd = try folder(parent, name, ownerOnly: false) else { throw Failure.unsafeFile }
    // Serialize simultaneous input-method launches and restore, without placing lock files in Rime.
    guard flock(fd, LOCK_EX) == 0 else {
      let error = systemError()
      close(fd)
      throw error
    }
    return fd
  }

  private func folder(_ parent: Int32, _ name: String, ownerOnly: Bool) throws -> Int32? {
    let fd = openat(parent, name, Self.directoryFlags | O_NOFOLLOW_ANY)
    if fd < 0 && errno == ENOENT { return nil }
    guard fd >= 0 else { throw systemError() }
    do {
      _ = try check(fd, directory: true, ownerOnly: ownerOnly)
      return fd
    } catch {
      close(fd)
      throw error
    }
  }

  private func check(_ fd: Int32, directory: Bool, ownerOnly: Bool) throws -> stat {
    var info = stat()
    guard fstat(fd, &info) == 0 else { throw systemError() }
    let forbidden: mode_t = ownerOnly ? 0o7077 : 0o7022
    guard info.st_uid == geteuid(), info.st_mode & forbidden == 0,
          info.st_mode & S_IFMT == (directory ? S_IFDIR : S_IFREG),
          directory || (info.st_nlink == 1 && info.st_mode & 0o5111 == 0 &&
                        info.st_mode & 0o400 != 0 && info.st_size >= 0 && info.st_size <= Self.maxBytes)
    else { throw Failure.unsafeFile }
    return info
  }

  private func readFile(_ parent: Int32, _ name: String, ownerOnly: Bool) throws -> Data? {
    let fd = openat(parent, name, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC)
    if fd < 0 && errno == ENOENT { return nil }
    guard fd >= 0 else { throw systemError() }
    defer { close(fd) }
    let before = try check(fd, directory: false, ownerOnly: ownerOnly)
    var result = Data()
    var bytes = [UInt8](repeating: 0, count: 65536)
    while true {
      let count = read(fd, &bytes, bytes.count)
      if count < 0 && errno == EINTR { continue }
      guard count >= 0 else { throw systemError() }
      if count == 0 { break }
      guard result.count + count <= Self.maxBytes else { throw Failure.unsafeFile }
      result.append(bytes, count: count)
    }
    let after = try check(fd, directory: false, ownerOnly: ownerOnly)
    guard result.count == before.st_size, before.st_size == after.st_size,
          before.st_ctimespec.tv_sec == after.st_ctimespec.tv_sec,
          before.st_ctimespec.tv_nsec == after.st_ctimespec.tv_nsec else { throw Failure.changedDuringCopy }
    return result
  }

  private func put(_ bytes: Data, _ name: String, in parent: Int32) throws {
    let fd = openat(parent, name, O_WRONLY | O_NOFOLLOW | O_CLOEXEC | O_CREAT | O_EXCL, 0o600)
    guard fd >= 0 else { throw systemError() }
    defer { close(fd) }
    try bytes.withUnsafeBytes { buffer in
      var offset = 0
      while offset < buffer.count {
        let count = write(fd, buffer.baseAddress!.advanced(by: offset), buffer.count - offset)
        if count < 0 && errno == EINTR { continue }
        guard count > 0 else { throw systemError() }
        offset += count
      }
    }
    guard fsync(fd) == 0 else { throw systemError() }
  }

  private func systemError() -> POSIXError {
    POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
  }
}

extension GlassFirstLaunch {
  // Remember only the resolved palette names. A user's later theme choice wins,
  // including when the user subsequently switches back to their original theme.
  func keepAppearance(light: String?, dark: String?) throws -> Bool {
    struct Choice: Codable, Equatable {
      let light: String?
      let dark: String?
    }
    let root = try support()
    defer { close(root) }
    if try disabled(root) { return false }
    guard let dir = try folder(root, backupURL.lastPathComponent, ownerOnly: true) else {
      throw Failure.incompleteBackup
    }
    defer { close(dir) }
    try verify(dir)
    let choice = Choice(light: light, dark: dark)
    let original = ".selection-v1"
    if let bytes = try readFile(root, original, ownerOnly: true) {
      if try JSONDecoder().decode(Choice.self, from: bytes) != choice {
        try put(Data(), Self.restored, in: root)
        return false
      }
    } else {
      try put(JSONEncoder().encode(choice), original, in: root)
    }
    return true
  }
}

// librime can move an older, same-named user YAML into trash during maintenance.
// Hide only those bundled defaults from the deployer. The user directory remains
// the normal source of truth, and no part of the signed bundle is edited.
final class RimeSharedFiles {
  private let bundled: URL
  private let user: URL
  private let fm = FileManager.default
  private var temporary: URL?
  private(set) var url: URL

  init(bundled: URL, user: URL) {
    self.bundled = bundled
    self.user = user
    url = bundled
  }

  func refresh() throws {
    let names = try fm.contentsOfDirectory(atPath: bundled.path)
    let hidden = Set(names.filter { name in
      (name == "default.yaml" || name == "squirrel.yaml" || name.hasSuffix(".schema.yaml")) &&
        fm.fileExists(atPath: user.appendingPathComponent(name).path)
    })
    if hidden.isEmpty {
      clean()
      return
    }
    let dir = fm.temporaryDirectory.appendingPathComponent("squirrel-shared-" + UUID().uuidString, isDirectory: true)
    try fm.createDirectory(at: dir, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
    do {
      for name in names where !hidden.contains(name) {
        try fm.createSymbolicLink(at: dir.appendingPathComponent(name),
                                  withDestinationURL: bundled.appendingPathComponent(name))
      }
      // A newly-created view must not trigger a rebuild on every login.
      if let date = try fm.attributesOfItem(atPath: bundled.path)[.modificationDate] as? Date {
        try fm.setAttributes([.modificationDate: date], ofItemAtPath: dir.path)
      }
    } catch {
      try? fm.removeItem(at: dir)
      throw error
    }
    clean()
    temporary = dir
    url = dir
  }

  private func clean() {
    if let temporary { try? fm.removeItem(at: temporary) }
    temporary = nil
    url = bundled
  }

  deinit { clean() }
}
