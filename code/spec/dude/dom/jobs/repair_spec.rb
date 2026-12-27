require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dom/jobs/repair'

describe Dude::Dom::Jobs::Repair do
  include RR::DSL

  let(:sut) { described_class.new('zoo', registry, 'zoo🦁') }
  let(:registry) { Object.new }
  let(:owner) { Object.new }
  let(:place) { Object.new }
  let(:reader) { Object.new }
  let(:file) { Object.new }
  let(:mover) { Object.new }
  let(:jobs) { [job('/jobs/j1')] }
  let(:moves) { [] }
  let(:move) { moves.first.to_h }
  let(:ids) { moves.map { _1[:job] } }

  def job(dir, cwd: '/home')
    { name: 'oak ⑂ fig', sessionId: 's1', cwd:, dir: }
  end

  before do
    stub(registry).doms { { 'zoo' => { 'path' => '/z' } } }
    stub(registry).parentage { owner }
    stub(owner).dom('oak ⑂ fig') { 'zoo' }
    stub(Dude::Dom::Jobs::Place).new('zoo🦁', '/z') { place }
    stub(place).of { nil }
    stub(place).of('/home') { '/z' }
    stub(Dude::Job::Reader).new { reader }
    stub(reader).call { jobs }
    stub(Dude::Dudes::Birth::TranscriptFile).new('s1') { file }
    stub(file).exist? { true }
    stub(Dude::Dom::Jobs::Move).new do |dom, name, place:, job:|
      moves << { dom:, name:, place:, job: } && mover
    end
    stub(mover).call
    sut.call
  end

  it('moves the fork by its name') { expect(move[:name]).to eq('oak ⑂ fig') }
  it('moves into the dom of the dude') { expect(move[:dom]).to eq('zoo') }
  it('moves with the place of the job') { expect(move[:place]).to eq('/z') }
  it('moves with the id of the job folder') { expect(move[:job]).to eq('j1') }

  context 'a job outside the dom' do
    let(:jobs) { [job('/jobs/j1', cwd: '/elsewhere')] }

    it('skips the job') { expect(moves).to eq([]) }
  end

  context 'two jobs' do
    let(:jobs) { [job('/jobs/j1'), job('/jobs/j2')] }

    it('repairs every job in order') { expect(ids).to eq(%w[j1 j2]) }
  end
end
