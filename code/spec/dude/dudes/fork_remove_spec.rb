require_relative '../../spec_helper'
require 'json'
require 'tmpdir'
require_relative '../../../lib/dude/dudes/roster'
require_relative '../../../lib/dude/dudes/lists/list'
require_relative '../../../lib/dude/dom/store'
require_relative '../../../lib/dude/transcript/dude_registry'

describe Dude::Dudes::Roster do
  include RR::DSL

  let(:locals) { Struct.new(:call).new(nil) }
  let(:agents) { Struct.new(:live) { def rows(*) = live }.new([]) }
  let(:jobs) { Struct.new(:call).new([]) }

  before { stub(Dude::Local::Locals).new { locals } }

  def removed_fork(dir)
    path = File.join(dir, 'roster.json')
    data = { 'silos' => { 'oak' => { 'id' => 'o1', 'type' => 'core' } } }
    File.write(path, JSON.generate(data.merge('doms' => {})))
    described_class.new(path).remove('silos', 'oak ⑂ fig', 'f1')
    path
  end

  def lists(path, **options)
    registry = Dude::Transcript::DudeRegistry.new(path)
    registry.load
    store = Dude::Dom::Store.new(registry)
    list = Dude::Dudes::Lists::List.new(
      agents, store, registry, jobs,
**options
    )
    list
  end

  it 'does not list a removed fork with no row in ls' do
    Dir.mktmpdir('forkrow') do |dir|
      path = removed_fork(dir)
      expect(lists(path).call).not_to include('oak ⑂ fig')
    end
  end

  it 'lists a removed fork with no row once, struck, in forks' do
    Dir.mktmpdir('forkrow') do |dir|
      path = removed_fork(dir)
      out = lists(path, struck: true).call(nil, forks: true)
      expect(out.scan('oak ⑂ fig').size).to eq(1)
      expect(out).to include("\e[9m")
    end
  end

  it 'writes the parent and the fork of a removed fork with no row' do
    Dir.mktmpdir('forkrow') do |dir|
      path = removed_fork(dir)
      row = JSON.load_file(path).dig('silos', 'oak ⑂ fig')
      expect(row).to eq(
        'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig', 'removed' => true
      )
    end
  end

  def dom_roster(dir, silos)
    path = File.join(dir, 'roster.json')
    doms = { 'plum' => {} }
    File.write(path, JSON.generate('silos' => silos, 'doms' => doms))
    path
  end

  it 'writes a removed fork with no row without a dom' do
    Dir.mktmpdir('forkrow') do |dir|
      oak = { 'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' } }
      path = dom_roster(dir, oak)
      described_class.new(path).remove('silos', 'oak ⑂ fig', 'f1')
      row = JSON.load_file(path).dig('silos', 'oak ⑂ fig')
      expect(row).to eq(
        'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig', 'removed' => true
      )
    end
  end

  it 'shows a removed fork with no row under its dom in dom forks' do
    Dir.mktmpdir('forkrow') do |dir|
      oak = { 'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' } }
      path = dom_roster(dir, oak)
      described_class.new(path).remove('silos', 'oak ⑂ fig', 'f1')
      out = lists(path, struck: true).call(nil, forks: true, dom: 'plum')
      expect(out).to include('oak ⑂ fig')
      expect(out).not_to include('no dom')
    end
  end

  it 'lists a dude whose dom is unknown under no dom, with the others' do
    Dir.mktmpdir('forkrow') do |dir|
      silos = {
        'finch' => { 'id' => 'f1', 'type' => 'solo', 'dom' => 'ghost' },
        'otter' => { 'id' => 'o1', 'type' => 'solo', 'dom' => 'plum' }
      }
      path = dom_roster(dir, silos)
      out = lists(path).call.gsub(/\e\[\d+m/, '')
      expect(out).to eq("plum\n  otter\n❔ no dom\n  finch")
    end
  end

  it 'restores a removed fork with no row as a fork row' do
    Dir.mktmpdir('forkrow') do |dir|
      path = removed_fork(dir)
      described_class.new(path).restore('silos', 'oak ⑂ fig')
      row = JSON.load_file(path).dig('silos', 'oak ⑂ fig')
      expect(row).to eq('id' => 'f1', 'parent' => 'oak', 'fork' => 'fig')
      out = lists(path, struck: true).call(nil, forks: true)
      expect(out).to include('oak ⑂ fig')
    end
  end

  it 'gives a restored fork the dom its parent gets after the remove' do
    Dir.mktmpdir('forkrow') do |dir|
      path = removed_fork(dir)
      data = JSON.load_file(path)
      data['silos']['oak']['dom'] = 'plum'
      data['doms']['plum'] = {}
      File.write(path, JSON.generate(data))
      described_class.new(path).restore('silos', 'oak ⑂ fig')
      roster = JSON.load_file(path)['silos']
      expect(Dude::Dudes::Parentage.new(roster).dom('oak ⑂ fig')).to eq('plum')
    end
  end

  it 'keeps the own dom of a removed fork over the dom of its parent' do
    Dir.mktmpdir('forkrow') do |dir|
      path = removed_fork(dir)
      data = JSON.load_file(path)
      data['silos']['oak']['dom'] = 'plum'
      data['silos']['oak ⑂ fig'] = {
        'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig', 'dom' => 'elm'
      }
      File.write(path, JSON.generate(data))
      roster = JSON.load_file(path)['silos']
      expect(Dude::Dudes::Parentage.new(roster).dom('oak ⑂ fig')).to eq('elm')
    end
  end

  it 'renames a removed fork with no row along with its parent' do
    Dir.mktmpdir('forkrow') do |dir|
      path = removed_fork(dir)
      registry = Dude::Transcript::DudeRegistry.new(path)
      registry.load
      stub(Dude::Loops::Agents).new { agents }
      oak = Struct.new(:name, :id, :dom).new('oak', 'o1', nil)
      names = Dude::Dudes::Moves::Rename::Family.new(
        'oak', 'elm', registry.retired.known_rows, agents.rows('--all')
      ).names
      expect(names).to eq('oak' => 'elm', 'oak ⑂ fig' => 'elm ⑂ fig')
    end
  end

  it 'writes a solo row for a removed name with no fork' do
    Dir.mktmpdir('forkrow') do |dir|
      path = File.join(dir, 'roster.json')
      File.write(path, JSON.generate('silos' => {}, 'doms' => {}))
      described_class.new(path).remove('silos', 'elm', 'e1')
      row = JSON.load_file(path).dig('silos', 'elm')
      expect(row).to eq('id' => 'e1', 'type' => 'solo', 'removed' => true)
    end
  end
end
