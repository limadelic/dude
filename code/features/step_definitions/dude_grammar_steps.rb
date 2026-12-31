DOTMATCH = File::FNM_DOTMATCH

require 'fileutils'
require 'json'
require 'open3'
require_relative '../support/dude_grammar'
require_relative '../support/me_session'
require_relative '../support/session_rows'
require_relative '../support/run/minion_shell'
require_relative '../support/run/tool_call'
require_relative '../support/run/screen_text'

World(DudeGrammar)
World(ScreenText)
World(MeSession)

HOME_ROSTERS = %w[
  plain twobars
  folders stops checked moving retired switched sorting renaming locals
  roled whoami named byname freenew removedfree clearseat
]

Before(HOME_ROSTERS.map { |name| "@roster:#{name}" }.join(' or ')) do
  files = Dir.glob(File.join(@home, '**', '*.{json,md}'), DOTMATCH)
  files.each do |path|
    File.write(path, File.read(path).gsub('$HOME', File.realpath(@home)))
  end
end
