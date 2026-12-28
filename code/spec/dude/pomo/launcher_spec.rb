require_relative '../../spec_helper'
require 'dude/pomo/launcher'

describe Dude::Pomo::Launcher do
  include RR::DSL

  let(:calls) { [] }
  let(:reader) { Object.new }
  let(:writer) { Object.new }

  before do
    stub(Process).fork { 42 }
    mock(Process).detach(42)
    stub(IO).pipe { [reader, writer] }
    stub(writer).close { calls << :close }
    stub(reader).read { calls << :read }
  end

  it 'detaches the process it forks' do
    described_class.new.start { nil }
  end

  context 'when it starts' do
    before { described_class.new.start { nil } }

    it('closes its end before it waits') { expect(calls).to eq %i[close read] }
  end
end
