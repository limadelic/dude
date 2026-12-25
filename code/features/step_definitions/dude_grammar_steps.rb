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

Given(/^I am (.+)$/) do |name|
  @session_id = session_id_of(name)
end

Given(/^the sessions are saved$/) do
  remember_sessions
end

Then(/^the sessions are unchanged$/) do
  sessions_unchanged
end

Then(/^only the color of job "([^"]+)" changed to "([^"]+)"$/) do |name, color|
  only_job_color_changed(name, color)
end

Given(/^the history of "([^"]+)" is saved$/) do |name|
  remember_history(name)
end

Then(/^the history of "([^"]+)" is unchanged$/) do |name|
  history_unchanged(name)
end

Given('the locale is unset') do
  @locale_unset = true
  write_zshrc
end

Given('claude is not on the PATH') { without_claude }

Given(/^in the folder "([^"]+)"$/) do |name|
  enter_folder(name)
end

When(/^> dude (.+)$/) do |args, *rest|
  dude_run(args)
  screen_check(rest.first) if rest.first
end

When(/^hook (\{.+\}) prints local (\S+)$/) do |json, path|
  raise 'no @roster tag: refusing to run on the real home' unless @home

  @output, status = Open3.capture2e(
    { 'HOME' => @home }, 'zsh', '-lic', 'dude local',
    stdin_data: json.gsub('$HOME', @home)
  )
  @status = status.exitstatus
  exit_check(0)
  expected = path.gsub('$HOME', File.realpath(@home))
  found = plain.lines.map(&:strip).any? do |line|
    line.match?(/\AYour local: #{Regexp.escape(expected)}(?:[. ]|\z)/)
  end
  raise "Expected local #{expected} in:\n#{plain}" unless found
end

HOME_ROSTERS = %w[
  folders linked stops checked moving retired switched sorting renaming locals
  roled whoami named byname freenew oldroster bothroster removedfree wasdup
  sharing
]

Given(/^the dude folder is not there$/) do
  raise 'no @roster tag: refusing to run on the real home' unless @home

  path = File.join(@home, 'dude')
  FileUtils.mv(path, File.join(@home, 'dude.away')) if File.exist?(path)
end

Given(/^the roster is not there$/) do
  raise 'no @roster tag: refusing to run on the real home' unless @home

  path = File.join(@home, '.claude', 'dude', 'roster.json')
  FileUtils.mv(path, "#{path}.away")
end

Then(/^the (?:folder|file) "([^"]+)" is not in the home$/) do |name|
  raise 'no @roster tag: refusing to read the real home' unless @home

  path = File.join(@home, name)
  raise "Expected no #{name} in #{@home}" if File.exist?(path)
end

Given(
  /^the job of session "([^"]+)" has these respawn flags$/
) do |session, table|
  path = File.join(@home, '.claude', 'jobs', session, 'state.json')
  FileUtils.mkdir_p(File.dirname(path))
  state = { 'sessionId' => session, 'respawnFlags' => table.raw.flatten }
  File.write(path, JSON.generate(state))
end

Given(
  /^the job of session "([^"]+)" has these in flight kinds$/
) do |session, table|
  path = File.join(@home, '.claude', 'jobs', session, 'state.json')
  FileUtils.mkdir_p(File.dirname(path))
  in_flight = { 'tasks' => 1, 'queued' => 0, 'kinds' => table.raw.flatten }
  state = { 'sessionId' => session, 'inFlight' => in_flight }
  File.write(path, JSON.generate(state))
end

Given(
  /^the parked dude "([^"]+)" is in off\.json with id "([^"]+)"$/
) do |name, id|
  path = File.join(@home, '.claude', 'dude', 'off.json')
  FileUtils.mkdir_p(File.dirname(path))
  File.write(path, JSON.generate(name => { 'id' => id, 'cwd' => @home }))
  touch_transcript(id)
end

Given(
  /^the roster also has the dude "([^"]+)" in dom "([^"]+)" with id "([^"]+)"$/
) do |name, dom, id|
  add_roster_dude(name, dom, id)
  touch_transcript(id)
end

Given(/^the roster also has the dude "([^"]+)"$/) do |name|
  id = '7f1a2b40-2000-4000-8000-00000000000a'
  add_roster_dude(name, 'oak', id)
  touch_transcript(id)
end

