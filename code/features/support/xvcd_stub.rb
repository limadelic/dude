require 'rbconfig'
require_relative 'run/constants'

module XvcdStub
  ROOT = DudeGrammar::Constants::ROOT

  def without_xvcd
    File.delete(File.join(@bin, 'xvcd'))
    write_bin('ruby', "#!/bin/sh\nexec '#{RbConfig.ruby}' \"$@\"\n", 0o755)
    write_zshrc([@bin, File.join(ROOT, 'bin'), *clean_dirs])
    File.write(File.join(@home, '.zshrc'), <<~SH, mode: 'a')
      export GEM_HOME="$HOME/gems" GEM_PATH='#{(Gem.path | [Gem.default_dir]).join(':')}'
    SH
  end

  def clean_dirs
    ENV.fetch('PATH').split(':').reject do |dir|
      File.exist?(File.join(dir, 'xvcd'))
    end
  end
end
