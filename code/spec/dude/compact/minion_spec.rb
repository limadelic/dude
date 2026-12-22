require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/minion'

describe Dude::Compact::Minion do
  include RR::DSL

  let(:sut) { described_class.new(name, home) }
  let(:name) { 'kent' }
  let(:home) { '/zorb/home' }
  let(:agents) { '/zorb/home/.claude/agents' }
  let(:base_command) do
    %w[env -u ANTHROPIC_MODEL -u CLAUDE_CODE_SUBAGENT_MODEL claude -p]
  end
  let(:tail) { ['--model', 'haiku', '--tools', ''] }

  before do
    stub(Dir).children(agents) { files }
  end

  describe '#home' do
    it 'is the silo home' do
      expect(sut.home).to eq(home)
    end

    context 'when there is no home' do
      let(:home) { nil }

      it 'falls back to the tmp dir' do
        expect(described_class.new(name, nil).home).to eq(Dir.tmpdir)
      end
    end
  end

  describe '#command' do
    context 'when the silo has its own sub' do
      let(:files) { ['kent.md', 'other.md'] }

      it 'runs that sub' do
        expect(sut.command).to eq(
          [*base_command, '--agent', 'kent', *tail]
        )
      end
    end

    context 'when the dom prefix and fork are in the name' do
      let(:name) { 'dude.kent ⑂ fandango' }
      let(:files) { ['kent.md', 'other.md'] }

      it 'finds the sub by the silo base name' do
        expect(sut.command).to eq(
          [*base_command, '--agent', 'kent', *tail]
        )
      end
    end

    context 'when the name is a dotted path' do
      let(:name) { 'a.b.c' }
      let(:files) { ['c.md', 'other.md'] }

      it 'finds the sub by the last part' do
        expect(sut.command).to eq(
          [*base_command, '--agent', 'c', *tail]
        )
      end
    end

    context 'when the silo has no sub of its own but one sub is there' do
      let(:files) { ['other.md'] }

      it 'runs the only sub' do
        expect(sut.command).to eq(
          [*base_command, '--agent', 'other', *tail]
        )
      end
    end

    context 'when several subs are there and none is the silo' do
      let(:files) { ['other.md', 'more.md'] }

      it 'runs no sub' do
        expect(sut.command).to eq([*base_command, *tail])
      end
    end

    context 'when the agents dir is missing' do
      let(:files) { raise Errno::ENOENT }

      it 'runs no sub' do
        expect(sut.command).to eq([*base_command, *tail])
      end
    end

    context 'when there is no silo name' do
      let(:name) { nil }
      let(:files) { ['kent.md'] }

      it 'runs no sub' do
        expect(sut.command).to eq([*base_command, *tail])
      end
    end
  end
end
