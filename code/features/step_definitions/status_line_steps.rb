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

World(Cuke::Dude)
World(Cuke::StatusLine)
World(StatusLineHelpers)

Before('@status_line') do
  @real_home = ENV['HOME']
  ENV['HOME'] = Dir.mktmpdir('status_line_home')
  FileUtils.mkdir_p(Dude::StatusLine::StatusFile.home)
  @status_dir = Dir.mktmpdir('status_line_cwd')
  Cuke::StatusLine.world = self
end

After('@status_line') do
  ENV['HOME'] = @real_home
end

MODELS_PATTERN = Regexp.new(
  '^(\d+) haiku at \$(\d+), (\d+) sonnet at \$(\d+), ' \
  '(\d+) opus at (\d+)\$ requests$'
)

Given('{int}% context usage') do |percent|
  @context_percent = percent
  @activity = nil
end

Given('a context base of {int}%') do |percent|
  Dude::StatusLine::StatusFile.save(
    Dude::StatusLine::StatusFile.home,
    'base' => { Cuke::StatusLine::SESSION_ID => percent }
  )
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

Given('the account is {string}') do |email|
  Cuke::StatusLineAccount.write_account(email)
end

Given('the account is {string} of type {string}') do |email, type|
  Cuke::StatusLineAccount.write_account(email, type)
end

Given('the account marks are') do |table|
  Cuke::StatusLineAccount.write_marks(table.rows_hash)
end

Then(
  'the {string} mark comes right after the {string} section'
) do |mark, section|
  Cuke::StatusLineAccount.mark_after(mark, section)
end

Then('the status line has no {string}') do |text|
  Cuke::StatusLineAccount.line_without(text)
end

Then('the line is the same as with no account') do
  Cuke::StatusLineAccount.same_as_no_account
end
