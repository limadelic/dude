require_relative '../spec_helper'
require_relative '../../lib/dude/transcript/dude_registry'
require_relative '../../lib/dude/helpers/target/move_target'
require_relative '../../lib/dude/dudes/lists/list'
require_relative '../../lib/dude/dudes/roster'
require_relative '../../lib/dude/helpers/caller_local'
require_relative '../../lib/dude/helpers/target/known_target'
require_relative '../../lib/dude/dom/jobs/owned'

OAK_SILOS = {
  'oak' => {
    'id' => 'o1', 'type' => 'core', 'dom' => 'plum', 'removed' => true
  },
  'oak ⑂ fig' => { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' }
}

describe Dude::Transcript::DudeRegistry do
  include RR::DSL

  let(:silos) { OAK_SILOS }
  let(:registry) do
    Dude::Transcript::DudeRegistry.new('roster.json', source:).tap(&:load)
  end
  let(:source) do
    Object.new.tap do |double|
      stub(double).read { { 'silos' => silos, 'doms' => {} } }
    end
  end
  let(:dom) { registry.parentage.dom('oak ⑂ fig') }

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
    let(:silos) do
      {
        'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
        'oak ⑂ mid' => {
          'id' => 'm1', 'parent' => 'oak', 'fork' => 'mid',
          'dom' => 'plum', 'removed' => true
        },
        'oak ⑂ mid ⑂ fig' => {
          'id' => 'f1', 'parent' => 'oak ⑂ mid', 'fork' => 'fig'
        }
      }
    end
    let(:registry) do
      Dude::Transcript::DudeRegistry.new('roster.json', source:).tap(&:load)
    end
    let(:source) do
      Object.new.tap do |double|
        stub(double).read { { 'silos' => silos, 'doms' => {} } }
      end
    end
    let(:struck) { true }
    let(:want) { { 'plum' => 3 } }

    before { stub(agents).rows { [] } }

    it('counts a fork under a removed fork') { expect(counts).to eq(want) }
  end

  context 'with a live kept fork under a removed parent' do
    let(:silos) { OAK_SILOS }
    let(:registry) do
      Dude::Transcript::DudeRegistry.new('roster.json', source:).tap(&:load)
    end
    let(:source) do
      Object.new.tap do |double|
        stub(double).read { { 'silos' => silos, 'doms' => {} } }
      end
    end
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

  let(:silos) { OAK_SILOS }
  let(:registry) do
    Dude::Transcript::DudeRegistry.new('roster.json', source:).tap(&:load)
  end
  let(:source) do
    Object.new.tap do |double|
      stub(double).read { { 'silos' => silos, 'doms' => {} } }
    end
  end
  let(:session) { Object.new }
  let(:dom) { described_class.new(registry).dom }

  before do
    stub(Dude::Local::Session).current { session }
    stub(session).name { 'oak ⑂ fig' }
  end

  it('gives a kept fork its removed parent dom') { expect(dom).to eq('plum') }
end

describe Dude::Helpers::Target::KnownTarget do
  include RR::DSL

  let(:silos) { OAK_SILOS }
  let(:registry) do
    Dude::Transcript::DudeRegistry.new('roster.json', source:).tap(&:load)
  end
  let(:source) do
    Object.new.tap do |double|
      stub(double).read { { 'silos' => silos, 'doms' => {} } }
    end
  end
  let(:lookup) { Object.new }
  let(:sut) { described_class.new(lookup, registry.parentage) }
  let(:target) { sut.of('oak ⑂ fig', registry.roster['oak ⑂ fig']) }
  let(:pair) { [target.id, target.dom] }

  before { stub(lookup).id { 'live1' } }

  it('gives id and dom of a kept fork') { expect(pair).to eq(%w[live1 plum]) }
end

describe Dude::Dom::Jobs::Owned do
  include RR::DSL

  let(:silos) { OAK_SILOS }
  let(:registry) do
    Dude::Transcript::DudeRegistry.new('roster.json', source:).tap(&:load)
  end
  let(:source) do
    Object.new.tap do |double|
      stub(double).read { { 'silos' => silos, 'doms' => {} } }
    end
  end
  let(:parentage) { registry.parentage }
  let(:reader) { Object.new }
  let(:files) { { 's1' => true, 's2' => false, 's3' => true } }
  let(:transcripts) do
    Object.new.tap { |double| stub(double).new { |id| transcript(files[id]) } }
  end
  let(:sut) { described_class.new('plum', parentage, reader, transcripts) }
  let(:names) { sut.call.map { |job| job[:name] } }
  let(:want) { ['oak ⑂ fig'] }

  def transcript(exists)
    Object.new.tap { |file| stub(file).exist? { exists } }
  end

  before do
    stub(reader).call do
      [
        { name: 'oak ⑂ fig', sessionId: 's1' },
        { name: 'oak ⑂ fig', sessionId: 's2' },
        { name: 'ash', sessionId: 's3' }
      ]
    end
  end

  it('lists a fork of a removed parent') { expect(names).to eq(want) }
end
