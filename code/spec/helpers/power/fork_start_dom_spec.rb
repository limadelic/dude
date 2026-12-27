require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/pending'

describe Dude::Helpers::Power::Pending do
  include RR::DSL

  let(:roster) do
    {
      'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
      'oak ⑂ fig' => { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' }
    }
  end
  let(:retired) { Object.new }
  let(:parentage) { Object.new }
  let(:selection) { Object.new }
  let(:sut) { described_class.new(['oak ⑂ fig'], retired, nil) }
  let(:started) { [['oak ⑂ fig', 'f1', '/fixture/plum']] }

  before do
    stub(retired).roster { roster }
    stub(retired).doms { { 'plum' => { 'path' => '/fixture/plum' } } }
    stub(retired).parentage { parentage }
    stub(parentage).dom('oak ⑂ fig') { 'plum' }
    stub(Dude::Helpers::Selection).new(['oak ⑂ fig'], retired) { selection }
    stub(selection).dude_names(every: true) { ['oak ⑂ fig'] }
  end

  it('starts a fork in its parent dom') { expect(sut.call).to eq(started) }
end
