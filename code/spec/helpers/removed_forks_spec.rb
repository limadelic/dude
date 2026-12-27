require_relative '../spec_helper'
require_relative '../../lib/dude/transcript/dude_registry'
require_relative '../../lib/dude/helpers/move_target'
require_relative '../../lib/dude/dudes/lists/list'
require_relative '../../lib/dude/dudes/roster'
require_relative '../../lib/dude/helpers/caller_local'
require_relative '../../lib/dude/helpers/targets'
require_relative '../../lib/dude/dom/jobs/repair'

OAK_SILOS = {
  'oak' => {
    'id' => 'o1', 'type' => 'core', 'dom' => 'plum', 'removed' => true
  },
  'oak ⑂ fig' => { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' }
}

def registry_at(silos, doms = {})
  Dude::Transcript::DudeRegistry.new('roster.json').tap do |registry|
    registry.send(:assign, 'silos' => silos, 'doms' => doms)
  end
end

describe Dude::Transcript::DudeRegistry do
  let(:dom) { registry_at(OAK_SILOS).parentage.dom('oak ⑂ fig') }

  it('gives a kept fork its removed parent dom') { expect(dom).to eq('plum') }
end

describe Dude::Dudes::Roster do
  include RR::DSL

  let(:data) do
    {
      'silos' => {
        'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
        'oak ⑂ fig' => {
          'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig',
          'dom' => 'plum', 'removed' => true, 'home' => 'h1'
        }
      },
      'doms' => {}
    }
  end
  let(:store) { Object.new }
  let(:sut) { described_class.new('roster.json', store: store) }
  let(:row) { data.dig('silos', 'oak ⑂ fig') }
  let(:want) do
    {
      'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig',
      'dom' => 'fig', 'removed' => true, 'home' => 'h1'
    }
  end

  before do
    stub(store).read { data }
    mock(store).save(data)
    sut.move('silos', 'oak ⑂ fig', 'fig')
  end

  it('moves a removed fork, keeps its fields') { expect(row).to eq(want) }
end

describe Dude::Dudes::Lists::List do
  include RR::DSL

  let(:agents) { Object.new }
  let(:jobs) { Object.new }
  let(:store) { Object.new }
  let(:sut) { described_class.new(agents, store, registry, jobs, struck:) }
  let(:counts) { sut.counts }

  before do
    stub(jobs).call { [] }
    stub(store).load { [{ 'name' => 'plum' }] }
  end

  context 'with a removed fork between a kept fork and its parent' do
    let(:registry) do
      registry_at(
        'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
        'oak ⑂ mid' => {
          'id' => 'm1', 'parent' => 'oak', 'fork' => 'mid',
          'dom' => 'plum', 'removed' => true
        },
        'oak ⑂ mid ⑂ fig' => {
          'id' => 'f1', 'parent' => 'oak ⑂ mid', 'fork' => 'fig'
        }
      )
    end
    let(:struck) { true }
    let(:want) { { 'plum' => 3 } }

    before { stub(agents).rows { [] } }

    it('counts a fork under a removed fork') { expect(counts).to eq(want) }
  end

  context 'with a live kept fork under a removed parent' do
    let(:registry) { registry_at(OAK_SILOS) }
    let(:struck) { false }
    let(:live) do
      [{ 'name' => 'oak ⑂ fig', 'state' => 'idle', 'status' => 'stale' }]
    end
    let(:want) { { 'plum' => 2 } }

    before { stub(agents).rows { live } }

    it('counts a live fork under removed parent') { expect(counts).to eq(want) }
  end
end

describe Dude::Helpers::CallerLocal do
  include RR::DSL

  let(:session) { Object.new }
  let(:dom) { described_class.new(registry_at(OAK_SILOS)).dom }

  before do
    stub(Dude::Local::Session).current { session }
    stub(session).name { 'oak ⑂ fig' }
  end

  it('gives a kept fork its removed parent dom') { expect(dom).to eq('plum') }
end

describe Dude::Helpers::Targets do
  include RR::DSL

  let(:lookup) { Object.new }
  let(:registry) { registry_at(OAK_SILOS) }
  let(:sut) { described_class.new([], registry, lookup: lookup) }
  let(:row) { registry.roster['oak ⑂ fig'] }
  let(:target) { sut.send(:known, 'oak ⑂ fig', row) }
  let(:pair) { [target.id, target.dom] }

  before { stub(lookup).id { 'live1' } }

  it('gives id and dom of a kept fork') { expect(pair).to eq(%w[live1 plum]) }
end

describe Dude::Dom::Jobs::Repair do
  include RR::DSL

  let(:registry) { registry_at(OAK_SILOS, 'plum' => { 'path' => '/plum' }) }
  let(:reader) { Object.new }
  let(:files) { { 's1' => true, 's2' => false, 's3' => true } }
  let(:jobs) { described_class.new('plum', registry, 'label').send(:jobs) }
  let(:names) { jobs.map { |job| job[:name] } }
  let(:want) { ['oak ⑂ fig'] }

  def transcript(exists)
    Object.new.tap { |file| stub(file).exist? { exists } }
  end

  before do
    stub(Dude::Job::Reader).new { reader }
    stub(reader).call do
      [
        { name: 'oak ⑂ fig', sessionId: 's1' },
        { name: 'oak ⑂ fig', sessionId: 's2' },
        { name: 'ash', sessionId: 's3' }
      ]
    end
    stub(Dude::Dudes::Birth::TranscriptFile).new { |id| transcript(files[id]) }
  end

  it('lists a fork of a removed parent') { expect(names).to eq(want) }
end
