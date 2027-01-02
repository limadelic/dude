require_relative '../../../../spec_helper'
require 'dude/interface/commands/acts/migos_command'

module Dude
  module Interface
    module Commands
      module Acts
        describe MigosCommand do
          let(:sut) { described_class.new(words, registry, roster) }
          let(:run) { sut.call }
          let(:registry) { Object.new }
          let(:roster) { Object.new }
          let(:parentage) { Object.new }
          let(:local) { Object.new }
          let(:rows) { { 'dude' => { 'migos' => %w[otter wren] } } }
          let(:two) { 'that means more than one dude: name one' }

          before do
            stub(registry).roster { rows }
            stub(registry).parentage { parentage }
            stub(Local::CallerLocal).new(registry) { local }
            stub(local).name { 'dude' }
          end

          describe 'with no words' do
            let(:words) { [] }

            context 'with a list' do
              before do
                mock(Terminal).puts('otter')
                mock(Terminal).puts('wren')
              end

              it('shows each migo on its line') { run }
            end

            context 'with no list' do
              let(:rows) { {} }

              before do
                mock(Terminal).puts('no migos, type: dude migos set NAME NAME')
              end

              it('says what to type') { run }
            end
          end

          describe 'with the owner before it' do
            let(:words) { %w[@ otter migos] }
            let(:rows) { { 'otter' => {} } }
            let(:text) { 'no migos, type: dude otter migos set NAME NAME' }

            before { mock(Terminal).puts(text) }

            it('says what to type for that owner') { run }
          end

          describe 'with a migo owner that is no dude' do
            let(:words) { %w[@ kite migos] }
            let(:rows) { {} }
            let(:msg) { 'no dude named kite' }

            before do
              mock(Dudes::NoDude).named('kite', registry) { raise Refusal, msg }
            end

            it('is refused') { expect { run }.to raise_error(Refusal, msg) }
          end

          describe 'with a migo owner that is removed' do
            let(:words) { %w[@ wren migos] }
            let(:rows) { {} }
            let(:msg) { 'wren is removed, bring it back with: dude wren on' }

            before do
              mock(Dudes::NoDude).named('wren', registry) { raise Refusal, msg }
            end

            it('is refused') { expect { run }.to raise_error(Refusal, msg) }
          end

          describe 'with a solos term before it' do
            let(:words) { %w[solos migos] }

            it('is refused') { expect { run }.to raise_error(Refusal, two) }
          end

          describe 'with a minus name before it' do
            let(:words) { %w[-@ otter migos] }

            it('is refused') { expect { run }.to raise_error(Refusal, two) }
          end

          describe 'with plan and an id' do
            let(:words) { %w[migos plan x] }
            let(:plan) { Object.new }

            before do
              argv = %w[@ otter @ wren plan x]
              stub(Notes::PlanCommand).new(argv, registry) { plan }
              mock(plan).call
            end

            it('runs the plan for all migos at once') { run }
          end

          describe 'with plan and two ids' do
            let(:words) { %w[migos plan x y] }

            before do
              stub(Terminal).warn(anything)
              dont_allow(Notes::PlanCommand).new(anything, anything)
            end

            it('answers usage') { expect { run }.to raise_error(SystemExit) }
          end

          describe 'with a dom before it' do
            let(:words) { %w[dom dude migos] }

            it('is refused') { expect { run }.to raise_error(Refusal, two) }
          end

          describe 'with two owners' do
            let(:words) { %w[@ otter @ wren migos] }

            it('is refused') { expect { run }.to raise_error(Refusal, two) }
          end

          describe 'with set and two names' do
            let(:words) { %w[set kite plum] }

            before do
              stub(parentage).answering('kite') { ['kite'] }
              stub(parentage).answering('plum') { ['plum'] }
              mock(roster).migos('dude', %w[kite plum])
            end

            it('writes the list') { run }
          end

          describe 'with set and two names printed' do
            let(:words) { %w[set kite plum] }

            before do
              stub(parentage).answering('kite') { ['kite'] }
              stub(parentage).answering('plum') { ['plum'] }
              stub(roster).migos(anything, anything)
              dont_allow(Terminal).puts(anything)
            end

            it('prints nothing') { run }
          end

          describe 'with the last part of a name' do
            let(:words) { %w[set kent] }

            before do
              stub(parentage).answering('kent') { ['kite.kent'] }
              mock(roster).migos('dude', ['kite.kent'])
            end

            it('stores the full name') { run }
          end

          describe 'with a name that answers two dudes' do
            let(:words) { %w[set kite] }

            before do
              stub(parentage).answering('kite') { %w[dude.kite oak.kite] }
              dont_allow(roster).migos(anything, anything)
            end

            it('is refused') { expect { run }.to raise_error(Refusal, two) }
          end

          describe 'with a name that is not a dude' do
            let(:words) { %w[set kite gecko] }

            before do
              stub(parentage).answering('kite') { ['kite'] }
              stub(parentage).answering('gecko') { [] }
              stub(Dudes::NoDude).named('gecko', registry) do
                raise Refusal, 'no gecko'
              end
              dont_allow(roster).migos(anything, anything)
            end

            it('is refused with nothing written') do
              expect { run }.to raise_error(Refusal, 'no gecko')
            end
          end

          describe 'with the name of the caller' do
            let(:words) { %w[set kite] }

            before do
              stub(parentage).answering('kite') { ['dude'] }
              dont_allow(roster).migos(anything, anything)
            end

            it('is refused') { expect { run }.to raise_error(Refusal) }
          end

          describe 'with an owner that is no dude' do
            let(:words) { %w[set kite] }
            let(:rows) { {} }
            let(:msg) { 'no dude named dude' }

            before do
              stub(parentage).answering('kite') { ['kite'] }
              mock(Dudes::NoDude).named('dude', registry) { raise Refusal, msg }
              dont_allow(roster).migos(anything, anything)
            end

            it('is refused') { expect { run }.to raise_error(Refusal, msg) }
          end

          describe 'with a name twice' do
            let(:words) { %w[set kite kite] }

            before do
              stub(parentage).answering('kite') { ['kite'] }
              mock(roster).migos('dude', ['kite'])
            end

            it('keeps its first place') { run }
          end

          describe 'with set and no names' do
            let(:words) { %w[set] }

            before { mock(roster).migos('dude', []) }

            it('writes an empty list') { run }
          end

          describe 'with a command for each migo' do
            let(:words) { %w[migos todo] }
            let(:each) { Object.new }

            before do
              stub(MigosEach).new(%w[otter wren], %w[todo], registry) { each }
              mock(each).call
            end

            it('runs it for each migo') { run }
          end

          describe 'with no list and a command' do
            let(:words) { %w[migos todo] }
            let(:rows) { {} }

            before do
              mock(Terminal).puts('no migos, type: dude migos set NAME NAME')
            end

            it('says what to type') { run }
          end
        end
      end
    end
  end
end
