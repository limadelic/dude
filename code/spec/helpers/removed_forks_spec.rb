require_relative '../spec_helper'
require 'json'
require 'tmpdir'
require_relative '../../lib/dude/transcript/dude_registry'
require_relative '../../lib/dude/helpers/move_target'
require_relative '../../lib/dude/dudes/lists/list'
require_relative '../../lib/dude/dudes/roster'
require_relative '../../lib/dude/helpers/caller_local'
require_relative '../../lib/dude/helpers/targets'
require_relative '../../lib/dude/helpers/power/retire_command'
require_relative '../../lib/dude/dom/jobs/repair'

OAK_SILOS = {
  'oak' => {
    'id' => 'o1', 'type' => 'core', 'dom' => 'plum', 'removed' => true
  },
  'oak ⑂ fig' => { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' }
}

def registry_at(dir, silos, doms = {})
  path = File.join(dir, 'roster.json')
  File.write(path, JSON.generate('silos' => silos, 'doms' => doms))
  Dude::Transcript::DudeRegistry.new(path).tap(&:load)
end

describe Dude::Transcript::DudeRegistry do
  it 'gives a kept fork with no dom the dom of its removed parent' do
    Dir.mktmpdir('removedparent') do |dir|
      registry = registry_at(dir, OAK_SILOS)
      expect(registry.parentage.dom('oak ⑂ fig')).to eq('plum')
    end
  end
end

describe Dude::Dudes::Roster do
  include RR::DSL

  it 'moves a removed fork to the new dom and keeps its other fields' do
    Dir.mktmpdir('removedmv') do |dir|
      path = File.join(dir, 'roster.json')
      silos = {
        'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
        'oak ⑂ fig' => {
          'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig',
          'dom' => 'plum', 'removed' => true, 'home' => 'h1'
        }
      }
      File.write(path, JSON.generate('silos' => silos, 'doms' => {}))
      locals = Object.new
      stub(locals).call
      stub(Dude::Local::Locals).new { locals }
      Dude::Dudes::Roster.new(path).move('silos', 'oak ⑂ fig', 'fig')
      row = JSON.load_file(path).dig('silos', 'oak ⑂ fig')
      expect(row).to eq(
        'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig',
        'dom' => 'fig', 'removed' => true, 'home' => 'h1'
      )
    end
  end
end

describe Dude::Dudes::Lists::List do
  include RR::DSL

  it 'shows a kept fork in the dom of its removed fork parent' do
    Dir.mktmpdir('removedls') do |dir|
      path = File.join(dir, 'roster.json')
      silos = {
        'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
        'oak ⑂ mid' => {
          'id' => 'm1', 'parent' => 'oak', 'fork' => 'mid',
          'dom' => 'plum', 'removed' => true
        },
        'oak ⑂ mid ⑂ fig' => {
          'id' => 'f1', 'parent' => 'oak ⑂ mid', 'fork' => 'fig'
        }
      }
      File.write(path, JSON.generate('silos' => silos, 'doms' => {}))
      registry = Dude::Transcript::DudeRegistry.new(path).tap(&:load)
      agents = Object.new
      stub(agents).rows { [] }
      jobs = Object.new
      stub(jobs).call { [] }
      store = Object.new
      stub(store).load { [{ 'name' => 'plum' }] }
      list = described_class.new(agents, store, registry, jobs, struck: true)
      expect(list.counts).to eq('plum' => 3)
    end
  end

  it 'finds the dom of a live kept fork under its removed parent' do
    Dir.mktmpdir('removedlive') do |dir|
      registry = registry_at(dir, OAK_SILOS)
      agents = Object.new
      live = [{ 'name' => 'oak ⑂ fig', 'state' => 'idle', 'status' => 'stale' }]
      stub(agents).rows { live }
      jobs = Object.new
      stub(jobs).call { [] }
      store = Object.new
      stub(store).load { [{ 'name' => 'plum' }] }
      list = described_class.new(agents, store, registry, jobs, struck: false)
      list.counts
      expect(list.send(:parentage).dom('oak ⑂ fig')).to eq('plum')
    end
  end
end

describe Dude::Helpers::CallerLocal do
  include RR::DSL

  it 'gives a kept fork with no dom the dom of its removed parent' do
    Dir.mktmpdir('removedcaller') do |dir|
      registry = registry_at(dir, OAK_SILOS)
      stub(Dude::Local::Session).current do
        Struct.new(:name).new('oak ⑂ fig')
      end
      expect(described_class.new(registry).dom).to eq('plum')
    end
  end
end

describe Dude::Helpers::Targets do
  include RR::DSL

  it 'gives a kept fork with no dom the dom of its removed parent' do
    Dir.mktmpdir('removedtargets') do |dir|
      registry = registry_at(dir, OAK_SILOS)
      targets = described_class.new([], registry)
      lookup = Object.new
      stub(lookup).id { 'f1' }
      stub(targets).lookup { lookup }
      row = registry.roster['oak ⑂ fig']
      target = targets.send(:known, 'oak ⑂ fig', row)
      expect(target.dom).to eq('plum')
    end
  end
end

describe Dude::Helpers::Power::RetireCommand do
  include RR::DSL

  it 'starts a kept fork with no dom in the dom of its removed parent' do
    Dir.mktmpdir('removedretire') do |dir|
      registry = registry_at(dir, OAK_SILOS)
      stub(Dude::Dudes::Birth::StartFolder).of { |_, dom, _| dom }
      retire = described_class.new([], registry)
      launched = retire.send(
        :launch_targets, [['oak ⑂ fig', 'f1', nil]], registry
      )
      expect(launched.first.last).to eq('plum')
    end
  end
end

describe Dude::Dom::Jobs::Repair do
  include RR::DSL

  it 'repairs a kept fork with no dom under the dom of its removed parent' do
    Dir.mktmpdir('removedrepair') do |dir|
      doms = { 'plum' => { 'path' => dir } }
      registry = registry_at(dir, OAK_SILOS, doms)
      reader = Object.new
      stub(Dude::Job::Reader).new { reader }
      stub(reader).call { [{ name: 'oak ⑂ fig', sessionId: 's1' }] }
      file = Object.new
      stub(Dude::Dudes::Birth::TranscriptFile).new { file }
      stub(file).exist? { true }
      jobs = described_class.new('plum', registry, 'label').send(:jobs)
      expect(jobs.map { |job| job[:name] }).to eq(['oak ⑂ fig'])
    end
  end
end
