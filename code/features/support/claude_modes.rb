require 'fileutils'

module ClaudeModes
  MODES = {
    'none' => :without_claude,
    'untrusted' => :untrusted_claude,
    'trusts_fig' => :trust_fig,
    'broken_then_good' => :broken_claude,
    'echo' => :echo_claude,
    'stuck' => :stuck_claude,
    'unsent' => :unsent_claude,
    'held' => :held_claude
  }.freeze

  def set_claude_mode(mode)
    send(MODES.fetch(mode) { raise "unknown claude mode #{mode}" })
  end

  def untrusted_claude
    fig_folder
    write_trust('')
  end

  def broken_claude
    write_trust('*')
    write_bin('claude', broken_claude_stub, 0o755)
  end

  def echo_claude
    write_bin('claude', "#!/bin/sh\necho \"$*\"\n", 0o755)
  end

  def unsent_claude
    File.write(File.join(@bin, 'unsent'), '')
  end

  def held_claude = nil

  def stuck_claude
    write_bin('bg.sh', bg_stub_silent, 0o755)
  end

  def fig_folder
    @folder = File.join(@home, 'fig')
    FileUtils.mkdir_p(@folder)
    @folder
  end

  def trust_fig
    write_trust(File.realpath(fig_folder))
  end

  def write_trust(text)
    path = File.join(@home, '.claude', 'trusted')
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end
end
