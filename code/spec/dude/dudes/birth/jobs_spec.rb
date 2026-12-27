require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/jobs'

describe Dude::Dudes::Birth::Jobs do
  include RR::DSL

  let(:sut) { described_class.new('robin', agents, claude) }
  let(:agents) { Object.new }
  let(:claude) { Object.new }
  let(:missing) { Dude::Dudes::Claude::Missing }
  let(:failed) { Dude::Dudes::Claude::Failed }
  let(:old) { [{ 'id' => 'job1', 'name' => 'robin' }] }
  let(:fresh) { [{ 'id' => 'job9', 'name' => 'robin' }] }
  let(:listed) { [old, old + fresh] }

  before { stub(agents).rows('--all') { listed.shift || raise(missing) } }

  def stops(runner, error = nil)
    mock(runner).run('stop', 'job9') { raise(error, 'no job') if error }.ordered
    mock(runner).run('rm', 'job9').ordered
  end

  describe '#drop' do
    it('stops nothing with no jobs noted') { expect(sut.drop).to eq([]) }

    context 'with the jobs noted' do
      before { sut.note }

      context 'when claude stops the job' do
        before { stops(claude) }

        it('stops and removes only the new job') { sut.drop }
      end

      context 'when another session is new' do
        let(:fresh) { [{ 'id' => 'other', 'name' => 'walter' }] }

        it('leaves it alone') { expect(sut.drop).to eq([]) }
      end

      context 'when claude fails on the stop' do
        before { stops(claude, failed) }

        it('still removes the job') { sut.drop }
      end

      context 'when claude is gone on the stop' do
        before { stops(claude, missing) }

        it('still removes the job') { expect(sut.drop).to eq(%w[job9]) }
      end

      context 'when claude is gone before the list' do
        let(:listed) { [old] }

        it('stops nothing') { expect(sut.drop).to eq([]) }
      end
    end

    context 'with no claude given' do
      let(:sut) { described_class.new('robin', agents) }

      before do
        stops(Dude::Dudes::Claude)
        sut.note
      end

      it('runs the claude') { sut.drop }
    end
  end

  describe '#note' do
    context 'with no agents given' do
      let(:sut) { described_class.new('robin') }

      before { mock(Dude::Loops::Agents).new { agents } }

      it('notes the jobs of the agents') { expect(sut.note).to eq(%w[job1]) }
    end
  end
end
