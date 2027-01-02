require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/views/list_command'
require_relative '../../../../../lib/dude/dudes/talk/loops/nag_list'
require_relative '../../../../../lib/dude/dudes/talk/loops/list'
require_relative '../../../../../lib/dude/local/caller_local'

module Dude
  module Interface
    module Commands
      module Views
        describe ListCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[dom bay nags] }
          let(:registry) { Object.new }
          let(:selection) { Object.new }
          let(:nags) { Object.new }
          let(:loops) { Object.new }
          let(:live) { Object.new }
          let(:nag_row) do
            ['bay.reed', '1h', 'stuck', '/fixture/a/state.json', false]
          end
          let(:other_nag) {
            ['moss.pike', '2d', 'login', '/fixture/b/state.json', false]
          }
          let(:loop_row) do
            ['bay.reed', 'Every hour', 'beat', 'c7e638ea', 'sess']
          end
          let(:other_loop) do
            ['moss.pike', 'Every hour', 'sweep', 'd8f749fb', 'sess']
          end
          let(:blocks) { [['🌊 bay', [['bay.reed', '  bay.reed']]]] }
          let(:caller_local) { Object.new }
          let(:caller_name) { nil }

          before do
            stub(Local::CallerLocal).new { caller_local }
            stub(caller_local).name { caller_name }
            stub(Filters).sources { { 'nags' => nags, 'loops' => loops } }
            stub(Target::Selection).new { selection }
            stub(selection).blocks { blocks }
            stub(registry).removed { [] }
            stub(registry).removed_rows { {} }
            stub(Claude::Agents).new { live }
            stub(live).rows('--all') { [] }
            stub(nags).rows { [nag_row, other_nag] }
            stub(nags).clear { true }
            stub(loops).rows { [loop_row, other_loop] }
            stub(loops).clear { true }
          end

          def exit_status
            yield
          rescue SystemExit => error
            error.status
          end

          describe '#listed?' do
            context 'when nags is a filter' do
              it('is listed') { expect(sut.listed?).to be true }
            end

            context 'when nags is only taken out' do
              let(:words) { %w[ls -nags] }

              it('is not listed') { expect(sut.listed?).to be false }
            end

            context 'when color is a filter' do
              let(:words) { %w[ls color] }

              it('is not listed') { expect(sut.listed?).to be false }
            end

            context 'when off is given to color' do
              let(:words) { %w[ls color off] }

              it('is not listed') { expect(sut.listed?).to be false }
            end
          end

          describe '#list' do
            context 'when nags is a filter' do
              before do
                mock(nags).call([nag_row]) { ['1  bay.reed  1h  stuck'] }
                mock(Terminal).puts(['1  bay.reed  1h  stuck'])
              end

              it('prints the nags') { sut.list }
            end

            context 'when nags is the only filter' do
              let(:words) { %w[nags] }
              let(:blocks) { [] }

              before do
                mock(nags).call([nag_row, other_nag]) {
                  ['1  bay.reed', '2  moss.pike']
                }
                mock(Terminal).puts(['1  bay.reed', '2  moss.pike'])
              end

              it('prints every nag') { sut.list }
            end

            context 'when a dude is removed and nags is the only filter' do
              let(:words) { %w[nags] }
              let(:blocks) { [] }

              before do
                stub(registry).removed { ['moss.pike'] }
                mock(nags).call([nag_row]) { ['1  bay.reed'] }
                mock(Terminal).puts(['1  bay.reed'])
              end

              it('prints kept nags') { sut.list }
            end

            context 'when a dude is removed and loops is the only filter' do
              let(:words) { %w[loops] }
              let(:blocks) { [] }

              before do
                stub(registry).removed { ['bay.reed'] }
                mock(loops).call([other_loop]) { ['1  moss.pike'] }
                mock(Terminal).puts(['1  moss.pike'])
              end

              it('prints kept loop') { sut.list }
            end

            context 'when loops comes after nags' do
              let(:words) { %w[nags dom bay loops] }

              before do
                mock(loops)
                  .call([loop_row]) { ['1  bay.reed  Every hour  beat'] }
                mock(Terminal).puts(['1  bay.reed  Every hour  beat'])
              end

              it('prints loops') { sut.list }
            end
          end

          describe '#off' do
            context 'when nags is the list' do
              let(:words) { %w[dom bay nags off] }

              before { mock(nags).clear([nag_row], [1]) { true } }

              it('clears every nag of the set') { sut.off }
            end

            context 'when nags is cleared' do
              let(:words) { %w[dom bay nags off] }

              it('does not exit') { sut.off }
            end

            context 'when a dude is removed and nags is the list' do
              let(:words) { %w[nags off] }

              before do
                stub(registry).removed { ['moss.pike'] }
                mock(nags).clear([nag_row], [1]) { true }
              end

              it('clears the nags of dudes that are not removed') { sut.off }
            end

            context 'when loops is the last list word' do
              let(:words) { %w[nags loops off] }

              before { mock(loops).clear([loop_row], [1]) { true } }

              it('clears every loop of the set') { sut.off }
            end

            context 'when a loop is not cleared' do
              let(:words) { %w[nags loops off] }

              before { stub(loops).clear { false } }

              it('exits 1') { expect(exit_status { sut.off }).to eq(1) }
            end
          end

          describe 'off and rm take exactly what ls shows' do
            let(:agents) { Object.new }
            let(:words) { %w[nags] }
            let(:blocks) { [] }
            let(:new_session) do
              [
                {
                  'name' => 'bay.reed',
                  'sessionId' => 'new',
                  'state' => 'running'
                }
              ]
            end
            let(:old_session) do
              [
                {
                  'name' => 'bay.reed',
                  'sessionId' => 'old',
                  'state' => 'running'
                }
              ]
            end

            before do
              stub(Claude::Agents).new { agents }
              stub(registry).removed { ['bay.reed'] }
              stub(registry)
                .removed_rows { { 'bay.reed' => { 'id' => 'old' } } }
            end

            context(
              'when a new session holds the removed name and nags are listed'
            ) do
              before do
                stub(agents).rows { new_session }
                mock(nags).call([nag_row, other_nag]) {
                  ['1  bay.reed', '2  moss.pike']
                }
                mock(Terminal).puts(['1  bay.reed', '2  moss.pike'])
              end

              it('lists both nags') { sut.list }
            end

            context 'when a new session holds the removed name, off clears' do
              before do
                stub(agents).rows { new_session }
                mock(nags).clear([nag_row, other_nag], [1, 2]) { true }
              end

              it('clears both nags with off') { sut.off }
            end

            context 'when a new session holds the removed name and rm clears' do
              before do
                stub(agents).rows { new_session }
                mock(nags).clear([nag_row, other_nag], [1, 2]) { true }
              end

              it('clears both nags with rm') { sut.rm([1, 2]) }
            end

            context 'when the old session still lives and nags are listed' do
              before do
                stub(agents).rows { old_session }
                mock(nags).call([other_nag]) { ['1  moss.pike'] }
                mock(Terminal).puts(['1  moss.pike'])
              end

              it('lists other nag') { sut.list }
            end

            context 'when the old session still lives and off clears' do
              before do
                stub(agents).rows { old_session }
                mock(nags).clear([other_nag], [1]) { true }
              end

              it('clears only the other nag with off') { sut.off }
            end

            context 'when the old session still lives and rm clears' do
              before do
                stub(agents).rows { old_session }
                mock(nags).clear([other_nag], [1]) { true }
              end

              it('clears only the other nag with rm') { sut.rm([1]) }
            end
          end

          describe '#rm' do
            context 'when numbers are given to nags' do
              let(:words) { %w[dom bay nags rm 1] }

              before { mock(nags).clear([nag_row], [1]) { true } }

              it('clears the numbered nags') { sut.rm([1]) }
            end

            context 'when a dude is removed and a nag number is given' do
              let(:words) { %w[nags rm 1] }

              before do
                stub(registry).removed { ['bay.reed'] }
                mock(nags).clear([other_nag], [1]) { true }
              end

              it('numbers the nags of the dudes that are not removed') do
                sut.rm([1])
              end
            end

            context 'when a nag number is not cleared' do
              let(:words) { %w[dom bay nags rm 9] }

              before { stub(nags).clear { false } }

              it('exits 1') { expect(exit_status { sut.rm([9]) }).to eq(1) }
            end

            context 'when numbers are given to loops' do
              let(:words) { %w[dom bay loops rm 1] }

              before { mock(loops).clear([loop_row], [1]) { true } }

              it('clears the numbered loops') { sut.rm([1]) }
            end

            context 'when a wrong word is given to loops' do
              let(:words) { %w[dom bay loops rm nope] }

              before { stub(loops).clear { false } }

              it('exits 1') { expect(exit_status { sut.rm(['nope']) }).to eq 1 }
            end
          end

          describe 'nags off and rm typed by a dude' do
            let(:caller_name) { 'bay.reed' }
            let(:moss) do
              'nag 2 belongs to moss.pike, only moss.pike or the human cuts it'
            end
            let(:bay) do
              'nag 1 belongs to bay.reed, only bay.reed or the human cuts it'
            end

            context 'when off is typed' do
              let(:words) { %w[nags off] }

              before { mock(nags).clear([nag_row, other_nag], [1]) { true } }

              it('clears only its own nag') { sut.off }
            end

            context 'when rm takes its own number' do
              let(:words) { %w[nags] }

              before { mock(nags).clear([nag_row, other_nag], [1]) { true } }

              it('clears it') { sut.rm([1]) }
            end

            context 'when rm takes the number of another dude' do
              let(:words) { %w[nags] }

              before { dont_allow(nags).clear }

              it('refuses') do
                expect { sut.rm([2]) }.to raise_error(Refusal, moss)
              end
            end

            context 'when off has no own nag' do
              let(:caller_name) { 'kite' }
              let(:words) { %w[nags off] }

              before { dont_allow(nags).clear }

              it('refuses the first nag') do
                expect { sut.off }.to raise_error(Refusal, bay)
              end
            end

            context 'when loops is off' do
              let(:words) { %w[loops off] }

              before do
                mock(loops).clear([loop_row, other_loop], [1, 2]) { true }
              end

              it('clears every loop') { sut.off }
            end
          end
        end
      end
    end
  end
end
