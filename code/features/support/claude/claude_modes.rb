require 'fileutils'

module ClaudeModes
  MODES = {
    'none' => :without_claude,
    'untrusted' => :no_trust,
    'trusts_fig' => :trust_fig,
    'broken_then_good' => :bad_claude,
    'echo' => :echo_claude,
    'stuck' => :stuck_claude,
    'unsent' => :no_send,
    'held' => :held_claude
  }.freeze

  def claude_as(mode)
    send(MODES.fetch(mode) { raise "unknown claude mode #{mode}" })
  end

  def no_trust
    fig_folder
    write_trust('')
  end

  def bad_claude
    write_trust('*')
    write_bin('claude', broken_claude_stub, 0o755)
  end

  def echo_claude
    write_bin('claude', "#!/bin/sh\necho \"$*\"\n", 0o755)
  end

  def no_send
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
