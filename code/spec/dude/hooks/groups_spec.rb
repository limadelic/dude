require_relative '../../spec_helper'
require 'dude/hooks'

describe Dude::Hooks::Groups do
  let(:bin) { '/opt/tools/dude' }
  let(:sut) { described_class.new(bin) }
  let(:minion) { { 'type' => 'command', 'command' => "#{bin} minion" } }
  let(:recap) { { 'type' => 'command', 'command' => "#{bin} recap" } }
  let(:user) { { 'type' => 'command', 'command' => 'mine save' } }
  let(:old_bin) { { 'type' => 'command', 'command' => '/old/dude minion' } }
  let(:old_minion) { { 'type' => 'command', 'command' => 'dude minion dude' } }
  let(:minion_group) { { 'hooks' => [minion] } }
  let(:user_group) { { 'matcher' => 'Read', 'hooks' => [user] } }
  let(:null_group) { { 'matcher' => 'Read', 'hooks' => nil } }
  let(:old_group) do
    { 'matcher' => 'Bash|Edit|Write', 'hooks' => [old_minion] }
  end
  let(:placed) do
    {
      'hooks' => {
        'PreToolUse' => [minion_group],
        'PreCompact' => [{ 'hooks' => [recap] }],
        'SessionStart' => [{ 'matcher' => 'compact', 'hooks' => [recap] }]
      }
    }
  end

  describe '#place' do
    let(:pre_tool) { ->(data) { sut.place(data).dig('hooks', 'PreToolUse') } }
    let(:user_data) { { 'hooks' => { 'PreToolUse' => [user_group] } } }
    let(:bin_data) do
      { 'hooks' => { 'PreToolUse' => [{ 'hooks' => [old_bin] }] } }
    end
    let(:old_data) { { 'hooks' => { 'PreToolUse' => [old_group] } } }
    let(:null_data) { { 'hooks' => { 'PreToolUse' => [null_group] } } }

    it 'places the hooks in empty settings' do
      expect(sut.place({})).to eq(placed)
    end

    it 'keeps the user hooks and adds the minion beside them' do
      expect(pre_tool[user_data]).to eq([user_group, minion_group])
    end

    it 'adds no second copy when the hooks are there already' do
      expect(sut.place(placed)).to eq(placed)
    end

    it 'aims an old bin path at the new bin' do
      expect(pre_tool[bin_data]).to eq([minion_group])
    end

    it 'drops the old minion group' do
      expect(pre_tool[old_data]).to eq([minion_group])
    end

    it 'keeps a group with null hooks beside the minion' do
      expect(pre_tool[null_data]).to eq([null_group, minion_group])
    end

    it 'does not change its input' do
      expect { sut.place(bin_data) }.not_to change { bin_data.to_s }
    end
  end

  describe '#clear' do
    let(:user_only) do
      { 'hooks' => { 'PreToolUse' => [{ 'hooks' => [user] }] } }
    end
    let(:null_data) do
      { 'hooks' => { 'PreToolUse' => [null_group], 'PreCompact' => nil } }
    end
    let(:data) do
      {
        'hooks' => {
          'PreToolUse' => [{ 'hooks' => [minion, user] }],
          'PreCompact' => [{ 'hooks' => [recap] }],
          'SessionStart' => [{ 'matcher' => 'compact', 'hooks' => [recap] }]
        }
      }
    end

    it 'takes out only ours and keeps the user hooks' do
      expect(sut.clear(data)).to eq(user_only)
    end

    it 'keeps null groups as they are' do
      expect(sut.clear(null_data)).to eq(null_data)
    end

    it 'does not change its input' do
      expect { sut.clear(data) }.not_to change { data.to_s }
    end
  end
end
