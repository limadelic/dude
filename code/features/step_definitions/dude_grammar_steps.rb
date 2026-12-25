require 'fileutils'
require 'json'
require 'open3'
require 'yaml'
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
  /^the parked silo "([^"]+)" is in off\.json with id "([^"]+)"$/
) do |name, id|
  path = File.join(@home, '.claude', 'dude', 'off.json')
  FileUtils.mkdir_p(File.dirname(path))
  File.write(path, JSON.generate(name => { 'id' => id, 'cwd' => @home }))
  touch_transcript(id)
end

Given(
  /^the roster also has the silo "([^"]+)" in dom "([^"]+)" with id "([^"]+)"$/
) do |name, dom, id|
  path = File.join(@home, RosterRowCheck::ROSTER)
  data = JSON.parse(File.read(path))
  row = { 'id' => id, 'emoji' => '🪨', 'dom' => dom, 'type' => 'solo' }
  data['silos'][name] = row
  File.write(path, JSON.generate(data))
  touch_transcript(id)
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

Then('the output is empty') do
  raise "Expected no output, got:\n#{@screen}" unless @screen.strip.empty?
end

Then('the output has no escape code') do
  raise "Found an escape code in:\n#{@screen}" if @screen.include?("\e")
end

Then('the screen has the titles of the book index in order') do
  index = File.expand_path('../../lib/dude/book/index.yml', __dir__)
  wanted = book_titles(YAML.load_file(index))
  found = @screen.lines.map(&:chomp)
  message = "Expected:\n#{wanted.join("\n")}\ngot:\n#{@screen}"
  raise message unless found == wanted
end

def book_titles(nodes, depth = 0)
  nodes.flat_map do |node|
    title, children = node.is_a?(Hash) ? node.first : [node, []]
    ["#{'  ' * depth}- #{title}", *book_titles(children, depth + 1)]
  end
end

Then(/^the output has no word "([^"]+)"$/) do |word|
  raise "Found #{word} in:\n#{@output}" if @output.match?(/\b#{word}\b/)
end

Then(/^these silos got a message$/) do |table|
  expected = table.raw.map { |name, text| "#{name}\t#{text}\n" }.join
  log = File.join(@bin, 'azor.log')
  actual = File.exist?(log) ? File.read(log) : ''
  raise "messages were #{actual.inspect}" unless actual == expected
end

Then(/^no silo got a message$/) do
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
