require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/pending'
require_relative '../../../lib/dude/dudes/parentage'

describe Dude::Helpers::Power::Pending do
  include RR::DSL

  let(:roster) do
    {
      'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
      'oak ⑂ fig' => { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' }
    }
  end
  let(:retired) { Object.new }
  let(:selection) { Object.new }
  let(:sut) { described_class.new(['oak ⑂ fig'], retired, nil) }

  before do
    stub(retired).roster { roster }
    stub(retired).doms { { 'plum' => { 'path' => '/fixture/plum' } } }
    stub(retired).parentage { Dude::Dudes::Parentage.new(roster) }
    stub(Dude::Helpers::Selection).new(['oak ⑂ fig'], retired) { selection }
    stub(selection).dude_names(every: true) { ['oak ⑂ fig'] }
  end

  it 'starts a fork with no dom in the dom of its parent' do
    expect(sut.call).to eq([['oak ⑂ fig', 'f1', '/fixture/plum']])
  end

  context 'when the parent is removed' do
    let(:roster) do
      {
        'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum', 'removed' => true },
        'oak ⑂ fig' => { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' }
      }
    end

    it 'starts a fork with no dom in the dom of its removed parent' do
      expect(sut.call).to eq([['oak ⑂ fig', 'f1', '/fixture/plum']])
    end
  end
end
