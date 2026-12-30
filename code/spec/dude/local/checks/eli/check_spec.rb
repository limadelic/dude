require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/local/checks/eli_check'

module Dude
  module Local
    module Checks
      describe EliCheck do
        let(:sut) { described_class.new(blocks, roster, locals, eli) }
        let(:locals) { Object.new }
        let(:eli) { Object.new }
        let(:roster) { {} }
        let(:calls) { [] }
        let(:blocks) do
          [
            [
              '🦋 moth',
              [['moth.gnat', '  moth.gnat'], ['moth.wasp', '  moth.wasp']]
            ]
          ]
        end
        let(:paths) do
          {
            'moth.gnat' => '/fixture/gnat/CLAUDE.local.md',
            'moth.wasp' => '/fixture/wasp/CLAUDE.local.md'
          }
        end
        let(:hits) { {} }

        before do
          stub(locals).of { |name| paths[name] }
          stub(eli).check do |argv|
            calls << argv
            hits.fetch(argv.last, [])
          end
        end

        describe '#lines' do
          context 'when a dude is its own solo' do
            let(:roster) do
              { 'moth.gnat' => { 'dom' => 'moth', 'type' => 'solo' } }
            end
            let(:blocks) { [['🦋 moth', [['moth.gnat', '  moth.gnat']]]] }

            before { sut.lines }

            it 'checks its local with the gig word' do
              expect(calls).to eq([['local', 'gig', paths['moth.gnat']]])
            end
          end

          context 'when a dude is its own idol' do
            let(:roster) do
              { 'moth.gnat' => { 'dom' => 'moth', 'type' => 'idol' } }
            end
            let(:blocks) { [['🦋 moth', [['moth.gnat', '  moth.gnat']]]] }

            before { sut.lines }

            it 'checks its local with the role word' do
              expect(calls).to eq([['local', 'role', paths['moth.gnat']]])
            end
          end

          context 'when a fork is checked' do
            let(:roster) do
              {
                'moth.gnat' => { 'dom' => 'moth', 'type' => 'solo' },
                'moth.gnat ⑂ x' => {
                  'dom' => 'moth', 'parent' => 'moth.gnat', 'fork' => 'x'
                }
              }
            end
            let(:blocks) do
              [['🦋 moth', [['moth.gnat ⑂ x', '  moth.gnat ⑂ x']]]]
            end
            let(:paths) do
              { 'moth.gnat ⑂ x' => '/fixture/x/CLAUDE.local.x.md' }
            end

            before { sut.lines }

            it 'checks its local with no word' do
              expect(calls).to eq([['local', '/fixture/x/CLAUDE.local.x.md']])
            end
          end

          context 'when every dude passes' do
            it 'shows only the count' do
              expect(sut.lines).to eq(['0 of 2 fail'])
            end
          end

          context 'when a dude fails' do
            let(:hits) { { paths['moth.wasp'] => ['local/nodate has a date'] } }

            let(:lines) do
              [
                '🦋 moth', '  moth.wasp', '    local/nodate has a date',
                '1 of 2 fail'
              ]
            end

            it 'shows the dom, the dude line, its eli lines and the count' do
              expect(sut.lines).to eq(lines)
            end
          end

          context 'when a dude fails and has no dom' do
            let(:blocks) do
              [
                [
                  nil,
                  [['moth.gnat', '  moth.gnat'], ['moth.wasp', '  moth.wasp']]
                ]
              ]
            end
            let(:hits) { { paths['moth.wasp'] => ['local/nodate has a date'] } }

            let(:lines) do
              ['  moth.wasp', '    local/nodate has a date', '1 of 2 fail']
            end

            it 'shows its line and eli lines with no empty line before them' do
              expect(sut.lines).to eq(lines)
            end
          end

          context 'when a dude fails in a dom that comes after a passing dom' do
            let(:blocks) do
              [
                ['🦋 moth', [['moth.gnat', '  moth.gnat']]],
                ['🍄 lichen', [['lichen.fern', '  lichen.fern']]]
              ]
            end
            let(:paths) do
              {
                'moth.gnat' => '/fixture/gnat/CLAUDE.local.md',
                'lichen.fern' => '/fixture/fern/CLAUDE.local.md'
              }
            end
            let(:hits) { { paths['lichen.fern'] => ['local/keylen too long'] } }

            let(:lines) do
              [
                '🍄 lichen', '  lichen.fern', '    local/keylen too long',
                '1 of 2 fail'
              ]
            end

            it 'shows only the failing dom' do
              expect(sut.lines).to eq(lines)
            end
          end

          context 'when a dude has no local' do
            let(:paths) { { 'moth.gnat' => '/fixture/gnat/CLAUDE.local.md' } }

            it 'counts it as a dude with no local' do
              expect(sut.lines).to eq(['0 of 2 fail, 1 has no local'])
            end
          end

          context 'when two dudes have no local' do
            let(:paths) { {} }

            it 'counts them as two with no local' do
              expect(sut.lines).to eq(['0 of 2 fail, 2 have no local'])
            end
          end

          context 'when a fork has no local of its own' do
            let(:blocks) do
              fork = ['moth.gnat ⑂ x', '  moth.gnat ⑂ x']
              [['🦋 moth', [['moth.gnat', '  moth.gnat'], fork]]]
            end
            let(:paths) { { 'moth.gnat' => '/fixture/gnat/CLAUDE.local.md' } }

            it 'leaves the fork out of the count' do
              expect(sut.lines).to eq(['0 of 1 fail'])
            end
          end

          context 'when the set is empty' do
            let(:blocks) { [] }

            it 'shows 0 dudes' do
              expect(sut.lines).to eq(['0 dudes'])
            end
          end
        end

        describe '#failed?' do
          context 'when a dude fails' do
            let(:hits) { { paths['moth.wasp'] => ['local/nodate has a date'] } }

            it 'is true' do
              expect(sut.failed?).to be(true)
            end
          end

          context 'when no dude fails' do
            it 'is false' do
              expect(sut.failed?).to be(false)
            end
          end
        end
      end
    end
  end
end
