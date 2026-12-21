require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/runner'

describe Dude::Local::Runner do
  include RR::DSL

  let(:sut) { described_class.new(argv, opts) }
  let(:argv) { %w[tool --flag] }
  let(:opts) { { out: File::NULL } }
  let(:limit) { 7 }
  let(:pid) { 4321 }
  let(:status) { Object.new }
  let(:spawned) { [] }

  before do
    stub(Process).spawn do |*args, **options|
      spawned << [args, options]
      pid
    end
    stub(Process).wait2(pid) { [pid, status] }
    stub(status).success? { true }
  end

  describe '#success?' do
    it 'spawns the command with the options' do
      sut.success?(limit)
      expect(spawned).to eq([[argv, opts]])
    end

    it 'is true when the command exits 0' do
      expect(sut.success?(limit)).to be(true)
    end

    context 'when the wait is bounded' do
      before { mock(Timeout).timeout(limit) { true } }

      it 'bounds the wait by the limit it is given' do
        expect(sut.success?(limit)).to be(true)
      end
    end

    context 'when the command exits non-zero' do
      before { stub(status).success? { false } }

      it 'is false' do
        expect(sut.success?(limit)).to be(false)
      end
    end

    context 'when the command cannot be spawned' do
      before { stub(Process).spawn { raise Errno::ENOENT } }

      it 'is false' do
        expect(sut.success?(limit)).to be(false)
      end
    end

    context 'when the command runs past the limit' do
      before do
        stub(Timeout).timeout(limit) { raise Timeout::Error }
        mock(Process).kill('KILL', pid)
        stub(Process).wait(pid)
      end

      it 'kills the command and is false' do
        expect(sut.success?(limit)).to be(false)
      end
    end

    context 'when the kill finds no process' do
      before do
        stub(Timeout).timeout(limit) { raise Timeout::Error }
        stub(Process).kill('KILL', pid) { raise Errno::ESRCH }
      end

      it 'is false' do
        expect(sut.success?(limit)).to be(false)
      end
    end
  end
end
