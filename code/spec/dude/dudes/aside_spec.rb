require_relative '../../spec_helper'
require 'tmpdir'
require_relative '../../../lib/dude/dudes/aside'

describe Dude::Dudes::Aside do
  include RR::DSL

  let(:registry) { Object.new }
  let(:agents) { Object.new }
  let(:writer) { Object.new }
  let(:rename) { Object.new }
  let(:sut) { described_class.new('dude', registry) }

  before do
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { [] }
    stub(registry).removed_rows { {} }
  end

  describe '#call' do
    let(:taken) { Object.new }

    before do
      stub(Dude::Dudes::NameTaken).new('dude1', registry, []) { taken }
      stub(taken).call { false }
      stub(Dude::Dudes::Rename).new(anything, 'dude1', registry) { rename }
      stub(rename).call
      stub(Dude::Dudes::Roster).new { writer }
    end

    it 'renames the dude to the first free number and marks its old name' do
      mock(rename).call
      mock(writer).mark_was('dude1', 'dude')
      expect(sut.call).to eq('dude1')
    end

    it 'skips a number that is taken' do
      taken1 = Object.new
      stub(Dude::Dudes::NameTaken).new('dude1', registry, []) { taken1 }
      stub(taken1).call { true }
      stub(Dude::Dudes::NameTaken).new('dude2', registry, []) { taken }
      stub(Dude::Dudes::Rename).new(anything, 'dude2', registry) { rename }
      mock(writer).mark_was('dude2', 'dude')
      expect(sut.call).to eq('dude2')
    end

    it 'counts up from the name with its number cut off' do
      numbered = described_class.new('dude1', registry)
      taken1 = Object.new
      stub(Dude::Dudes::NameTaken).new('dude1', registry, []) { taken1 }
      stub(taken1).call { true }
      stub(Dude::Dudes::NameTaken).new('dude2', registry, []) { taken }
      stub(Dude::Dudes::Rename).new(anything, 'dude2', registry) { rename }
      mock(writer).mark_was('dude2', 'dude1')
      expect(numbered.call).to eq('dude2')
    end

    it 'skips a number whose folder is there' do
      Dir.mktmpdir do |dir|
        FileUtils.mkdir_p(File.join(dir, 'dude1'))
        home = File.join(dir, 'dude')
        stub(registry).removed_rows { { 'dude' => { 'home' => home } } }
        stub(Dude::Dudes::NameTaken).new('dude2', registry, []) { taken }
        stub(Dude::Dudes::Rename).new(anything, 'dude2', registry) { rename }
        mock(writer).mark_was('dude2', 'dude')
        expect(sut.call).to eq('dude2')
      end
    end
  end

  describe '.takeover' do
    let(:aside) { Object.new }

    before do
      stub(registry).removed_rows { { 'dude' => { 'id' => 'd1' } } }
    end

    it 'sets aside a removed dude that a live session holds' do
      stub(agents).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' }]
      end
      stub(aside).call
      mock(described_class).new('dude', registry) { aside }
      described_class.takeover(registry, %w[dude])
    end

    it 'keeps a removed dude whose only session is its own' do
      stub(agents).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'd1', 'state' => 'running' }]
      end
      dont_allow(described_class).new
      described_class.takeover(registry, %w[dude])
    end

    it 'ignores a stopped session' do
      stub(agents).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'stopped' }]
      end
      dont_allow(described_class).new
      described_class.takeover(registry, %w[dude])
    end

    it 'leaves a held removed dude alone when the words do not name him' do
      stub(agents).rows('--all') do
        [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'running' }]
      end
      dont_allow(described_class).new
      described_class.takeover(registry, %w[dude.code])
    end
  end

  describe '.taken?' do
    let(:home) { Struct.new(:path).new('/nowhere/dude') }

    before do
      stub(registry).removed_rows do
        { 'dude' => { 'id' => 'd1', 'home' => '/nowhere/dude' } }
      end
    end

    it 'is not taken by his own job while it works' do
      rows = [{ 'name' => 'dude', 'sessionId' => 'd1', 'state' => 'busy' }]
      expect(described_class.taken?('dude', registry, rows, home)).to be(false)
    end

    it 'is not taken by his own job while it is stopped' do
      rows = [{ 'name' => 'dude', 'sessionId' => 'd1', 'state' => 'stopped' }]
      expect(described_class.taken?('dude', registry, rows, home)).to be(false)
    end

    it 'is taken by a live job of another session' do
      rows = [{ 'name' => 'dude', 'sessionId' => 'x9', 'state' => 'idle' }]
      expect(described_class.taken?('dude', registry, rows, home)).to be(true)
    end
  end

  describe '.names' do
    it 'gives the removed names and the names they were before' do
      stub(registry).removed { ['dude1'] }
      stub(registry).removed_rows do
        { 'dude1' => { 'was' => 'dude' }, 'x' => {} }
      end
      expect(described_class.names(registry)).to eq(%w[dude1 dude])
    end
  end
end
