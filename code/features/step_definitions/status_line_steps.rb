require 'json'
require 'tmpdir'
require_relative '../../lib/cuke/status_line'
require_relative '../../lib/cuke/dude'
require_relative '../../lib/dude/status_line/format'
require_relative '../../lib/dude/status_line/anthropic_token'
require_relative '../../lib/dude/status_line/daily_checkpoint'
require_relative '../support/status_line_helpers'

World(Cuke::Dude)
World(Cuke::StatusLine)
World(StatusLineHelpers)

Before('@status_line') do
  @real_home = ENV['HOME']
  ENV['HOME'] = Dir.mktmpdir('status_line_home')
  Cuke::StatusLine.world = self
end

After('@status_line') do
  ENV['HOME'] = @real_home
end

CONTEXT_TOKENS_PER_PERCENT = 1_670
BASE_BEFORE_CLEAR = 90
CLEAR_LINE = JSON.generate(
  type: 'user',
  message: { role: 'user', content: '<command-name>/clear</command-name>' }
)

MODELS_PATTERN = Regexp.new(
  '^(\d+) haiku at \$(\d+), (\d+) sonnet at \$(\d+), ' \
  '(\d+) opus at (\d+)\$ requests$'
)

Given('{int}% context usage') do |percent|
  @context_percent = percent
  @activity = nil
end

Given('a context base of {int}%') do |percent|
  path = File.join(ENV.fetch('HOME'), 'session.jsonl')
  lines = [usage_line(BASE_BEFORE_CLEAR), CLEAR_LINE, usage_line(percent)]
  File.write(path, lines.map { |line| "#{line}\n" }.join)
  @context_transcript = path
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

Then(/^the "(.*?)" section is empty$/) do |section_name|
  output = dude('status_line').strip
  section = Cuke::StatusLineResult.new(output)[section_name]
  verify_status_section_empty(section_name, section)
end
