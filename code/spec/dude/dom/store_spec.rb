require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/store'

describe Dude::Dom::Store do
  include RR::DSL

  let(:sut) { described_class.new(registry, path) }
  let(:registry) { Object.new }
  let(:path) { '/home/user/.claude/dude/doms.json' }
  let(:saved) do
    [{ 'name' => 'alpha', 'label' => '~/dom/alpha🅰', 'path' => alpha_path }]
  end
  let(:alpha_path) { '/home/user/dev/alpha' }
  let(:silo_doms) do
    {
      'alpha' => {
        'label' => '~/dom/alpha🅰',
        'path' => alpha_path,
        'don' => 'alpha'
      },
      'beta' => { 'label' => "~/dom/beta🏝\uFE0F" }
    }
  end

  before do
    stub(registry).load
    stub(registry).doms { silo_doms }
  end

  describe '.header' do
    it 'puts the dom emoji before the text' do
      expect(described_class.header(silo_doms['beta'], 'beta'))
        .to eq("🏝\uFE0F beta")
    end

    it 'drops the space when the dom has no emoji' do
      expect(described_class.header({ 'label' => 'plain' }, 'plain'))
        .to eq('plain')
    end
  end

  describe '#load' do
    context 'when doms.json exists' do
      before do
        stub(File).exist?(path) { true }
        stub(JSON).load_file(path) { saved }
        dont_allow(registry).doms
        dont_allow(File).write
      end

      it 'returns the saved doms' do
        expect(sut.load).to eq(saved)
      end
    end

    context 'when doms.json is missing' do
      before do
        stub(File).exist?(path) { false }
        mock(File).write(path, anything)
      end

      it 'seeds the doms from silos.json' do
        expect(sut.load.map { |dom| dom['name'] }).to eq(%w[alpha beta])
      end

      it 'keeps the path that silos.json gives' do
        expect(sut.load.first['path']).to eq(alpha_path)
      end

      it 'takes the path from the label without its emoji' do
        expect(sut.load.last['path']).to eq(File.expand_path('~/dom/beta'))
      end

      it 'writes the seeded doms once' do
        sut.load
        RR.verify
      end
    end
  end

  describe '#saved' do
    context 'when doms.json exists' do
      before do
        stub(File).exist?(path) { true }
        stub(JSON).load_file(path) { saved }
      end

      it 'returns the saved doms' do
        expect(sut.saved).to eq(saved)
      end
    end

    context 'when doms.json is missing' do
      before do
        stub(File).exist?(path) { false }
        dont_allow(registry).load
        dont_allow(File).write
      end

      it 'returns no doms' do
        expect(sut.saved).to eq([])
      end

      it 'creates no file' do
        sut.saved
        RR.verify
      end
    end
  end

  describe '#known?' do
    before do
      stub(File).exist?(path) { true }
      stub(JSON).load_file(path) { saved }
    end

    it 'is true for a dom in doms.json' do
      expect(sut.known?('alpha')).to be(true)
    end

    it 'is true for a dom only in silos.json' do
      expect(sut.known?('beta')).to be(true)
    end

    it 'is false for an unknown dom' do
      expect(sut.known?('nobody')).to be(false)
    end
  end

  describe 'names and verify' do
    before do
      stub(File).exist?(path) { true }
      stub(JSON).load_file(path) { saved }
    end

    describe '#names' do
      it 'lists the doms of doms.json and silos.json' do
        expect(sut.names).to eq(%w[alpha beta])
      end
    end

    describe '#verify!' do
      it 'aborts with exit 1 for an unknown dom' do
        expect do
          expect { sut.verify!('nobody') }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("unknown dom: nobody\n").to_stderr
      end

      it 'returns quietly for a known dom' do
        expect { sut.verify!('alpha') }.to output('').to_stderr
      end
    end
  end
end
