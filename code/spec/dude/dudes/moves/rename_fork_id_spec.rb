require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/rename'
require_relative '../../../../lib/dude/helpers/move_target'

describe Dude::Dudes::Moves::Rename do
  include RR::DSL

  let(:sut) { described_class.new(dudes, 'wren', registry) }
  let(:dudes) { [Dude::Helpers::MoveTarget.new('otter', 'o1', 'fig')] }
  let(:registry) { Object.new }
  let(:retired) { Object.new }
  let(:rows) do
    {
      'otter' => { 'id' => 'o1', 'dom' => 'fig' },
      'otter ⑂ fix' => { 'dom' => 'fig', 'parent' => 'otter', 'fork' => 'fix' }
    }
  end
  let(:live) { [{ 'name' => 'otter ⑂ fix', 'pid' => 9, 'sessionId' => 'x9' }] }

  before do
    stub(registry).roster { rows }
    stub(registry).removed { [] }
    stub(registry).retired { retired }
    stub(retired).known_rows { rows }
    stub(Dude::Loops::Agents).new { Object.new.tap { stub(_1).rows { live } } }
    stub(Dude::Dudes::Sleep::Parked).new do
      Object.new.tap do
        stub(_1).rename
        stub(_1).read { {} }
      end
    end
    stub(Dude::Dudes::Roster).new { Object.new.tap { stub(_1).rename } }
    stub(Dude::Dudes::Moves::SessionRename).new { Object.new.tap { stub(_1).call } }
    stub(Dude::Dudes::Moves::HomeRename).new { nil }
    stub(Dude::Dudes::Birth::NameTaken).new { Object.new.tap { stub(_1).call { false } } }
  end

  it 'renames the live session of a fork with no roster id' do
    mock(Dude::Dudes::Moves::SessionRename).new('x9', 'wren ⑂ fix', {}, {}) do
      Object.new.tap { stub(_1).call }
    end
    sut.call
  end

  context 'when a fork got a new session by /clear' do
    let(:rows) do
      {
        'otter' => { 'id' => 'o1', 'dom' => 'fig' },
        'otter ⑂ fix' => {
          'id' => 'x1', 'dom' => 'fig', 'parent' => 'otter', 'fork' => 'fix'
        }
      }
    end

    it 'renames the live session, not the old roster id' do
      mock(Dude::Dudes::Moves::SessionRename).new('x9', 'wren ⑂ fix', {}, {}) do
        Object.new.tap { stub(_1).call }
      end
      sut.call
    end
  end
end
