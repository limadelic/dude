require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/sleep/run/keep'

describe Dude::Dudes::Sleep::Run::Keep do
  include RR::DSL

  let(:sut) { described_class.new("#{dir}/state.json", state, files) }
  let(:dir) { '/fixture/.claude/jobs/1a2b3c4d' }
  let(:state) { Object.new }
  let(:files) { Object.new }
  let(:job) do
    {
      'color' => 'green', 'cwd' => '/made/label', 'originCwd' => '/made/origin'
    }
  end
  let(:row) do
    {
      'color' => 'green', 'label' => '/made/label',
      'originCwd' => '/made/origin', 'order' => '6'
    }
  end

  describe '#snapshot' do
    let(:there) { true }
    let(:order) { '6' }

    before do
      stub(files).exist?("#{dir}/order") { there }
      stub(files).read("#{dir}/order") { order }
    end

    it 'keeps the color, the cwd as label, the origin and the order' do
      expect(sut.snapshot(job)).to eq(row)
    end

    context 'when the order ends in a newline' do
      let(:order) { "6\n" }

      it('keeps it') { expect(sut.snapshot({})).to eq('order' => "6\n") }
    end

    context 'when the job has only a cwd and no order' do
      let(:job) { { 'cwd' => '/made/label' } }
      let(:there) { false }

      it 'keeps only the label' do
        expect(sut.snapshot(job)).to eq('label' => '/made/label')
      end
    end
  end

  describe '#restore' do
    let(:saved) { [] }

    before do
      stub(state).merge { |changes| saved << changes }
      stub(files).write { |path, order| saved << [path, order] }
      sut.restore(row)
    end

    it 'merges the color, label and origin, then writes the order' do
      expect(saved).to eq([job, ["#{dir}/order", '6']])
    end

    context 'with an old row' do
      let(:row) { { 'id' => '1a2b3c4d', 'cwd' => '/fixture' } }

      it('merges nothing and writes no order') { expect(saved).to eq([{}]) }
    end

    context 'with only a label' do
      let(:row) { { 'label' => '/made/label' } }

      it 'merges only the label and writes no order' do
        expect(saved).to eq([{ 'cwd' => '/made/label' }])
      end
    end
  end
end
