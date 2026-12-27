require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/move'

describe Dude::Dudes::Moves::Relocate::Move do
  include RR::DSL

  let(:old) { '/fig/.claude/silos/otter' }
  let(:new) { '/plum/.claude/dudes/otter' }
  let(:homes) { { old => new } }
  let(:group) { ['otter', 'otter ⑂ dew'] }
  let(:names) { group.to_h { [_1, _1] } }
  let(:rows) do
    {
      'otter' => { 'id' => 'one', 'home' => old },
      'otter ⑂ dew' => { 'id' => 'two', 'home' => old, 'parent' => 'otter' }
    }
  end
  let(:doms) { { 'plum' => { 'path' => '/plum' } } }
  let(:registry) { Object.new }
  let(:merge_class) { Object.new }
  let(:merge) { Object.new }
  let(:rename_class) { Object.new }
  let(:renamer) { Object.new }
  let(:parked) { Object.new }
  let(:roster) { Object.new }
  let(:move) do
    described_class.new(
      'otter', 'plum', registry,
      merge: merge_class, parked:, roster:, rename: rename_class
    )
  end

  def rename_call(id, name)
    mock(rename_class).new(id, name, homes, {}, lines: false) { renamer }
  end

  before do
    stub(registry).roster { rows }
    stub(registry).doms { doms }
    stub(merge_class).new { merge }
    stub(merge).call
    stub(rename_class).new { renamer }
    stub(renamer).call
    stub(parked).rename
    stub(roster).rehome
  end

  context 'a live dude with a home outside its dom' do
    before { mock(merge_class).new(old, new) { merge } }
    before { mock(merge).call }

    it('merges the old home into the new one') { move.call }
  end

  context 'a live dude with a home outside its dom, parked rows' do
    before { mock(parked).rename(names, homes, {}) }

    it('points the parked rows of the group to the new home') { move.call }
  end

  context 'a live dude with a home outside its dom, roster' do
    before { mock(roster).rehome('silos', group, new) }

    it('rehomes the group in the roster') { move.call }
  end

  context 'a live dude with a home outside its dom, sessions' do
    before do
      rename_call('one', 'otter')
      rename_call('two', 'otter ⑂ dew')
      mock(renamer).call.twice
    end

    it('renames each session of the group without its lines') { move.call }
  end

  context 'a fork row with no id' do
    let(:rows) do
      super().merge('otter ⑂ fog' => { 'home' => old, 'parent' => 'otter' })
    end

    before { rename_call(nil, 'otter ⑂ fog') }

    it('renames the fork with no id') { move.call }
  end

  context 'the merge raises' do
    before do
      mock(merge).call { raise Errno::EACCES }
      dont_allow(parked).rename
      dont_allow(roster).rehome
    end

    it('leaves the parked rows and the roster as they were') do
      expect { move.call }.to raise_error(Errno::EACCES)
    end
  end

  context 'a name missing from the roster' do
    let(:rows) { {} }

    before { dont_allow(merge_class).new }

    it('does not move a dude with no row') { move.call }
  end

  context 'a fork row' do
    let(:rows) do
      { 'otter' => { 'id' => 'one', 'home' => old, 'fork' => 'dew' } }
    end

    before { dont_allow(merge_class).new }

    it('does not move a fork') { move.call }
  end

  context 'a home already in its dom' do
    let(:old) { '/plum/.claude/silos/otter' }

    before { dont_allow(merge_class).new }

    it('does not move a dude that is home') { move.call }
  end

  context 'a home shared with a dude outside the group' do
    let(:rows) { super().merge('fig' => { 'id' => 'three', 'home' => old }) }

    before { dont_allow(merge_class).new }

    it('does not move a home that another dude keeps') { move.call }
  end
end
