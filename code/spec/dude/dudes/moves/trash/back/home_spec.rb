require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/dudes/moves/trash/back'
require_relative '../../../../../../lib/dude/dudes/moves/trash/fork/notes'
require_relative '../../../../../../lib/dude/dudes/home'
require_relative '../../../../../../lib/dude/claude/transcript/record'
require_relative '../../../../../examples/back_stubs'

module Dude
  module Dudes
    module Moves
      describe Trash::Back do
        include_context 'with a dude in the trash'

        describe '#call' do
          context 'when the home was moved and its place is taken' do
            let(:to) { '/p/.claude/dudes/otter1' }
            let(:moved) { named.merge('home' => to) }

            before do
              stub(Files).exist?('/tmp/d/rm/o1/home') { true }
              stub(Files).exist?(home) { true }
              stub(check).call { true }
              stub(Aside).free_name('otter', registry, [], kit, home) do
                'otter1'
              end
              stub(Files).mkdir_p('/p/.claude/dudes')
              mock(Files).mv('/tmp/d/rm/o1/home', to)
              mock(roster).add('dudes', 'otter1', moved)
            end

            it('moves the home to the numbered place') { sut.call }
          end

          context 'when the name is free and its folder is there' do
            before do
              stub(Files).exist?('/tmp/d/rm/o1/home') { true }
              stub(Files).exist?(home) { true }
              stub(Files).entries(home) { ['CLAUDE.md'] }
              stub(Aside).free_name('otter', registry, [], kit, home) do
                'otter1'
              end
              stub(Files).mkdir_p('/p/.claude/dudes')
              mock(Files).mv('/tmp/d/rm/o1/home', '/p/.claude/dudes/otter1')
              mock(roster).add('dudes', 'otter1', named.merge('home' => to))
            end

            let(:to) { '/p/.claude/dudes/otter1' }

            it('moves the home to a free number') { sut.call }
          end

          context 'when a number is a folder with no row' do
            let(:two) { named.merge('home' => '/p/.claude/dudes/otter2') }

            before do
              stub(Files).exist?('/tmp/d/rm/o1/home') { true }
              stub(Files).exist?(home) { true }
              stub(Files).exist?('/p/.claude/dudes/otter1') { true }
              stub(Files).exist?('/p/.claude/dudes/otter2') { false }
              stub(check).call { true }
              stub(kit).taken? { false }
              stub(registry).removed_rows { {} }
              stub(Files).mkdir_p('/p/.claude/dudes')
              mock(Files).mv('/tmp/d/rm/o1/home', '/p/.claude/dudes/otter2')
              mock(roster).add('dudes', 'otter2', two)
            end

            it('moves the home to the number with no folder') { sut.call }
          end

          context 'when the folder holds only a fork local' do
            before do
              stub(Files).exist?('/tmp/d/rm/o1/home') { true }
              stub(Files).exist?(home) { true }
              stub(Files).entries(home) { ['CLAUDE.local.kit.md'] }
              stub(Files).mkdir_p('/p/.claude/dudes')
              stub(Files).mv('/tmp/d/rm/o1/home', home)
              mock(roster).add('dudes', 'otter', came)
            end

            it('adds otter to the roster') { sut.call }
          end
        end
      end
    end
  end
end
