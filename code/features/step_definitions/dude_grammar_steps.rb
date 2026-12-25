require 'fileutils'
require 'json'
require 'open3'
require_relative '../support/dude_grammar'
require_relative '../support/folder_run'
require_relative '../support/home_check'
require_relative '../support/history_check'
require_relative '../support/locals_check'
require_relative '../support/me_session'
require_relative '../support/number_check'
require_relative '../support/order_check'
require_relative '../support/place_check'
require_relative '../support/roster_row_check'
require_relative '../support/screen_text'
require_relative '../support/sentence_check'
require_relative '../support/sessions_check'

World(DudeGrammar)
World(SessionsCheck)
World(NumberCheck)
World(OrderCheck)
World(PlaceCheck)
World(ScreenText)
World(SentenceCheck)
World(FolderRun)
World(HomeCheck)
World(HistoryCheck)
World(LocalsCheck)
World(RosterRowCheck)
World(MeSession)

HOME_ROSTERS = %w[
  plain twobars
  folders linked stops checked moving retired switched sorting renaming locals
  roled whoami named byname freenew removedfree
]

Given(/^the dude folder is not there$/) do
  raise 'no @roster tag: refusing to run on the real home' unless @home

  path = File.join(@home, 'dude')
  FileUtils.mv(path, File.join(@home, 'dude.away')) if File.exist?(path)
end

Before(HOME_ROSTERS.map { |name| "@roster:#{name}" }.join(' or ')) do
  files = Dir.glob(File.join(@home, '**', '*.{json,md}'), File::FNM_DOTMATCH)
  files.each do |path|
    File.write(path, File.read(path).gsub('$HOME', File.realpath(@home)))
  end
end

Given('the file {string} under the home is written as {string}') do |path, text|
  full = File.join(@home, path)
  FileUtils.mkdir_p(File.dirname(full))
  File.write(full, text)
end