def add_roster_dude(name, dom, id)
  path = File.join(@home, RosterRowCheck::ROSTER)
  data = JSON.parse(File.read(path))
  row = { 'id' => id, 'emoji' => '🪨', 'dom' => dom, 'type' => 'solo' }
  data['silos'][name] = row
  File.write(path, JSON.generate(data))
end

Before(HOME_ROSTERS.map { |name| "@roster:#{name}" }.join(' or ')) do
  files = Dir.glob(File.join(@home, '**', '*.{json,md}'), File::FNM_DOTMATCH)
  files.each do |path|
    File.write(path, File.read(path).gsub('$HOME', File.realpath(@home)))
  end
end

Then(/^the rows come in this order$/) do |table|
  order_check(table)
end

Then(/^the agents screen has these numbers$/) do |table|
  number_check(table)
end

Then(/^the session of "([^"]+)" is in the folder "([^"]+)"$/) do |name, folder|
  in_folder(name, folder)
end

Then(/^the Locals of "([^"]+)" are$/) do |path, table|
  locals_check(path, table)
end

Then(/^the roster row of "([^"]+)" is$/) do |name, table|
  roster_row_check(name, table)
end

Then(/^the old roster row of "([^"]+)" is$/) do |name, table|
  roster_row_check(name, table, RosterRowCheck::OLD_ROSTER)
end

Given(/^the dom "([^"]+)" is in the roster$/) do |dom|
  path = File.join(@home, RosterRowCheck::ROSTER)
  FileUtils.mkdir_p(File.dirname(path))
  row = { 'label' => "🎳 #{dom}", 'path' => "#{@home}/#{dom}", 'don' => dom }
  doms = { dom => row }
  File.write(path, JSON.generate('silos' => {}, 'doms' => doms))
end

Then(/^there is no roster row of "([^"]+)"$/) do |name|
  roster_row_absent_check(name)
end

Then(/^the file "([^"]+)" has no Locals section$/) do |path|
  locals_absent_check(path)
end

Then(/^these files are in the home$/) do |table|
  files_in_home(table)
end

Then(/^the files under "([^"]+)" have no word "([^"]+)"$/) do |folder, word|
  home_words_check(folder, word)
end

Then(/^these sentences read as$/) do |table|
  sentence_check(table)
end

Then(/^the screen shows$/) do |text|
  screen_text(text)
end

Then(/^the exit is (\d+)$/) do |code|
  exit_check(code.to_i)
end

Then(/^the output is one line$/) do
  raise "Expected one line in:\n#{@screen}" unless @screen.lines.size == 1
end

Then(/^the output has the line "([^"]*)"$/) do |text|
  lines = @output.gsub(DudeGrammar::ANSI, '').lines.map(&:strip)
  raise "Expected #{text.inspect} in:\n#{@output}" unless lines.include?(text)
end

Given('the output is kept') { @kept_output = @screen }

Then('the output is the kept one') do
  same = @screen == @kept_output
  raise "Expected:\n#{@kept_output}\ngot:\n#{@screen}" unless same
end

Then('the output is empty') do
  raise "Expected no output, got:\n#{@screen}" unless @screen.strip.empty?
end

Then(/^the error is one line "([^"]*)"$/) do |text|
  errors = @output.delete_prefix(@screen).lines.grep_v(NOISE).join
  raise "Expected one error line #{text.inspect} in:\n#{errors}" unless
    errors == "#{text}\n"
end

Then(/^the output has no word "([^"]+)"$/) do |word|
  raise "Found #{word} in:\n#{@output}" if @output.match?(/\b#{word}\b/)
end

Then(/^these dudes got a message$/) do |table|
  expected = table.raw.map { |name, text| "#{name}\t#{text}\n" }.join
  log = File.join(@bin, 'azor.log')
  actual = File.exist?(log) ? File.read(log) : ''
  raise "messages were #{actual.inspect}" unless actual == expected
end

Then(/^no dude got a message$/) do
  log = File.join(@bin, 'azor.log')
  actual = File.exist?(log) ? File.read(log) : ''
  raise "messages were #{actual.inspect}" unless actual.empty?
end

Then(/^these claude calls were made$/) do |table|
  lines = table.raw.map { |line, *| "#{line}\n" }
  expected = lines.join.gsub('$HOME', File.realpath(@home))
  log = File.join(@bin, 'claude.log')
  bin = File.expand_path(File.join(DudeGrammar::ROOT, 'bin', 'dude'))
  actual = File.exist?(log) ? File.read(log).gsub(bin, 'DUDE') : ''
  raise "claude calls were #{actual.inspect}" unless actual == expected
end

Then(/^no claude call was made$/) do
  log = File.join(@bin, 'claude.log')
  actual = File.exist?(log) ? File.read(log) : ''
  raise "claude calls were #{actual.inspect}" unless actual.empty?
end

Given(/^the claude leaves a restart file$/) do
  write_bin('leave_restart', '')
end

Given(/^the claude adds a value to the zshrc$/) do
  write_bin('add_mark', '')
end

Given(/^the file "([^"]+)" is in the folder$/) do |name|
  raise 'no folder: refusing to write outside the made-up home' unless @folder

  File.write(File.join(@folder, name), '')
