require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'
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
    'dudes list' => %w[dudes list],
    'transcript scan' => %w[transcript scan],
    'background_tasks list' => %w[background_tasks list],
    'recap guard' => %w[recap guard]
  }.each do |usage, words|
    it "prints the whole command for #{usage}" do
      expect { Dude::Helpers::Cli.start([*words, 'now']) }.to(
        raise_error(SystemExit, "Usage: dude #{usage}")
      )
    end
  end

  it 'prints the usage for abide with words after it' do
    expect { Dude::Helpers::Cli.start(%w[abide by the rules]) }.to(
      raise_error(SystemExit, 'Usage: dude abide') do |error|
        expect(error.status).to eq(1)
      end
    )
  end

  it 'prints the usage for unpub with a word after it' do
    expect { klass.start(%w[unpub now]) }.to(
      raise_error(SystemExit, 'Usage: dude unpub') do |error|
        expect(error.status).to eq(1)
      end
    )
  end
end
