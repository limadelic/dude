require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/choice'

module Dude
  module Dudes
    module Birth
      describe Choice do
        let(:sut) { described_class.new(registry, rows, dom, folder, homes) }
        let(:registry) { Object.new }
        let(:roster) { {} }
        let(:removed) { [] }
        let(:rows) { [] }
        let(:dom) { { 'name' => 'fig', 'path' => folder } }
        let(:folder) { '/fixture/dom/fig' }
        let(:homes) { Object.new }
        let(:home) { Object.new }
        let(:there) { false }
        let(:names) { ['CLAUDE.md'] }
        let(:taken) { sut.taken?('robin') }

        before do
          stub(registry).roster { roster }
          stub(registry).removed { removed }
          stub(registry).removed_rows { {} }
          stub(homes).new(folder, 'fig', 'robin') { home }
          stub(home).path { "#{folder}/robin" }
          stub(Files).exist?("#{folder}/robin") { there }
          stub(Files).entries("#{folder}/robin") { names }
        end

        describe '#free' do
          let(:roster) { { 'dude' => {}, 'dude1' => {} } }

          before do
            stub(homes).new(folder, 'fig', 'dude') { home }
            stub(homes).new(folder, 'fig', 'dude1') { home }
            stub(homes).new(folder, 'fig', 'dude2') { home }
          end

          it('is the first free number') { expect(sut.free).to eq('dude2') }

          context 'when a live session holds the first name' do
            let(:roster) { {} }
            let(:rows) { [{ 'name' => 'dude', 'sessionId' => 'x9' }] }

            it('is the next number') { expect(sut.free).to eq('dude1') }
          end

          context 'when the default name in other letters is on' do
            let(:roster) { { 'Dude' => {} } }

            it('skips the name in other letters') do
              expect(sut.free).to eq('dude1')
            end
          end

          context(
            'when the default name in other letters is removed and not held'
          ) do
            let(:roster) { {} }
            let(:removed) { ['Dude'] }

            before do
              stub(homes).new(folder, 'fig', 'dude') { home }
              stub(homes).new(folder, 'fig', 'Dude') { home }
              mock(Moves::Aside).taken?('Dude', registry, rows, home) { false }
            end

            it('takes the default name') { expect(sut.free).to eq('dude') }
          end

          context(
            'when the default name in other letters is removed and held'
          ) do
            let(:roster) { {} }
            let(:removed) { ['Dude'] }

            before do
              stub(homes).new(folder, 'fig', 'dude') { home }
              stub(homes).new(folder, 'fig', 'dude1') { home }
              stub(homes).new(folder, 'fig', 'Dude') { home }
              mock(Moves::Aside).taken?('Dude', registry, rows, home) { true }
            end

            it('skips the removed name it holds') do
              expect(sut.free).to eq('dude1')
            end
          end
        end

        describe '#taken?' do
          it('is free when nothing has the name') { expect(taken).to be(false) }

          context 'when the roster has the name' do
            let(:roster) { { 'robin' => { 'id' => 'r1' } } }

            it('is taken') { expect(taken).to be(true) }
          end

          context 'when a live or stopped session has the name' do
            let(:rows) { [{ 'name' => 'robin', 'sessionId' => 's1' }] }

            it('is taken') { expect(taken).to be(true) }

            context 'when a removed dude has the name too' do
              let(:removed) { ['robin'] }

              it('is taken') { expect(taken).to be(true) }
            end
          end

          context 'when only a removed dude has the name' do
            let(:removed) { ['robin'] }
            let(:held) { Object.new }

            before do
              mock(Moves::Aside).taken?('robin', registry, rows, home) { held }
            end

            it('is what the aside says of his folder') do
              expect(taken).to be(held)
            end
          end

          context 'when the home folder exists' do
            let(:there) { true }

            it('is taken') { expect(taken).to be(true) }
          end

          context 'when the home folder has only locals of forks' do
            let(:there) { true }
            let(:names) { ['CLAUDE.local.kit.md'] }

            it('is free') { expect(taken).to be(false) }
          end

          context 'when there is no dom' do
            let(:dom) { nil }

            before { stub(homes).new(folder, nil, 'robin') { home } }

            it('is free when no home is there') { expect(taken).to be(false) }
          end
        end
      end
    end
  end
end
