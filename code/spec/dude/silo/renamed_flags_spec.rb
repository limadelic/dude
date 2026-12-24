require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/renamed_flags'

describe Dude::Silo::RenamedFlags do
  include RR::DSL

  let(:sut) { described_class.new('plum.dew', homes, agents) }
  let(:homes) { {} }
  let(:agents) { {} }
  let(:fig) { '/home/otter/dev/fig' }
  let(:plum) { '/home/otter/dev/plum' }

  describe '#call' do
    it 'gives the value after --name the new name' do
      expect(sut.call(['--name', 'fig.wren', '--model', 'opus']))
        .to eq(['--name', 'plum.dew', '--model', 'opus'])
    end

    it 'keeps the agent when it is not in agents' do
      expect(sut.call(['--agent', 'claude'])).to eq(['--agent', 'claude'])
    end

    context 'with an agent in agents' do
      let(:agents) { { 'wren' => 'dew' } }

      it 'gives the agent its new name' do
        expect(sut.call(['--agent', 'wren'])).to eq(['--agent', 'dew'])
      end
    end

    context 'with a home in homes' do
      let(:homes) { { fig => plum } }

      before { stub(File).identical?(fig, fig) { true } }

      it 'gives the value after --add-dir the new path' do
        expect(sut.call(['--add-dir', fig])).to eq(['--add-dir', plum])
      end
    end

    context 'with a value equal to a home that is not after --add-dir' do
      let(:homes) { { fig => plum } }

      it 'keeps the value' do
        expect(sut.call(['--settings', fig])).to eq(['--settings', fig])
      end
    end

    it 'gives no flags for no flags' do
      expect(sut.call([])).to eq([])
    end
  end

  describe '#agent' do
    let(:agents) { { 'wren' => 'dew' } }

    it 'gives the agent in agents its new name' do
      expect(sut.agent('wren')).to eq('dew')
    end

    it 'keeps the agent that is not in agents' do
      expect(sut.agent('claude')).to eq('claude')
    end
  end
end
