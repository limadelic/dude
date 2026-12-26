require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/renamed_flags'

require 'json'
require 'shellwords'

describe Dude::Dudes::Moves::RenamedFlags do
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

    context 'with a home that is gone' do
      let(:homes) { { fig => plum } }

      it 'gives the value after --add-dir the new path' do
        expect(sut.call(['--add-dir', fig])).to eq(['--add-dir', plum])
      end
    end

    context 'with a home in the hooks of --settings' do
      let(:homes) { { fig => plum } }
      let(:text) { %({"hooks":"dude home_file #{fig}/CLAUDE.md"}) }

      it 'gives the hook paths the new home' do
        moved = text.gsub(fig, plum)
        expect(sut.call(['--settings', text])).to eq(['--settings', moved])
      end
    end

    context 'with a fork home with a space and a fork mark in a hook' do
      let(:fork) { '/home/otter/dude ⑂ fig' }
      let(:homes) { { fork => '/home/otter/dude ⑂ plum' } }

      def hook(path) = Shellwords.join(['/bin/dude', 'home_file', path])

      it 'gives the escaped hook path the new home' do
        text = JSON.generate('hooks' => hook("#{fork}/CLAUDE.md"))
        moved = JSON.generate('hooks' => hook("#{homes[fork]}/CLAUDE.md"))
        expect(sut.call(['--settings', text])).to eq(['--settings', moved])
      end
    end

    context 'with a value that is not JSON' do
      it 'keeps the value' do
        value = ['--settings', 'not json']
        expect(sut.call(value)).to eq(value)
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
