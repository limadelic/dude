require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/cli'
require_relative '../../../lib/dude/helpers/command'
require_relative '../../../lib/dude/helpers/transcript_command'

module Dude
  module Helpers
    describe Command do
      let(:cli) { Cli }
      let(:quit) { having_attributes(status: 1) }

      describe 'a command that takes no name' do
        let(:cli) { TranscriptCommand }
        let(:args) { %w[scan now] }
        let(:usage) { 'Usage: dude transcript scan' }

        it 'refuses one word after it' do
          expect { cli.start(args) }.to raise_error(SystemExit, usage)
        end

        it 'exits with status 1' do
          expect { cli.start(args) }.to raise_error(quit)
        end
      end

      describe 'a top-level command that takes no name' do
        let(:args) { %w[version now] }
        let(:usage) { 'Usage: dude version' }

        def start = cli.start(args)

        it 'refuses one word after version' do
          expect { cli.start(args) }.to raise_error(SystemExit, usage)
        end

        it 'exits 1' do
          expect { start }.to raise_error(having_attributes(status: 1))
        end
      end

      describe 'a command with a name and a wrong count' do
        let(:args) { %w[home_file] }

        before { dont_allow(terminal).abort }

        it 'leaves the error to Thor and never aborts with usage' do
          expect { cli.start(args) }.to raise_error(quit)
        end
      end

      {
        'transcript scan' => %w[transcript scan],
        'recap guard' => %w[recap guard]
      }.each do |label, words|
        describe "#{label} with one word too many" do
          let(:args) { [*words, 'now'] }
          let(:text) { "Usage: dude #{label}" }

          it 'prints the whole command with its subcommand' do
            expect { cli.start(args) }.to raise_error(SystemExit, text)
          end
        end
      end
    end
  end
end
