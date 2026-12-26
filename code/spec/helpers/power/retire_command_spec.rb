require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/retire_command'

describe Dude::Helpers::Power::RetireCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ otter] }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:retirement) { Object.new }
  let(:park) { Object.new }
  let(:writer) { Object.new }
  let(:calls) { [] }
  let(:dudes) { [Dude::Helpers::MoveTarget.new('otter', 'o1', 'plum')] }

  before do
    stub(Dude::Helpers::Targets).new(words, registry) { targets }
    stub(targets).call { dudes }
    stub(Dude::Dudes::Sleep::Park).new('otter', 'o1', dead: true) { park }
    stub(park).call { calls << :park }
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).remove { |_, name| calls << [:mark, name] }
  end

  describe '#remove' do
    it 'parks the dude, then marks it, then prints it' do
      expect { sut.remove }.to output("removed: otter\n").to_stdout
      expect(calls).to eq [:park, [:mark, 'otter']]
    end

    it 'parks the dude dead' do
      mock(Dude::Dudes::Sleep::Park).new('otter', 'o1', dead: true) { park }
      expect { sut.remove }.to output("removed: otter\n").to_stdout
    end

    it 'marks the dude in the silos group by its own id' do
      mock(writer).remove('silos', 'otter', 'o1') { calls << :mark }
      expect { sut.remove }.to output("removed: otter\n").to_stdout
    end

    context 'when the park finds no live row' do
      before { stub(park).call { nil } }

      it 'marks the dude and prints it' do
        expect { sut.remove }.to output("removed: otter\n").to_stdout
        expect(calls).to eq [[:mark, 'otter']]
      end
    end

    context 'when the fork has no id' do
      let(:fork) { 'otter ⑂ kit' }
      let(:dudes) { [Dude::Helpers::MoveTarget.new(fork, nil, 'plum')] }

      before do
        stub(Dude::Dudes::Sleep::Park).new(fork, nil, dead: true) { park }
      end

      it 'marks the fork removed and prints it' do
        expect { sut.remove }.to output("removed: otter ⑂ kit\n").to_stdout
        expect(calls).to eq [:park, [:mark, 'otter ⑂ kit']]
      end
    end

    context 'when the set is empty' do
      let(:dudes) { [] }

      it 'prints nothing' do
        expect { sut.remove }.not_to output.to_stdout
        expect(calls).to eq []
      end
    end

    context 'when the dude has a live fork' do
      before do
        fork = 'otter ⑂ feat'
        dont_allow(Dude::Dudes::Sleep::Park).new(fork, 'f1', dead: true)
        dont_allow(writer).remove('silos', fork, anything)
      end

      it 'parks and marks only the named dude' do
        expect { sut.remove }.to output("removed: otter\n").to_stdout
      end
    end

    context 'when the park of the dude fails' do
      let(:dudes) do
        [
          Dude::Helpers::MoveTarget.new('otter', 'o1', 'plum'),
          Dude::Helpers::MoveTarget.new('gull', 'g1', 'plum')
        ]
      end
      let(:gull_park) { Object.new }

      before do
        stub(park).call { raise Dude::Dudes::Claude::Failed, 'no room' }
        stub(Dude::Dudes::Sleep::Park).new('gull', 'g1', dead: true) do
          gull_park
        end
        stub(gull_park).call { calls << :gull_park }
      end

      it 'marks the failed dude' do
        expect { sut.remove }.to raise_error(SystemExit)
        expect(calls).to include [:mark, 'otter']
      end

      it 'prints the failure and gives the next dude its turn' do
        expect { expect { sut.remove }.to raise_error(SystemExit) }
          .to output("failed: otter: no room\nremoved: gull\n").to_stdout
      end

      it 'exits 1 at the end' do
        expect { sut.remove }
          .to raise_error(SystemExit) { |e| expect(e.status).to eq 1 }
      end
    end

    context 'when the park of the dude is busy' do
      before do
        stub(park).call { raise Dude::Dudes::Claude::Busy, 'busy' }
      end

      it 'does not mark the dude' do
        expect { sut.remove }.to raise_error(SystemExit)
        expect(calls).to eq []
      end

      it 'prints the failure and exits 1' do
        expect do
          expect { sut.remove }.to raise_error(SystemExit) do |e|
            expect(e.status).to eq 1
          end
        end.to output("failed: otter: busy\n").to_stdout
      end
    end

    context 'when the only filter is the dom' do
      let(:words) { %w[dom plum rm] }

      before do
        stub(Dude::Dom::Retirement).new('plum', registry) { retirement }
        stub(retirement).remove { calls << :dom }
      end

      it 'marks the dom before the dudes' do
        expect { sut.remove }.to output("removed: otter\n").to_stdout
        expect(calls).to eq [:dom, :park, [:mark, 'otter']]
      end

      context 'when the dom has no dudes' do
        let(:dudes) { [] }

        it 'marks the dom only' do
          expect { sut.remove }.not_to output.to_stdout
          expect(calls).to eq [:dom]
        end
      end
    end

    context 'when the words name a dude and no dom' do
      let(:words) { %w[otter rm] }

      before { dont_allow(Dude::Dom::Retirement).new }

      it 'leaves the dom row as it is' do
        expect { sut.remove }.to output("removed: otter\n").to_stdout
      end
    end

    context 'when the dom comes with another filter' do
      let(:words) { %w[dom plum forks rm] }

      before { dont_allow(Dude::Dom::Retirement).new }

      it 'leaves the dom row as it is' do
        expect { sut.remove }.to output("removed: otter\n").to_stdout
      end
    end

    context 'when the dom is taken out by a minus' do
      let(:words) { %w[-dom plum rm] }

      before { dont_allow(Dude::Dom::Retirement).new }

      it 'leaves the dom row as it is' do
        expect { sut.remove }.to output("removed: otter\n").to_stdout
      end
    end

    context 'when Targets refuses the set' do
      let(:words) { %w[dom gecko rm] }

      before do
        stub(targets).call { raise Dude::Refusal, 'unknown dom: gecko' }
        dont_allow(Dude::Dom::Retirement).new
      end

      it 'marks nothing and goes up' do
        expect { sut.remove }.to raise_error(SystemExit)
        expect(calls).to eq []
      end
    end
  end
end
