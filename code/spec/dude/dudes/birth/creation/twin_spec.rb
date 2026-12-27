require_relative '../../../../spec_helper'
require 'tmpdir'
require_relative '../../../../../lib/dude/dudes/birth/creation'
require_relative '../../../../../lib/dude/dudes/roster'

describe Dude::Dudes::Birth::Creation do
  include RR::DSL

  let(:dir) { Dir.mktmpdir }
  let(:path) { File.join(dir, 'roster.json') }
  let(:dom) { { 'name' => 'fig', 'path' => dir } }
  let(:id) { '1f23195b-1111-4222-8333-444455556666' }
  let(:agents) { Object.new }
  let(:start) { Object.new }
  let(:waiter) { Object.new }
  let(:parked) { Object.new }
  let(:session) { Object.new }

  def registry = Dude::Transcript::DudeRegistry.new(path).tap(&:load)

  def create(name) = described_class.new(name, dom, registry, nil).call

  def claude_md(name)
    File.join(Dude::Dudes::Home.new(dir, 'fig', name).path, 'CLAUDE.md')
  end

  before do
    @saved = Dude::Transcript::DudeRegistry.instance_variable_get(:@path)
    Dude::Transcript::DudeRegistry.path = path
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { [] }
    stub(Dude::Dudes::Birth::Start).new(anything, anything, anything) { start }
    stub(start).call { id }
    stub(Dude::Dudes::Claude).run
    stub(Dude::Dudes::Birth::TranscriptWait).new(id) { waiter }
    stub(waiter).call { true }
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).read { {} }
    stub(parked).rename
    stub(Dude::Dudes::Moves::SessionRename)
      .new(anything, anything, anything, anything) { session }
    stub(session).call
    stub(Dude::Dom::Jobs::Move).new(anything, anything) do
      Object.new.tap { |m| stub(m).call }
    end
    stub(Dude::Dom::Jobs::Sort).new(anything) do
      Object.new.tap { |s| stub(s).call }
    end
  end

  after { Dude::Transcript::DudeRegistry.instance_variable_set(:@path, @saved) }

  it 'sets the removed otter aside and makes OTTER with one row' do
    expect { create('otter') }.to output("made: otter\n").to_stdout
    Dude::Dudes::Roster.new(path).remove('silos', 'otter', id)

    expect { create('OTTER') }.to output(/made: OTTER\n\z/).to_stdout

    fresh = registry
    expect(fresh.roster.keys).to eq(['OTTER'])
    expect(fresh.removed).to eq(['otter1'])
    expect(File.exist?(claude_md('OTTER'))).to be(true)
    expect(File.exist?(claude_md('otter1'))).to be(true)
  end
end
