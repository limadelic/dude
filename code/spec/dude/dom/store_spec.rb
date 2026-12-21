require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/store'

describe Dude::Dom::Store do
  include RR::DSL

  let(:sut) { described_class.new(registry) }
  let(:registry) { Object.new }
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
    stub(registry).all_doms { silo_doms }
    dont_allow(File).exist?
    dont_allow(File).write
    dont_allow(JSON).load_file
  end

  describe '.emoji' do
    it 'leaves out the fork mark' do
      expect(described_class.emoji({ 'label' => '🌱 fig ⑂ feat' }))
        .to eq('🌱')
    end

    it 'gives the emoji key when there is one' do
      expect(described_class.emoji({ 'emoji' => '🍐', 'label' => '~/dom/fig🔴' }))
        .to eq('🍐')
    end

    it 'reads the icon of a label with a space' do
      expect(described_class.emoji({ 'label' => '~/dom/fig  🔴' })).to eq('🔴')
    end

    it 'reads the icon of an old fork label' do
      expect(described_class.emoji({ 'label' => '~/dom/fig🔴⑂feat' }))
        .to eq('🔴')
    end
  end

  describe '.order' do
    it 'puts each fork right after its parent, forks by name' do
      expect(described_class.order(['fig', 'oak', 'fig ⑂ feat', 'fig ⑂ dew']))
        .to eq(['fig', 'fig ⑂ dew', 'fig ⑂ feat', 'oak'])
    end

    it 'keeps a fork whose parent is not listed in its place' do
      expect(described_class.order(['oak', 'fig ⑂ feat', 'dew']))
        .to eq(['oak', 'fig ⑂ feat', 'dew'])
    end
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

    it 'strikes the header of a removed dom' do
      dom = { 'label' => '🌳 elm', 'removed' => true }
      expect(described_class.header(dom, 'elm')).to eq("\e[9m🌳 elm\e[0m")
    end
  end

  describe '#load' do
    it 'lists the doms of silos.json' do
      expect(sut.load.map { |dom| dom['name'] }).to eq(%w[alpha beta])
    end

    it 'keeps the path that silos.json gives' do
      expect(sut.load.first['path']).to eq(alpha_path)
    end

    it 'has no path when silos.json gives only a label' do
      expect(sut.load.last['path']).to be_nil
    end

    context 'when a dom has a label and no path' do
      let(:silo_doms) { { 'delta' => { 'label' => '~/dom/delta🎳' } } }

      it 'keeps the emoji header' do
        expect(Dude::Dom::Store.header(sut.load.first, 'delta'))
          .to eq('🎳 delta')
      end

      it 'has no path' do
        expect(sut.load.first['path']).to be_nil
      end
    end

    context 'when a dom has no path and no label' do
      let(:silo_doms) { { 'gamma' => {} } }

      it 'lists it with no path' do
        expect(sut.load.first['path']).to be_nil
      end

      it 'lists it by its name' do
        expect(sut.names).to eq(%w[gamma])
      end
    end

    context 'when a fork is listed before its parent' do
      let(:silo_doms) do
        {
          'fig ⑂ feat' => { 'label' => '🌱 fig ⑂ feat' },
          'oak' => { 'label' => '🌳 oak' },
          'fig' => { 'label' => '🔴 fig' }
        }
      end

      it 'lists the fork right after its parent' do
        expect(sut.names).to eq(%w[oak fig] + ['fig ⑂ feat'])
      end
    end

    context 'when a fork has no icon of its own' do
      let(:silo_doms) do
        {
          'fig' => { 'label' => '~/dom/fig  🔴' },
          'fig ⑂ feat' => { 'label' => '~/dom/fig ⑂ feat' }
        }
      end

      it 'gives the fork the icon of its parent' do
        expect(sut.load.find { |dom| dom['name'] == 'fig ⑂ feat' }['emoji'])
          .to eq('🔴')
      end
    end

    context 'when a fork has its own icon' do
      let(:silo_doms) do
        {
          'fig' => { 'label' => '~/dom/fig  🔴' },
          'fig ⑂ feat' => { 'label' => '~/dom/fig ⑂ feat 🌱' }
        }
      end

      it 'keeps the icon of the fork' do
        expect(sut.load.find { |dom| dom['name'] == 'fig ⑂ feat' }['emoji'])
          .to eq('🌱')
      end
    end

    context 'when the parent of a fork is removed' do
      let(:silo_doms) do
        {
          'fig' => { 'label' => '🔴 fig', 'removed' => true },
          'fig ⑂ feat' => { 'label' => '🌱 fig ⑂ feat' }
        }
      end

      it 'lists the fork marked removed' do
        expect(sut.load.last['removed']).to be(true)
      end
    end

    it 'reads silos.json on each load' do
      mock(registry).load.twice
      sut.load
      sut.load
      RR.verify
    end
  end

  describe '#known?' do
    it 'is true for a dom in silos.json' do
      expect(sut.known?('beta')).to be(true)
    end

    it 'is false for an unknown dom' do
      expect(sut.known?('nobody')).to be(false)
    end

    context 'when the dom is removed' do
      let(:silo_doms) { { 'elm' => { 'label' => '🌳 elm', 'removed' => true } } }

      it 'is true' do
        expect(sut.known?('elm')).to be(true)
      end
    end
  end

  describe '#names' do
    it 'lists the doms of silos.json' do
      expect(sut.names).to eq(%w[alpha beta])
    end
  end

  describe '#open!' do
    it 'aborts with exit 1 for a removed dom' do
      silo_doms['beta']['removed'] = true
      expect do
        expect { sut.open!('beta') }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output("failed: dom beta is removed\n").to_stderr
    end

    it 'returns quietly for an open dom' do
      expect { sut.open!('alpha') }.to output('').to_stderr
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
