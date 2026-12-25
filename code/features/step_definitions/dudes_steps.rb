require 'rspec/mocks/standalone'
require_relative '../support/dudes_helpers'

World(RSpec::Mocks::ExampleMethods)
World(DudesHelpers)

Before('@alley_pr') do
  ENV['ALLEY_PR_WORKFLOW_ORG'] = 'BuildBot'
end

After do
  RSpec::Mocks.teardown if @mocks
  RSpec::Mocks.setup if @mocks
  @mocks = nil
end

After('@alley_pr') do
  ENV.delete('ALLEY_PR_WORKFLOW_ORG')
end

When(/^~ (.+)$/) do |cmd, *rest|
  table = rest.flatten.compact.first
  @mocks ||= []
  @mocks << [cmd, table&.raw&.flatten&.map(&:strip)&.join("\n")]
end

When(/^> \/(.+):$/) do |command, table|
  stub_backticks(@mocks)
  require 'dude/helpers/cli'
  @output = capture_stdout { Dude::Helpers::Cli.start(command.split) }
  verify_table(table)
end
