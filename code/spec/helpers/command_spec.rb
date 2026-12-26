require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/command'
require_relative '../../lib/dude/helpers/dudes_command'
require_relative '../../lib/dude/helpers/transcript_command'
require_relative '../../lib/dude/helpers/background_tasks_command'

describe Dude::Helpers::Command do
  let(:klass) do
    Class.new(described_class) do
      def self.exit_on_failure? = true

      desc 'version', 'Print the version'
      def version = puts('1')

      desc 'tell NAME MESSAGE', 'Tell a dude'
      def tell(name, message) = puts(message)

      desc 'unpub', 'Tear down'
      def unpub = puts('clean')
    end
  end

  it 'refuses one word after a command that takes none' do
    expect { klass.start(%w[version now]) }.to(
      raise_error(SystemExit, 'Usage: dude version') do |error|
        expect(error.status).to eq(1)
      end
    )
  end

  {
    'dudes list' => [Dude::Helpers::DudesCommand, 'list'],
    'transcript scan' => [Dude::Helpers::TranscriptCommand, 'scan'],
    'background_tasks list' => [Dude::Helpers::BackgroundTasksCommand, 'list']
  }.each do |usage, (group, command)|
    it "prints the whole command for #{usage}" do
      expect { group.start([command, 'now']) }.to(
        raise_error(SystemExit, "Usage: dude #{usage}")
      )
    end
  end

  it 'keeps the thor error for unpub, which has its own ruling' do
    expect { klass.start(%w[unpub now]) }.to(
      raise_error(SystemExit).and(output(/was called with/).to_stderr)
    )
  end
end
