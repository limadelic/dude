require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dom/jobs/repair'

describe Dude::Dom::Jobs::Repair do
  include RR::DSL

  let(:sut) { described_class.new('zoo', registry, 'zoo🦁') }
  let(:roster) do
    {
      'oak' => { 'id' => 'o1', 'dom' => 'zoo' },
      'oak ⑂ fig' => { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' }
    }
  end
  let(:registry) do
    Struct.new(:roster, :doms) do
      def parentage = Dude::Dudes::Parentage.new(roster)
    end.new(roster, { 'zoo' => { 'path' => '/z' } })
  end
  let(:place) { Object.new }
  let(:reader) { Object.new }
  let(:file) { Object.new }
  let(:mover) { Object.new }
  let(:jobs) do
    [{ name: 'oak ⑂ fig', sessionId: 's1', cwd: '/home', dir: '/jobs/j1' }]
  end
  let(:moved) { [] }

  before do
    stub(Dude::Dom::Jobs::Place).new('zoo🦁', '/z') { place }
    stub(place).of { '/z' }
    stub(Dude::Job::Reader).new { reader }
    stub(reader).call { jobs }
    stub(Dude::Dudes::Birth::TranscriptFile).new('s1') { file }
    stub(file).exist? { true }
    stub(Dude::Dom::Jobs::Move).new { |_, name| moved << name && mover }
    stub(mover).call
  end

  it 'moves a live fork with no dom of its own with its parent dom' do
    sut.call
    expect(moved).to eq(['oak ⑂ fig'])
  end
end
