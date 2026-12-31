#!/bin/zsh -f
# Squirrel Liquid Glass · GPL-3.0
cd -- "${0:A:h}" || exit 1
if [[ ! -x /usr/bin/ruby ]]; then
  print -u2 '请参阅 README 手动安装。 / 請參閱 README 手動安裝。'
  exit 1
fi
exec /usr/bin/ruby --disable-gems -EUTF-8 tools/theme.rb horizontal
