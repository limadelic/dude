require_relative '../../../../spec_helper'
require 'dude/interface/commands/acts/migos_each'

module Dude
  module Interface
    module Commands
      module Acts
        describe MigosEach do
          let(:sut) { described_class.new(names, words, registry, runner) }
          let(:run) { sut.call }
          let(:registry) { Object.new }
          let(:runner) { Object.new }
          let(:kite) { Object.new }
          let(:wren) { Object.new }
          let(:names) { %w[wren kite] }

          describe 'with a command' do
            let(:words) { %w[todo] }

            before do
              stub(runner).new(['@', 'wren', 'todo'], registry) { wren }
              stub(runner).new(['@', 'kite', 'todo'], registry) { kite }
              mock(wren).call
              mock(kite).call
            end

            it('runs it in the typed order') { run }
          end

          describe 'with a word that is no command' do
            let(:words) { %w[grow] }

            before { dont_allow(runner).new(anything, anything) }

            let(:text) { 'grow is no command, type: dude migos todo' }

            it('is refused') { expect { run }.to raise_error(Refusal, text) }
          end

          describe 'with a migo that refuses' do
            let(:words) { %w[todo] }

            before do
              stub(runner).new(['@', 'wren', 'todo'], registry) { wren }
              stub(runner).new(['@', 'kite', 'todo'], registry) { kite }
              stub(wren).call { raise Refusal, 'no wren' }
              mock(kite).call
              mock(Terminal).puts('no wren')
              mock(Terminal).exit(1) { raise SystemExit }
            end

            it('exits 1') { expect { run }.to raise_error(SystemExit) }
          end
        end
      end
    end
  end
end
