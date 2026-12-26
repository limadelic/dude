require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/switch_command'

describe Dude::Helpers::Power::SwitchCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ otter off] }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:wake) { Object.new }
  let(:revival) { Object.new }
  let(:failing) { Object.new }
  let(:caller_id) { nil }
  let(:dudes) { [Dude::Helpers::MoveTarget.new('otter', 's1', 'plum')] }
  let(:doms) { { 'plum' => { 'path' => '/fixture/plum' } } }
  let(:stopped) { "stopped\n" }
  let(:woken) { 'job1' }
  let(:revived) { {} }
  let(:failed) { {} }
  let(:calls) { [] }

  before do
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { caller_id }
    stub(Dude::Helpers::Targets).new(words, registry) { targets }
    stub(targets).call { dudes }
    stub(registry).doms { doms }
    stub(Dude::Dudes::Sleep::Park).new do |_name, id|
      stopper = Object.new
      stub(stopper).live? { stopped }
      stub(stopper).call do |&block|
        block&.call if stopped
        calls << [:stop, id]
        stopped
      end
      stopper
    end
    stub(Dude::Dudes::Sleep::Wake).new { |_name, id, folder| calls << [:wake, id, folder] && wake }
    stub(wake).call { woken }
    stub(Dude::Dudes::Sleep::Revive).new do |launches|
      calls << [:revive, launches]
      revival
    end
    stub(revival).call { revived }
    stub(revival).failed { failed }
  end

  context 'when the set is everybody' do
    let(:words) { %w[* off] }

    it 'refuses off and stops nothing' do
      expect { sut.off }.to raise_error(SystemExit)
      expect(calls).to eq([])
    end

    it 'refuses on and launches nothing' do
      expect { sut.on }.to raise_error(SystemExit)
      expect(calls).to eq([])
    end
  end

  context 'when off has no filter' do
    let(:words) { %w[off] }

    it 'refuses with the name needed' do
      expect { sut.targets }
        .to raise_error(Dude::Refusal, 'failed: off needs a name')
    end
  end

  describe '#off' do
    it 'stops the dude and prints it' do
      expect { sut.off }.to output("off: otter\n").to_stdout
      expect(calls).to eq([[:stop, 's1']])
    end

    context 'when the dude is not live' do
      let(:stopped) { nil }

      it 'says it is off already' do
        expect { sut.off }.to output("otter is off already\n").to_stdout
      end
    end

    context 'when the dude of the caller is in the set' do
      let(:dudes) do
        [
          Dude::Helpers::MoveTarget.new('otter', 's1', 'plum'),
          Dude::Helpers::MoveTarget.new('gull', 'g1', 'plum')
        ]
      end
      let(:caller_id) { 'g1' }

      before do
        stub(sut).puts { |text| calls << [:puts, text] }
        stub($stdout).flush { calls << [:flush] }
      end

      it 'prints the caller line and flushes before stopping the caller' do
        sut.off
        expect(calls).to eq(
          [
            [:stop, 's1'], [:puts, 'off: otter'], [:puts, 'off: gull'],
            [:flush], [:stop, 'g1']
          ]
        )
      end
    end

    context 'when the caller is off already' do
      let(:dudes) { [Dude::Helpers::MoveTarget.new('gull', 'g1', 'plum')] }
      let(:caller_id) { 'g1' }
      let(:stopped) { nil }

      it 'says it is off already, as for any other dude' do
        expect { sut.off }.to output("gull is off already\n").to_stdout
      end
    end

    context 'when the caller has no job' do
      let(:dudes) { [Dude::Helpers::MoveTarget.new('gull', 'g1', 'plum')] }
      let(:caller_id) { 'g1' }

      before do
        stub(Dude::Dudes::Sleep::Park).new('gull', 'g1') { failing }
        stub(failing).live? { true }
        stub(failing).call { raise Dude::Dudes::Claude::Failed, 'no job' }
      end

      it 'prints only the failure and exits 1' do
        expect do
          expect { sut.off }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: gull: no job\n").to_stdout
      end
    end

    context 'when the stop of one dude fails' do
      let(:dudes) do
        [
          Dude::Helpers::MoveTarget.new('gull', 'g1', 'plum'),
          Dude::Helpers::MoveTarget.new('otter', 's1', 'plum')
        ]
      end

      before do
        stub(Dude::Dudes::Sleep::Park).new('gull', 'g1') { failing }
        stub(failing).live? { true }
        stub(failing).call do
          calls << [:stop, 'g1']
          raise Dude::Dudes::Claude::Failed, 'no room'
        end
      end

      it 'prints the failure, stops the others and exits 1' do
        expect do
          expect { sut.off }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: gull: no room\noff: otter\n").to_stdout
        expect(calls).to eq([[:stop, 'g1'], [:stop, 's1']])
      end
    end
  end

  describe '#on' do
    let(:words) { %w[@ otter on] }

    it 'wakes the dude in the folder of its dom, waits for it and prints it' do
      expect { sut.on }.to output("on: otter\n").to_stdout
      expect(calls).to eq(
        [[:wake, 's1', '/fixture/plum'], [:revive, { 'otter' => 'job1' }]]
      )
    end

    context 'when the dude is live' do
      let(:woken) { false }

      it 'says it is on already and waits for nothing' do
        expect { sut.on }.to output("otter is on already\n").to_stdout
        expect(calls).to eq([[:wake, 's1', '/fixture/plum'], [:revive, {}]])
      end
    end

    context 'when the job of the dude has no state' do
      let(:failed) { { 'otter' => 'no state for job job1' } }

      it 'prints only the failure line and exits 1' do
        expect do
          expect { sut.on }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: no state for job job1\n").to_stdout
      end
    end

    context 'when the dude does not come up in time' do
      let(:revived) { { 'otter' => 'idle' } }

      it 'prints the state of the dude and exits 1' do
        expect do
          expect { sut.on }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output(
          "failed: otter: not live after 60 s, state idle\n"
        ).to_stdout
      end
    end

    context 'when the dude has no session id' do
      let(:dudes) { [Dude::Helpers::MoveTarget.new('otter', nil, 'plum')] }

      it 'names the dude with no session, wakes nothing and exits 1' do
        expect do
          expect { sut.on }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: no session: otter\n").to_stdout
        expect(calls).to eq([[:revive, {}]])
      end
    end

    context 'when the dude has no dom' do
      let(:dudes) { [Dude::Helpers::MoveTarget.new('otter', 's1', nil)] }

      before do
        stub(registry).roster { {} }
        stub(Dude::Dudes::Sleep::Wake).new('otter', 's1', nil) { failing }
        stub(failing).call { raise Dude::Dudes::Claude::Failed, 'no folder' }
      end

      it 'prints the failure and exits 1' do
        expect do
          expect { sut.on }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: otter: no folder\n").to_stdout
      end
    end

    context 'when the wake of one dude fails' do
      let(:dudes) do
        [
          Dude::Helpers::MoveTarget.new('gull', 'g1', 'plum'),
          Dude::Helpers::MoveTarget.new('otter', 's1', 'plum')
        ]
      end

      before do
        stub(Dude::Dudes::Sleep::Wake).new('gull', 'g1', '/fixture/plum') { failing }
        stub(failing).call { raise Dude::Dudes::Claude::Failed, 'no room' }
      end

      it 'prints the failure, waits for the others and exits 1' do
        expect do
          expect { sut.on }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: gull: no room\non: otter\n").to_stdout
        expect(calls).to include([:revive, { 'otter' => 'job1' }])
      end
    end
  end
end
