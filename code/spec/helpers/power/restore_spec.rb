require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/restore'

describe Dude::Helpers::Power::Restore do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[dom plum] }
  let(:registry) { Object.new }
  let(:retired) { Object.new }
  let(:writer) { Object.new }
  let(:dom) { Object.new }
  let(:pending) { Object.new }
  let(:relaunch) { Object.new }
  let(:targets) { [['otter', 'o1', '/fixture/plum']] }
  let(:results) { [['otter', :ok, nil]] }
  let(:calls) { [] }

  before do
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { 'g1' }
    stub(Dude::Dudes::Aside).takeover { calls << :takeover }
    stub(registry).retired { calls << :retired and retired }
    stub(Dude::Helpers::Power::Pending).new(words, retired, 'g1') { pending }
    stub(pending).call { targets }
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).restore { |_, name| calls << [:unmark, name] }
    stub(Dude::Dom::Retirement).new('plum', retired) { dom }
    stub(dom).restore { calls << :dom }
    stub(Dude::Helpers::Power::Relaunch).new(targets) do
      calls << :relaunch and relaunch
    end
    stub(relaunch).call { results }
  end

  describe '#call' do
    it 'takes over, unmarks the dom and the dude, then relaunches' do
      expect { sut.call }.to output.to_stdout
      expect(calls)
        .to eq [:takeover, :retired, :dom, [:unmark, 'otter'], :relaunch]
    end

    it 'prints the line of a dude that is back' do
      expect { sut.call }.to output("back: otter\n").to_stdout
    end

    it 'gives Relaunch the list of Pending as it is' do
      mock(Dude::Helpers::Power::Relaunch).new(targets) { relaunch }
      expect { sut.call }.to output.to_stdout
    end

    context 'when the word is a dude' do
      let(:words) { %w[otter] }

      it 'does not restore a dom' do
        expect { sut.call }.to output.to_stdout
        expect(calls).not_to include :dom
      end
    end

    context 'when one dude fails and one is back' do
      let(:gull) { ['gull', 'g1', '/fixture/plum'] }
      let(:targets) { [['otter', 'o1', '/fixture/plum'], gull] }
      let(:results) { [['otter', :failed, 'otter: boom'], ['gull', :ok, nil]] }

      it 'prints both lines and exits 1' do
        expect do
          expect { sut.call }
            .to raise_error(SystemExit) { |e| expect(e.status).to eq 1 }
        end
          .to output("failed: otter: boom\nback: gull\n").to_stdout
      end

      it 'unmarks both dudes' do
        expect { expect { sut.call }.to raise_error(SystemExit) }
          .to output.to_stdout
        expect(calls).to include [:unmark, 'otter'], [:unmark, 'gull']
      end
    end
  end
end
