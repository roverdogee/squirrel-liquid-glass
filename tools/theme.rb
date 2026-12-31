# frozen_string_literal: true
# Squirrel Liquid Glass · GPL-3.0
# Parse only the YAML syntax tree. Never deserialize objects or re-encode user YAML.
require 'psych'
require 'digest'
require 'tempfile'
require 'fileutils'
require 'securerandom'

module LiquidGlass
  NAME = 'squirrel-liquid-glass'
  START = "# >>> #{NAME} "
  FINISH = "# <<< #{NAME}"
  FILE = 'squirrel.custom.yaml'
  TEMPLATE = File.expand_path("../#{FILE}", __dir__)
  LAYOUTS = %w[vertical horizontal].freeze
  class Conflict < StandardError; end
  module_function

  def mapping_keys(node)
    raise Conflict, '需要一般的 YAML 對照表 / 映射。' unless node.is_a?(Psych::Nodes::Mapping)
    keys = node.children.each_slice(2).map do |k, _|
      raise Conflict, '不支持複合鍵。' unless k.scalar?
      k.value
    end
    raise Conflict, '配置中有重複鍵。' unless keys.uniq.size == keys.size
    keys
  end

  def root_of(text)
    docs = Psych.parse_stream(text).children
    raise Conflict, '配置含多份 YAML 文件。' if docs.length > 1
    docs.first&.root
  rescue Psych::SyntaxError => e
    raise Conflict, "YAML 第 #{e.line} 行無法解析。"
  end

  # Keep comments, quoting, newline style and unrelated keys byte-for-byte.
  def prepare(source)
    text = source.to_s.dup
    raise Conflict, '請使用 UTF-8。' unless text.valid_encoding?
    eol = text.include?("\r\n") ? "\r\n" : "\n"
    root = root_of(text)
    unless root
      text = "patch:#{eol}" + text
      root = root_of(text)
    end
    i = mapping_keys(root).index('patch')
    raise Conflict, '找不到 patch 區段。' unless i
    key, value = root.children.slice(i * 2, 2)
    lines = text.lines
    header = lines.fetch(key.start_line)
    unless header.match?(/\A\uFEFF?(?:patch|'patch'|"patch"):[ \t]*(?:\{[ \t]*\}[ \t]*)?(?:#.*)?\r?\n?\z/)
      raise Conflict, '請將 patch 改為分行格式。'
    end
    indent = 2
    if value.mapping?
      keys = mapping_keys(value)
      if keys.any? { |k| k.match?(%r{\A(?:style/color_scheme(?:_dark)?/=|preset_color_schemes/squirrel_glass_(?:vertical|horizontal)(?:_dark)?(?:/.*)?)\z}) }
        raise Conflict, '已存在相同的主題鍵，請先檢查手動安裝的內容。'
      end
      if keys.include?('preset_color_schemes')
        presets = value.children[keys.index('preset_color_schemes') * 2 + 1]
        if presets.mapping? && mapping_keys(presets).any? { |k| k.start_with?('squirrel_glass_') }
          raise Conflict, '已存在同名主題。'
        end
      end
      if value.style == Psych::Nodes::Mapping::FLOW
        raise Conflict, '請將 patch 改為分行格式。' unless keys.empty?
        header = header.sub(/\{[ \t]*\}/, '')
      elsif !keys.empty?
        indent = value.children.first.start_column
      end
    elsif !value.scalar? || !value.value.empty?
      raise Conflict, '無法安全合併 patch。'
    end
    lines[key.start_line] = header.end_with?("\n") ? header : header + eol
    [lines, key.start_line + 1, ' ' * indent, eol]
  end

  def split_block(source)
    lines = source.to_s.lines
    starts = lines.each_index.select { |i| lines[i].lstrip.start_with?(START) }
    ends = lines.each_index.select { |i| lines[i].lstrip.start_with?(FINISH) }
    return [source, nil] if starts.empty? && ends.empty?
    if starts.size != 1 || ends.size != 1 || ends.first <= starts.first
      raise Conflict, '主題標記不完整。'
    end
    block = lines.slice!(starts.first..ends.first)
    id, digest = block.shift.strip.delete_prefix(START).split
    unless id&.match?(/\A(?:new|\d{8}-\d{6}-[0-9a-f]{12})\z/) &&
           block.pop.strip == FINISH && Digest::SHA256.hexdigest(block.join) == digest
      raise Conflict, '主題區塊已被修改，請手動合併，避免覆蓋。'
    end
    [lines.join, id]
  end

  def render(source, layout, id)
    raise Conflict, '未知的排列方式。' unless LAYOUTS.include?(layout)
    lines, pos, spaces, eol = prepare(source)
    raw = File.read(TEMPLATE, encoding: 'UTF-8').split(/^patch:\r?\n/, 2).fetch(1)
    # librime applies the explicit replacement path after the user's plain path.
    body = raw.lines.map do |line|
      s = line.chomp.delete_prefix('  ')
      s = s.sub(%r{\A(style/color_scheme(?:_dark)?): squirrel_glass_vertical(_dark)?\z}) do
        "#{$1}/=: squirrel_glass_#{layout}#{$2}"
      end
      (s.empty? ? '' : spaces + s) + eol
    end.join
    digest = Digest::SHA256.hexdigest(body)
    result = lines.insert(pos, "#{spaces}#{START}#{id} #{digest}#{eol}#{body}#{spaces}#{FINISH}#{eol}").join
    root = root_of(result)
    patch = root.children[mapping_keys(root).index('patch') * 2 + 1]
    keys = mapping_keys(patch)
    required = %w[style/color_scheme/= style/color_scheme_dark/=]
    LAYOUTS.each do |name|
      required << "preset_color_schemes/squirrel_glass_#{name}"
      required << "preset_color_schemes/squirrel_glass_#{name}_dark"
    end
    unless (required - keys).empty?
      raise Conflict, '主題內容不完整。'
    end
    result
  end

  def read_config(path)
    if File.symlink?(path) || (File.exist?(path) && (!File.file?(path) || File.stat(path).nlink > 1))
      raise Conflict, '設定檔是連結或特殊檔案，請手動安裝。'
    end
    File.read(path, encoding: 'UTF-8') if File.exist?(path)
  end

  # Keep comments added to an otherwise empty patch valid on uninstall.
  def normalize_empty_patch(text)
    root = root_of(text)
    return text unless root&.mapping?
    i = mapping_keys(root).index('patch')
    return text unless i
    key, value = root.children.slice(i * 2, 2)
    return text unless value.scalar? && value.value.empty? && value.style == Psych::Nodes::Scalar::PLAIN
    lines = text.lines
    lines[key.start_line] = lines[key.start_line].sub(':', ': {}')
    lines.join
  end

  def write_atomic(path, text, previous)
    Tempfile.create(['.liquid-glass-', '.tmp'], File.dirname(path)) do |f|
      f.binmode
      f.write(text)
      f.flush
      f.chmod(File.stat(path).mode & 0o777) if previous
      f.fsync
      raise Conflict, '檔案已變動，請重試。' unless read_config(path) == previous
      File.rename(f.path, path)
    end
  end

  def apply(directory, backups, action)
    path = File.join(directory, FILE)
    old = read_config(path)
    base, id = split_block(old)
    if action == 'restore'
      return false unless id
      # Only undo header normalization when the surrounding text is unchanged.
      saved = id == 'new' ? nil : read_config(File.join(backups, "#{id}.yaml"))
      if (id == 'new' || saved) && prepare(saved).first.join == base
        base = saved
      else
        base = normalize_empty_patch(base)
      end
      root_of(base) if base
      if base.nil?
        raise Conflict, '檔案已變動，請重試。' unless read_config(path) == old
        File.unlink(path)
      else
        write_atomic(path, base, old)
      end
    else
      first = id.nil?
      id ||= old ? Time.now.strftime('%Y%m%d-%H%M%S-') + SecureRandom.hex(6) : 'new'
      updated = render(base, action, id)
      return false if updated == old
      if first && old
        FileUtils.mkdir_p(backups, mode: 0o700)
        backup = File.join(backups, "#{id}.yaml")
        File.open(backup, File::WRONLY | File::CREAT | File::EXCL, 0o600) { |f| f.write(old) }
        puts "原配置已保存至 #{backup}"
      end
      FileUtils.mkdir_p(directory)
      write_atomic(path, updated, old)
    end
    true
  end
end

if $PROGRAM_NAME == __FILE__
  begin
    mode = ARGV.fetch(0, 'vertical')
    dir = File.join(Dir.home, 'Library', 'Rime')
    backups = File.join(Dir.home, 'Library', 'Application Support', 'Squirrel Liquid Glass', 'Backups')
    changed = LiquidGlass.apply(dir, backups, mode)
    puts changed ? '✓ 配置已更新。' : '配置未變更。'
    if changed
      apps = ['/Library/Input Methods', File.join(Dir.home, 'Library', 'Input Methods')]
      bin = apps.map { |p| File.join(p, 'Squirrel.app/Contents/MacOS/Squirrel') }.find { |p| File.executable?(p) }
      if bin && system(bin, '--reload')
        puts '已通知鼠须管重新部署。 / 已通知鼠鬚管重新部署。'
      else
        puts '请在鼠须管菜单选择「重新部署」。 / 請在鼠鬚管選單選擇「重新部署」。'
      end
    end
  rescue LiquidGlass::Conflict, SystemCallError, IndexError, ArgumentError => e
    warn "操作停止。#{e.message}"
    warn '请参阅 README 手动安装。 / 請參閱 README 手動安裝。'
    exit 1
  end
end
