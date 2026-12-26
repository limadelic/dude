require_relative '../../spec_helper'
require 'dude/settings/recorded_hooks'

describe Dude::Settings::RecordedHooks do
  shared_examples 'no change' do
    it('keeps the settings as they are') { expect(sut.strip(data)).to eq(data) }
  end

  let(:mine) { { 'event' => 'PreCompact', 'command' => '/x/dude recap' } }
  let(:recap_entry) { { 'type' => 'command', 'command' => '/x/dude recap' } }
  let(:theirs_entry) { { 'type' => 'command', 'command' => '~/mine.sh' } }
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

  context 'with a recorded line as the only hook' do
    let(:data) { { 'hooks' => { 'PreCompact' => [recap] } } }

    it 'takes out the hooks key when it gets empty' do
      expect(sut.strip(data)).to eq({})
    end
  end

  context 'with other keys before and after hooks' do
    let(:data) { { 'theme' => 'dark', 'hooks' => hooks, 'model' => 'opus' } }
    let(:list) do
      [['theme', 'dark'], ['hooks', { 'Stop' => [theirs] }], ['model', 'opus']]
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

  context 'with a recorded line that has a matcher and its group' do
    let(:lines) do
      [{ 'event' => 'PreCompact', 'matcher' => 'auto', 'command' => 'c' }]
    end
    let(:auto) do
      {
        'matcher' => 'auto',
        'hooks' => [{ 'type' => 'command', 'command' => 'c' }]
      }
    end
    let(:data) { { 'hooks' => { 'PreCompact' => [auto] } } }

    it 'takes out the line with its matcher and the empty event' do
      expect(sut.strip(data)).to eq({})
    end
  end

  context 'with a line of another matcher' do
    let(:plain_line) { { 'event' => 'PreCompact', 'command' => 'c' } }
    let(:lines) { [plain_line] }
    let(:manual) do
      {
        'matcher' => 'manual',
        'hooks' => [{ 'type' => 'command', 'command' => 'c' }]
      }
    end
    let(:data) { { 'hooks' => { 'PreCompact' => [manual] } } }

    it_behaves_like 'no change'
  end

  context 'with no recorded lines, a hook and a setting' do
    let(:lines) { [] }
    let(:data) { { 'hooks' => { 'PreCompact' => [recap] }, 'theme' => 'dark' } }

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

  context 'with a group that has no list of hooks' do
    let(:group) { { 'matcher' => 'Read', 'hooks' => nil } }
    let(:data) { { 'hooks' => { 'PreCompact' => [group] } } }

    it_behaves_like 'no change'
  end

  context 'with an entry that has a key dude did not write' do
    let(:entry) do
      { 'type' => 'command', 'command' => '/x/dude recap', 'timeout' => 5 }
    end
    let(:data) { { 'hooks' => { 'PreCompact' => [{ 'hooks' => [entry] }] } } }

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
