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
    let(:star_old) { { 'matcher' => '*', 'hooks' => [old_bin] } }
    let(:star_new) { { 'matcher' => '*', 'hooks' => [minion] } }
    let(:star_data) { { 'hooks' => { 'PreToolUse' => [star_old] } } }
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

    it 'aims an old bin path under a star at the new bin' do
      expect(pre_tool[star_data]).to eq([star_new])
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

  describe '#place on a recap that is there already' do
    let(:old) { { 'type' => 'command', 'command' => 'dude recap' } }
    let(:slow) { old.merge('timeout' => 300) }
    let(:wide) { { 'matcher' => 'startup|resume|compact' } }
    let(:wide_old) { wide.merge('hooks' => [old]) }
    let(:wide_new) { wide.merge('hooks' => [recap]) }
    let(:exact) { { 'matcher' => 'compact', 'hooks' => [old] } }
    let(:shared) { { 'matcher' => 'compact', 'hooks' => [user, old] } }
    let(:rest) { { 'matcher' => 'compact', 'hooks' => [user] } }
    let(:startup) { { 'matcher' => 'startup', 'hooks' => [old] } }
    let(:fresh) { { 'matcher' => 'compact', 'hooks' => [recap] } }
    let(:auto) { { 'matcher' => 'auto|manual', 'hooks' => [slow] } }
    let(:slow_new) { [{ 'hooks' => [recap.merge('timeout' => 300)] }] }
    let(:once) { sut.place('hooks' => { 'SessionStart' => [wide_old, exact] }) }

    def place(event, list)
      sut.place('hooks' => { event => list })['hooks'][event]
    end

    def start(*list) = place('SessionStart', list)

    def compact(*list) = place('PreCompact', list)

    it('aims an old line') { expect(start(wide_old)).to eq([wide_new]) }

    it 'keeps the first line of a pair' do
      expect(start(wide_old, exact)).to eq([wide_new])
    end

    it 'keeps the line of the user' do
      expect(start(wide_old, shared)).to eq([wide_new, rest])
    end

    it 'keeps a line that does not cover the event' do
      expect(start(startup)).to eq([startup, fresh])
    end

    it('changes nothing again') { expect(sut.place(once)).to eq(once) }

    it 'keeps the timeout of a pair' do
      expect(compact(auto, { 'hooks' => [old] })).to eq(slow_new)
    end

    it('keeps the timeout') { expect(compact(auto)).to eq(slow_new) }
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

  describe '#clear under any matcher' do
    def start(matcher, *lines)
      clear('SessionStart', 'matcher' => matcher, 'hooks' => lines)
    end

    def tool(matcher, *lines)
      clear('PreToolUse', 'matcher' => matcher, 'hooks' => lines)
    end

    def clear(event, group)
      sut.clear('hooks' => { event => [group] }).dig('hooks', event)
    end

    def wide(*lines)
      { 'matcher' => 'startup|resume|compact', 'hooks' => lines }
    end

    it 'takes out a recap under a wider matcher' do
      expect(start('startup|resume|compact', recap)).to be_nil
    end

    it 'takes out a recap under a matcher with no compact' do
      expect(start('startup', recap)).to be_nil
    end

    it('takes out a star minion') { expect(tool('*', minion)).to be_nil }

    it('takes out a Bash minion') { expect(tool('Bash', old_bin)).to be_nil }

    it 'keeps the line of the user in the group' do
      expect(tool('*', minion, user).first['hooks']).to eq([user])
    end

    it 'keeps the line of the user under a wide matcher' do
      expect(clear('SessionStart', wide(recap, user))).to eq([wide(user)])
    end

    it 'keeps a wide matcher with only the line of the user' do
      expect(clear('SessionStart', wide(user))).to eq([wide(user)])
    end
  end
end