end

Then(/^the file "([^"]+)" is still in the folder$/) do |name|
  path = File.join(@folder, name)
  raise "Expected #{name} in #{@folder}" unless File.exist?(path)
end

Then(/^the file "([^"]+)" is not in the folder$/) do |name|
  raise 'no folder: refusing to look outside the made-up home' unless @folder

  path = File.join(@folder, name)
  raise "Expected no #{name} in #{@folder}" if File.exist?(path)
end

Given(/^the claude fails each job and prints text on agents$/) do
  write_bin('claude', broken_claude_stub, 0o755)
end

Given(/^the claude is good again$/) do
  write_tools
end

Then(/^there is no roster file in the home$/) do
  path = File.join(@home, '.claude', 'dude', 'roster.json')
  raise "Found #{path}" if File.exist?(path)
end

Then(/^the file "([^"]+)" under the home says "([^"]+)"$/) do |path, text|
  actual = File.read(File.join(@home, path)).strip
  raise "#{path} says #{actual.inspect}" unless actual == text
end

Then(/^the file "([^"]+)" under the home is not there$/) do |path|
  raise "Found #{path}" if File.exist?(File.join(@home, path))
end

Given(
  /^the roster also has the fork "([^"]+)" of "([^"]+)" in dom "([^"]+)"$/
) do |name, parent, dom|
  path = File.join(home_path, RosterRowCheck::ROSTER)
  data = JSON.load_file(path)
  data["silos"][name] = {
    "id" => "7f1a2b30-3000-4000-8000-000000003010", "emoji" => "🪨",
    "dom" => dom, "fork" => name.split("⑂ ").last, "parent" => parent,
    "home" => File.join(home_path, "fig/.claude/silos/otter")
  }
  File.write(path, JSON.pretty_generate(data))
end

Then(/^the last launch was in the folder "([^"]+)"$/) do |path|
  line = File.readlines(File.join(@bin, "launch_dirs")).last
  actual = line.split(" in ").last.strip
  expected = File.realpath(path.gsub("$HOME", home_path))
  raise "Launched in #{actual}, not #{expected}" unless actual == expected
end

Given(
  'the roster also has the solo {string} in dom {string} ' \
  'with home {string} and id {string}'
) do |name, dom, home, id|
  add_solo_row(name, dom, home, id)
end

Given(
  'the roster also has the solo {string} in dom {string} ' \
  'with a shared home {string} and id {string}'
) do |name, dom, home, id|
  add_solo_row(name, dom, home, id)
end

def add_solo_row(name, dom, home, id)
  path = File.join(home_path, RosterRowCheck::ROSTER)
  data = JSON.load_file(path)
  data['silos'][name] = {
    'id' => id, 'emoji' => '🪨', 'dom' => dom, 'type' => 'solo',
    'home' => home.sub('$HOME', home_path)
  }
  File.write(path, JSON.pretty_generate(data))
end

Given('the file {string} under the home is written as {string}') do |path, text|
  full = File.join(@home, path)
  FileUtils.mkdir_p(File.dirname(full))
  File.write(full, text)
end

Given(
  'the job {string} of session {string} is named {string} with color {string}'
) do |id, session, name, color|
  dir = File.join(@home, '.claude', 'jobs', id)
  FileUtils.mkdir_p(dir)
  row = { 'id' => id, 'sessionId' => session, 'name' => name, 'color' => color }
  File.write(File.join(dir, 'state.json'), JSON.generate(row))
end
