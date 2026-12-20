require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/retire_command'

describe Dude::Helpers::RetireCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[silo otter] }
  let(:registry) { Object.new }
  let(:retired) { Object.new }
  let(:selection) { Object.new }
  let(:writer) { Object.new }
  let(:stop) { Object.new }
  let(:wake) { Object.new }
  let(:names) { ['otter'] }
  let(:caller_id) { nil }
  let(:calls) { [] }
  let(:roster) do
    {
      'otter' => { 'id' => 'o1', 'dom' => 'plum' },
      'gull' => { 'id' => 'g1', 'dom' => 'plum' }
    }
  end
  let(:doms) { { 'plum' => { 'path' => '/fixture/plum' } } }

  before do
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { caller_id }
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(Dude::Helpers::Selection).new(words, retired) { selection }
    stub(selection).silo_names { names }
    stub(registry).roster { roster }
    stub(registry).doms { doms }
    stub(registry).retired { retired }
    stub(retired).roster { roster }
    stub(retired).doms { doms }
    stub(Dude::Silo::Roster).new { writer }
    stub(writer).remove { |_, name| calls << [:mark, name] }
    stub(writer).restore { |_, name| calls << [:mark, name] }
    stub(Dude::Silo::Stop).new { |id| calls << [:stop, id] && stop }
    stub(stop).call
    stub(Dude::Silo::Wake).new { |id, folder| calls << [:wake, id, folder] && wake }
    stub(wake).call
  end

  describe '#remove' do
    it 'marks the silo, stops it, then prints it' do
      expect { sut.remove }.to output("removed: otter\n").to_stdout
      expect(calls).to eq([[:mark, 'otter'], [:stop, 'o1']])
    end

    context 'when the set is empty' do
      let(:names) { [] }

      it 'prints nothing' do
        expect { sut.remove }.not_to output.to_stdout
        expect(calls).to eq([])
      end
    end

    context 'when the caller is in the set' do
      let(:names) { %w[gull otter] }
      let(:caller_id) { 'g1' }

      it 'stops the caller last' do
        expect { sut.remove }
          .to output("removed: otter\nremoved: gull\n").to_stdout
        expect(calls).to eq(
          [[:mark, 'otter'], [:stop, 'o1'], [:mark, 'gull'], [:stop, 'g1']]
        )
      end
    end

    context 'when the stop of one silo fails' do
      let(:names) { %w[otter gull] }
      let(:failing) { Object.new }

      before do
        stub(Dude::Silo::Stop).new('o1') { calls << [:stop, 'o1'] && failing }
        stub(failing).call { raise Dude::Silo::Claude::Failed, 'no room' }
      end

      it 'prints the failure and gives the others their turn' do
        mock(writer).remove('silos', 'otter') { calls << [:mark, 'otter'] }
        expect do
          expect { sut.remove }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: no room\nremoved: gull\n").to_stdout
        expect(calls).to include([:stop, 'g1'])
      end
    end
  end

  describe '#restore' do
    let(:words) { %w[silo otter -rm] }

    context 'when the set comes from the retired registry' do
      let(:live_set) { Object.new }

      before do
        stub(Dude::Helpers::Selection).new(words, registry) { live_set }
        stub(live_set).silo_names { [] }
      end

      it 'restores the names that the retired registry gives' do
        expect { sut.restore }.to output("back: otter\n").to_stdout
      end
    end

    it 'unmarks the silo, wakes it in its dom folder, then prints it' do
      expect { sut.restore }.to output("back: otter\n").to_stdout
      expect(calls).to eq(
        [[:mark, 'otter'], [:wake, 'o1', '/fixture/plum']]
      )
    end

    context 'when the wake of the silo fails' do
      let(:failing) { Object.new }

      before do
        stub(Dude::Silo::Wake).new('o1', '/fixture/plum') { failing }
        stub(failing).call { raise Dude::Silo::Claude::Failed, 'no room' }
      end

      it 'prints the failure, keeps the mark off, and exits 1' do
        mock(writer).restore('silos', 'otter') { calls << [:mark, 'otter'] }
        expect do
          expect { sut.restore }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: no room\n").to_stdout
      end
    end
  end
end
