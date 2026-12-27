require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/compact'

describe Dude::Local::Recap::Compact do
  include RR::DSL

  let(:path) { '/dew/CLAUDE.local.md' }
  let(:block) { Object.new }
  let(:merges) { Object.new }
  let(:merge) { Object.new }
  let(:writers) { Object.new }
  let(:writer) { Object.new }
  let(:rileys) { Object.new }
  let(:riley) { Object.new }
  let(:wrote) { true }
  let(:row) { nil }
  let(:events) { [] }
  let(:roles) { { merge: merges, writer: writers, riley: rileys } }
  let(:short) { "The local at #{path} holds all state. Keep only this path." }
  let(:long) do
    "The local at #{path} holds all state. " \
      "Keep only the riley below and this path.\n- riley: blorp"
  end
  let(:summary) { described_class.new('x.jsonl', block, **roles).call }

  before do
    stub(block).path { path }
    stub(merges).new('x.jsonl') { merge }
    stub(merge).locked(path) { |&work| hold(&work) }
    stub(merge).mark { events << :mark }
    stub(writers).new(merge, block) { writer }
    stub(writer).call { write }
    stub(rileys).new(path) { riley }
    stub(riley).line { row }
    summary
  end

  def hold
    events << :lock
    yield
    events << :free
  end

  def write
    events << :write
    wrote
  end

  it 'writes and marks inside the lock' do
    expect(events).to eq(%i[lock write mark free])
  end

  it('says to keep only the path') { expect(summary).to eq(short) }

  context 'when the writer writes nothing' do
    let(:wrote) { false }

    it('marks nothing') { expect(events).to eq(%i[lock write free]) }
    it('still gives the summary') { expect(summary).to eq(short) }
  end

  context 'when the local has a riley line' do
    let(:row) { '- riley: blorp' }

    it('gives it word for word') { expect(summary).to eq(long) }
  end

  context 'when there is no local' do
    let(:path) { nil }

    it('gives nothing') { expect(summary).to be_nil }
    it('writes nothing') { expect(events).to be_empty }
  end
end
