# frozen_string_literal: true
# Run with /usr/bin/ruby --disable-gems tests/theme_test.rb
require 'tmpdir'
require_relative '../tools/theme'

def check(condition, label)
  raise "Failed: #{label}" unless condition
end

def refuse
  yield
  raise 'Unsafe input was accepted'
rescue LiquidGlass::Conflict
  true
end

inputs = [
  nil, '', "# 既有注释\n", "patch: {}", "patch: # simple\n",
  "patch:\n  style/color_scheme: old\n  style/color_scheme_dark: old",
  "---\npatch:\n    style:\n        font_point: 20\n        color_scheme: zinc\n...\n",
  "# 組態\r\npatch:\r\n  app_options/com.example:\r\n    ascii_mode: true\r\n",
  "patch:\n  preset_color_schemes:\n    other:\n      text_color: 0xFFFFFF\n",
  "patch:\n  # 註釋\n  'style/color_scheme': native\n  status_icon/show: false\n",
  "patch:\n  style/color_scheme: &base native\n  style/color_scheme_dark: *base\n"
]
Dir.mktmpdir do |tmp|
  inputs.each_with_index do |source, index|
    dir = File.join(tmp, "config-#{index}")
    backups = File.join(tmp, "backups-#{index}")
    FileUtils.mkdir_p(dir)
    file = File.join(dir, LiquidGlass::FILE)
    File.write(file, source) if source
    change = ->(action) { LiquidGlass.apply(dir, backups, action) }
    check(change.call('vertical'), 'first install')
    check(!change.call('vertical'), 'install twice')
    check(change.call('horizontal'), 'switch')
    check(File.read(file).include?('style/color_scheme/=: squirrel_glass_horizontal'), 'selector')
    check(File.read(file).include?('style/color_scheme_dark/=: squirrel_glass_horizontal_dark'), 'dark selector')
    check(Dir.glob("#{backups}/*.yaml").length == (source ? 1 : 0), 'one backup')
    check(change.call('restore'), 'uninstall')
    check(LiquidGlass.read_config(file) == source, "byte-exact restore #{index}")
    check(!change.call('restore'), 'restore twice')
  end

  dir = File.join(tmp, 'changed')
  file = File.join(dir, LiquidGlass::FILE)
  change = ->(action) { LiquidGlass.apply(dir, File.join(tmp, 'backup'), action) }
  change.call('vertical')
  File.open(file, 'a') { |f| f.write("# keep this comment\n") }
  change.call('restore')
  check(File.read(file) == "patch: {}\n# keep this comment\n", 'preserve new comments')
  File.unlink(file)
  change.call('vertical')
  File.open(file, 'a') { |f| f.write("  style/font_point: 17\n") }
  change.call('horizontal')
  change.call('restore')
  check(File.read(file) == "patch:\n  style/font_point: 17\n", 'keep user edits')

  change.call('vertical')
  altered = File.read(file).sub('0xEBD8660A', '0xCCDDEEAA')
  File.write(file, altered)
  refuse { change.call('restore') }
  refuse { change.call('horizontal') }
  check(File.read(file) == altered, 'do not overwrite edited block')

  ["patch: {style: {alpha: 1}}", "patch:\n  a: [", "patch: {}\npatch: {}\n",
   "patch:\n  style/color_scheme/=: conflict", "patch:\n  # <<< squirrel-liquid-glass\n",
   "patch:\n  preset_color_schemes:\n    squirrel_glass_vertical: {}"].each do |bad|
    File.write(file, bad)
    refuse { change.call('vertical') }
    check(File.read(file) == bad, 'keep unsupported input intact')
  end
  File.unlink(file)
  File.symlink(File.join(tmp, 'elsewhere'), file)
  refuse { change.call('vertical') }
end
puts 'OK · install / switch / restore / conflicts'
