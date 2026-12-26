require_relative '../../spec_helper'
require 'json'
require 'tmpdir'
require_relative '../../../lib/dude/dudes/roster'
require_relative '../../../lib/dude/dudes/list'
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
    list = Dude::Dudes::List.new(agents, store, registry, jobs, **options)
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
