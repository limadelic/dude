require_relative '../../../spec_helper'
require 'dude/interface/cli'
require 'dude/interface/commands/transcript_command'

module Dude
  module Interface
    module Help
      describe Commands::TranscriptCommand, '.start' do
        let(:quit) { having_attributes(status: 1) }

        describe 'a command that takes no name' do
          let(:args) { %w[scan now] }
          let(:usage) { 'Usage: dude transcript scan' }
          let(:run) { expect { described_class.start(args) } }

          it 'refuses one word after it' do
            run.to raise_error(SystemExit, usage)
          end

          it 'exits with status 1' do
            expect { described_class.start(args) }.to raise_error(quit)
          end
        end
      end

      describe Cli, '.start' do
        let(:quit) { having_attributes(status: 1) }

        describe 'a top-level command that takes no name' do
          let(:args) { %w[version now] }
          let(:usage) { 'Usage: dude version' }

          def start = described_class.start(args)

          it 'refuses one word after version' do
            expect { start }.to raise_error(SystemExit, usage)
          end

          it 'exits 1' do
            expect { start }.to raise_error(having_attributes(status: 1))
          end
        end

        describe 'a command with a name and a wrong count' do
          let(:args) { %w[home_file] }

          before { dont_allow(Terminal).abort }

          it 'leaves the error to Thor and never aborts with usage' do
            expect { described_class.start(args) }.to raise_error(quit)
          end
        end

        {
          'transcript scan' => %w[transcript scan],
          'recap guard' => %w[recap guard]
        }.each do |label, words|
          describe "#{label} with one word too many" do
            let(:args) { [*words, 'now'] }
            let(:text) { "Usage: dude #{label}" }
            let(:run) { expect { described_class.start(args) } }

            it 'prints the whole command with its subcommand' do
              run.to raise_error(SystemExit, text)
            end
          end
        end
      end
    end
  end
end
