require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/creation'

describe Dude::Dudes::Birth::Creation do
  include RR::DSL

  let(:folder) { '/fixture/home' }
  let(:home_path) { "#{folder}/.claude/dudes/robin" }
  let(:id) { '1f23195b-1111-4222-8333-444455556666' }
  let(:row) { { 'id' => id, 'type' => 'solo', 'home' => home_path } }
  let(:registry) { Object.new }
  let(:agents) { Object.new }
  let(:parked) { Object.new }
  let(:home) { Object.new }
  let(:start) { Object.new }
  let(:writer) { Object.new }
  let(:waiter) { Object.new }
  let(:written) { true }
  let(:listed) { [] }
  let(:sut) { described_class.new('robin', nil, registry, nil) }

  before do
    stub(registry).roster { {} }
    stub(registry).removed { [] }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { listed.shift || [] }
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).read { {} }
    stub(File).exist?(home_path) { false }
    stub(Dude::Dudes::Home).new { home }
    stub(home).path { home_path }
    stub(home).make
    stub(Dude::Dudes::Birth::Start).new { start }
    stub(start).call { id }
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).add('silos', 'robin', row.merge('id' => nil))
    stub(Dude::Dudes::Birth::TranscriptWait).new(id) { waiter }
    stub(waiter).call { written }
  end

  it 'adds the row of a dude with no dom with its id, type and home' do
    mock(writer).add('silos', 'robin', row)
    expect { sut.call }.to output("made: robin\n").to_stdout
  end

  context 'when claude is gone while the undo stops the job' do
    let(:written) { false }
    let(:listed) { [[], [], [{ 'id' => 'job9', 'name' => 'robin' }]] }
    let(:missing) { Dude::Dudes::Claude::Missing }
    let(:said) { output("failed: no transcript for robin\n").to_stdout }
    let(:ended) { raise_error(SystemExit) { expect(_1.status).to eq(1) } }

    before do
      stub(writer).add('silos', 'robin', row)
      mock(writer).drop('silos', 'robin').ordered
      mock(home).discard.ordered
      mock(Dude::Dudes::Claude).run('stop', 'job9') { raise missing }.ordered
      mock(Dude::Dudes::Claude).run('rm', 'job9') { raise missing }.ordered
    end

    it('keeps the first error') { expect { sut.call }.to ended.and(said) }
  end

  context 'with a color' do
    let(:sut) { described_class.new('robin', nil, registry, 'orange') }
    let(:painter) { Object.new }

    before do
      stub(writer).add('silos', 'robin', row)
      stub(Dude::Dudes::Paint).new(id, 'orange') { painter }
      stub(painter).call { true }
    end

    it 'paints the solo orange' do
      mock(Dude::Dudes::Paint).new(id, 'orange') { painter }
      sut.call
    end
  end
end
