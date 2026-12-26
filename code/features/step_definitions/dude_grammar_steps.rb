require 'fileutils'
require 'json'
require 'open3'
require_relative '../support/dude_grammar'
require_relative '../support/checks/locals_check'
require_relative '../support/me_session'
require_relative '../support/checks/number_check'
require_relative '../support/checks/order_check'
require_relative '../support/run/screen_text'
require_relative '../support/checks/sentence_check'

World(DudeGrammar)
World(NumberCheck)
World(OrderCheck)
World(ScreenText)
World(SentenceCheck)
World(LocalsCheck)
World(MeSession)

HOME_ROSTERS = %w[
  plain twobars
  folders linked stops checked moving retired switched sorting renaming locals
  roled whoami named byname freenew removedfree
]

Before(HOME_ROSTERS.map { |name| "@roster:#{name}" }.join(' or ')) do
  files = Dir.glob(File.join(@home, '**', '*.{json,md}'), File::FNM_DOTMATCH)
  files.each do |path|
    File.write(path, File.read(path).gsub('$HOME', File.realpath(@home)))
  end
end
