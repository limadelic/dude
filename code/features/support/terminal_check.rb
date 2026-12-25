require 'fileutils'

module TerminalCheck
  def write_trusted(text)
    path = File.join(@home, '.claude', 'trusted')
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end
end
