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
  let(:error) { nil }
  let(:runs) { [] }

  before do
    stub(agents).rows('--all') { listed.shift || raise(missing) }
    stub(claude).run do |*words|
      runs << words
      raise error if error
    end
  end

  describe '#drop' do
    context 'with the jobs noted' do
      before do
        sut.note
        sut.drop
      end

      it 'stops and removes only the new job' do
        expect(runs).to eq([%w[stop job9], %w[rm job9]])
      end

      context 'when another session is new' do
        let(:fresh) { [{ 'id' => 'other', 'name' => 'walter' }] }

        it('leaves it alone') { expect(runs).to be_empty }
      end

      context 'when claude fails on the stop' do
        let(:error) { failed.new('no job') }

        it('still removes the job') { expect(runs.last).to eq(%w[rm job9]) }
      end

      context 'when claude is gone on the stop' do
        let(:error) { missing.new }

        it('still removes the job') { expect(runs.last).to eq(%w[rm job9]) }
      end

      context 'when claude is gone before the list' do
        let(:listed) { [old] }

        it('stops nothing') { expect(runs).to be_empty }
      end
    end

    context 'with no claude given' do
      let(:sut) { described_class.new('robin', agents) }

      before do
        stub(Dude::Dudes::Claude).run { |*words| runs << words }
        sut.note
        sut.drop
      end

      it('runs the claude') { expect(runs.last).to eq(%w[rm job9]) }
    end

    context 'with no jobs noted' do
      before { sut.drop }

      it('stops nothing') { expect(runs).to be_empty }
    end
  end
end
