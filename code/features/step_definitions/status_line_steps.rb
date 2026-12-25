require 'fileutils'
require 'json'
require 'tmpdir'
require_relative '../../lib/cuke/status_line'
require_relative '../../lib/cuke/status_line_account'
require_relative '../../lib/cuke/dude'
require_relative '../../lib/dude/status_line/format'
require_relative '../../lib/dude/status_line/status_file'
require_relative '../../lib/dude/status_line/anthropic_token'
require_relative '../../lib/dude/status_line/daily_checkpoint'
require_relative '../support/status_line_helpers'
require_relative '../support/security_stub'

World(Cuke::Dude)
World(Cuke::StatusLine)
World(StatusLineHelpers)
World(SecurityStub)

Before('@status_line') do
  @real_home = ENV['HOME']
  @real_path = ENV['PATH']
  @real_activity = ENV['CLAUDE_ACTIVITY_URL']
  @real_compact = ENV['CLAUDE_CODE_AUTO_COMPACT_WINDOW']
  @status_root = Dir.mktmpdir('status_line')
  @bin = File.join(@status_root, 'bin')
  @status_dir = File.join(@status_root, 'cwd')
  ENV['HOME'] = File.join(@status_root, 'home')
  ENV['PATH'] = "#{@bin}:#{@real_path}"
  FileUtils.mkdir_p([@bin, @status_dir])
  write_security_stub
  FileUtils.mkdir_p(Dude::StatusLine::StatusFile.home)
  Cuke::StatusLine.world = self
end

After('@status_line') do
  ENV['HOME'] = @real_home
  ENV['PATH'] = @real_path
  ENV['CLAUDE_ACTIVITY_URL'] = @real_activity
  ENV['CLAUDE_CODE_AUTO_COMPACT_WINDOW'] = @real_compact
  FileUtils.remove_entry(@status_root)
end

def write_security_stub
  path = File.join(@bin, 'security')
  File.write(path, security_stub)
  File.chmod(0o755, path)
end

MODELS_PATTERN = Regexp.new(
  '^(\d+) haiku at \$(\d+), (\d+) sonnet at \$(\d+), ' \
  '(\d+) opus at (\d+)\$ requests$'
)

Given('{int}% context usage') do |percent|
  @context_percent = percent
  @activity = nil
end

Given('the {word} model') do |model|
  @active_model = model
end

Given(MODELS_PATTERN) do |*counts|
  models = build_models_from_counts(counts)
  set_activity_response(models)
  write_models_transcript(models)
end

Then(
  /^the "(.*?)" section shows "(.*?)"(?: in (\w+))?$/
) do |section_name, expected, color|
  Cuke::StatusLine.verify(section_name, expected, color)
end

Given('the {string} piece is on') do |piece|
  FileUtils.mkdir_p(File.join(Dir.home, '.claude', 'dude'))
  File.write(
    File.join(Dir.home, '.claude', 'dude', 'bar.json'),
    JSON.generate('pieces' => { piece => true })
  )
end

Given('the account is {string}') do |email|
  Cuke::StatusLineAccount.write_account(email)
end

Given('the account marks are') do |table|
  Cuke::StatusLineAccount.write_marks(table.rows_hash)
end

Then(
  'the {string} mark comes right after the {string} section'
) do |mark, section|
  Cuke::StatusLineAccount.mark_after(mark, section)
end

Given('a fake token for the usage reply') do
  path = File.join(Dir.home, '.claude', '.credentials.json')
  FileUtils.mkdir_p(File.dirname(path))
  token = { 'claudeAiOauth' => { 'accessToken' => 'cuke-fake-token' } }
  File.write(path, JSON.generate(token))
end

Given(
  'the usage reply has a spend of {float} and a monthly limit of {word}'
) do |spend, limit|
  Cuke::StatusLine.usage_reply(spend, limit)
end

Given('the day started with {float} of the month spent') do |spent|
  Dude::StatusLine::DailyCheckpoint.new.write(
    spent: spent, date: Date.today.to_s,
    month_spend_at_day_start: spent, days_left: 10
  )
end

Then('the status line shows {string}') do |text|
  line = Dude::StatusLine::Format.strip(Cuke::StatusLineAccount.rendered)
  raise "Expected '#{text}' in: #{line}" unless line.include?(text)
end
