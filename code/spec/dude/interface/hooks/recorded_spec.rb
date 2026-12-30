require_relative '../../../spec_helper'
require 'dude/interface/hooks/recorded'

module Dude
  module Interface
    describe Hooks::Recorded do
      shared_examples 'no change' do
        it('keeps the settings as they are') do
          expect(sut.strip(data)).to eq(data)
        end
      end

      let(:mine) { { 'event' => 'PreCompact', 'command' => '/x/dude recap' } }
      let(:recap_entry) do
        { 'type' => 'command', 'command' => '/x/dude recap' }
      end
      let(:theirs_entry) { { 'type' => 'command', 'command' => '~/mine.sh' } }
      let(:c_entry) { { 'type' => 'command', 'command' => 'c' } }
      let(:recap) { { 'hooks' => [recap_entry] } }
      let(:theirs) { { 'hooks' => [theirs_entry] } }
      let(:hooks) { { 'PreCompact' => [recap], 'Stop' => [theirs] } }
      let(:lines) { [mine] }
      let(:sut) { described_class.new(lines) }

      context 'with a recorded line and an event of only that line' do
        let(:data) { { 'hooks' => hooks } }
        let(:result) { { 'hooks' => { 'Stop' => [theirs] } } }

        it 'takes out the recorded line and its empty event' do
          expect(sut.strip(data)).to eq(result)
        end
      end

      context(
        'with a recorded line as the only hook and other keys around it'
      ) do
        let(:data) do
          {
            'theme' => 'dark',
            'hooks' => { 'PreCompact' => [recap] },
            'model' => 'opus'
          }
        end
        let(:kept) { { 'theme' => 'dark', 'model' => 'opus' } }

        it 'takes out the hooks key and keeps the other keys' do
          expect(sut.strip(data)).to eq(kept)
        end
      end

      context 'with other keys before and after hooks' do
        let(:data) do
          { 'theme' => 'dark', 'hooks' => hooks, 'model' => 'opus' }
        end
        let(:list) do
          [
            ['theme', 'dark'],
            ['hooks', { 'Stop' => [theirs] }],
            ['model', 'opus']
          ]
        end

        it 'keeps the other keys in order' do
          expect(sut.strip(data).to_a).to eq(list)
        end
      end

      context 'with a recorded and a kept entry in one group' do
        let(:both) { { 'hooks' => [recap_entry, theirs_entry] } }
        let(:data) { { 'hooks' => { 'PreCompact' => [both] } } }
        let(:result) { { 'hooks' => { 'PreCompact' => [theirs] } } }

        it 'keeps the other entries of the group' do
          expect(sut.strip(data)).to eq(result)
        end
      end

      context 'with a recorded line that has a matcher' do
        let(:lines) do
          [{ 'event' => 'PreCompact', 'matcher' => 'auto', 'command' => 'c' }]
        end
        let(:group) { { 'matcher' => 'auto', 'hooks' => [c_entry] } }
        let(:data) { { 'hooks' => { 'PreCompact' => [group] } } }

        context 'with a group that has the same matcher' do
          it 'takes out the line with its matcher and the empty event' do
            expect(sut.strip(data)).to eq({})
          end
        end

        context 'with a group that has another matcher' do
          let(:group) { { 'matcher' => 'manual', 'hooks' => [c_entry] } }

          it_behaves_like 'no change'
        end

        context 'with a group that has no matcher' do
          let(:group) { { 'hooks' => [c_entry] } }

          it_behaves_like 'no change'
        end
      end

      context(
        'with a recorded line that has no matcher and a group that has one'
      ) do
        let(:plain_line) { { 'event' => 'PreCompact', 'command' => 'c' } }
        let(:lines) { [plain_line] }
        let(:manual) do
          {
            'matcher' => 'manual',
            'hooks' => [c_entry]
          }
        end
        let(:data) { { 'hooks' => { 'PreCompact' => [manual] } } }

        it_behaves_like 'no change'
      end

      context 'with a recorded line of another event' do
        let(:data) { { 'hooks' => { 'Stop' => [recap] } } }

        it_behaves_like 'no change'
      end

      context 'with no recorded lines, a hook and a setting' do
        let(:lines) { [] }
        let(:data) do
          { 'hooks' => { 'PreCompact' => [recap] }, 'theme' => 'dark' }
        end

        it_behaves_like 'no change'
      end

      context 'with an event that was empty before' do
        let(:data) { { 'hooks' => { 'Stop' => [] } } }

        it_behaves_like 'no change'
      end

      context 'with an empty hooks key' do
        let(:data) { { 'hooks' => {}, 'theme' => 'dark' } }

        it_behaves_like 'no change'
      end

      context 'with hooks that are not a Hash' do
        let(:data) { { 'hooks' => 'none' } }

        it_behaves_like 'no change'
      end

      context 'with settings and no hooks key' do
        let(:data) { { 'theme' => 'dark' } }

        it_behaves_like 'no change'
      end

      context 'with a null event' do
        let(:data) { { 'hooks' => { 'PreCompact' => nil } } }

        it_behaves_like 'no change'
      end

      context 'with an event that is not a list' do
        let(:data) { { 'hooks' => { 'PreCompact' => 'none' } } }

        it_behaves_like 'no change'
      end

      context 'with a group that has no list of hooks' do
        let(:group) { { 'matcher' => 'Read', 'hooks' => nil } }
        let(:data) { { 'hooks' => { 'PreCompact' => [group] } } }

        it_behaves_like 'no change'
      end

      context 'with an entry that has a key dude did not write' do
        let(:entry) { recap_entry.merge('timeout' => 5) }
        let(:data) do
          { 'hooks' => { 'PreCompact' => [{ 'hooks' => [entry] }] } }
        end

        it_behaves_like 'no change'
      end

      context 'with a group that has a key dude did not write' do
        let(:group) { { 'name' => 'mine', 'hooks' => [recap_entry] } }
        let(:data) { { 'hooks' => { 'PreCompact' => [group] } } }

        it_behaves_like 'no change'
      end

      context 'with an old minion line and no record' do
        let(:lines) { [] }
        let(:old_entry) do
          { 'type' => 'command', 'command' => '/x/bin/dude minion dude' }
        end
        let(:old_group) do
          { 'matcher' => 'Bash|Edit|Write', 'hooks' => [old_entry] }
        end

        context 'with the old minion line' do
          let(:data) { { 'hooks' => { 'PreToolUse' => [old_group] } } }

          it 'takes out the old minion line' do
            expect(sut.strip(data)).to eq({})
          end
        end

        context 'with the old minion line of another matcher' do
          let(:read_group) { { 'matcher' => 'Read', 'hooks' => [old_entry] } }
          let(:data) { { 'hooks' => { 'PreToolUse' => [read_group] } } }

          it_behaves_like 'no change'
        end

        context 'with the old minion line under a matcher of two tools' do
          let(:pair) { { 'matcher' => 'Bash|Edit', 'hooks' => [old_entry] } }
          let(:data) { { 'hooks' => { 'PreToolUse' => [pair] } } }

          it_behaves_like 'no change'
        end

        context 'with the old minion line of another event' do
          let(:data) { { 'hooks' => { 'Stop' => [old_group] } } }

          it_behaves_like 'no change'
        end

        context 'with a line that is not the old minion' do
          let(:other_entry) do
            { 'type' => 'command', 'command' => '/x/bin/dude minion other' }
          end
          let(:other_group) do
            { 'matcher' => 'Bash|Edit|Write', 'hooks' => [other_entry] }
          end
          let(:data) { { 'hooks' => { 'PreToolUse' => [other_group] } } }

          it_behaves_like 'no change'
        end
      end
    end
  end
end
