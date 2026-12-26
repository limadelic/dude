require_relative '../../spec_helper'
require 'json'
require 'tmpdir'
require_relative '../../../lib/dude/dudes/list'
require_relative '../../../lib/dude/dom/store'
require_relative '../../../lib/dude/transcript/dude_registry'

describe Dude::Dudes::List do
  let(:live) do
    [{ 'name' => 'otter', 'sessionId' => 'own-id', 'state' => 'idle' }]
  end
  let(:agents) { Struct.new(:live) { def rows(*) = live }.new(live) }
  let(:jobs) { Struct.new(:call).new([]) }
  let(:otter) { { 'id' => 'own-id', 'type' => 'solo', 'removed' => true } }
  let(:silos) { { 'otter' => otter } }
  let(:doms) { {} }

  def list_for(dir, silos, doms)
    path = File.join(dir, 'roster.json')
    File.write(path, JSON.generate('silos' => silos, 'doms' => doms))
    registry = Dude::Transcript::DudeRegistry.new(path)
    store = Dude::Dom::Store.new(registry)
    described_class.new(agents, store, registry, jobs).call
  end

  context 'with no doms' do
    it 'prints a removed dude that is live once, struck' do
      Dir.mktmpdir('listreal') do |dir|
        out = list_for(dir, silos, doms)
        expect(out.scan('otter').size).to eq(1)
        expect(out).to include("\e[9motter\e[0m")
      end
    end
  end

  context 'with a dom' do
    let(:doms) { { 'alpha' => { 'label' => '🐶 alpha', 'path' => '~/alpha' } } }
    let(:otter) { super().merge('dom' => 'alpha') }
    let(:silos) do
      super().merge('alpha.one' => { 'dom' => 'alpha', 'type' => 'core' })
    end

    it 'prints a removed dude that is live once, struck' do
      Dir.mktmpdir('listreal') do |dir|
        out = list_for(dir, silos, doms)
        expect(out.scan('otter').size).to eq(1)
        expect(out).to include("\e[9motter\e[0m")
      end
    end
  end
end
