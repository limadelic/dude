require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/sleep/run/keep'

describe Dude::Dudes::Sleep::Run::Keep do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/fixture/.claude/jobs/1a2b3c4d/state.json' }
  let(:order_path) { '/fixture/.claude/jobs/1a2b3c4d/order' }
  let(:files) { {} }

  before do
    stub(File).exist?(order_path) { files.key?(order_path) }
    stub(File).read(order_path) { files.fetch(order_path) }
    stub(File).write { |file, content| files[file] = content }
  end

  describe 'snapshot' do
    it 'keeps the color, the cwd as label, the origin and the order' do
      files[order_path] = '6'
      job = {
        'color' => 'green', 'cwd' => '/made/label',
        'originCwd' => '/made/origin'
      }
      expect(sut.snapshot(job)).to eq(
        'color' => 'green', 'label' => '/made/label',
        'originCwd' => '/made/origin', 'order' => '6'
      )
    end

    it 'keeps only the keys the job had' do
      job = { 'cwd' => '/made/label' }
      expect(sut.snapshot(job)).to eq('label' => '/made/label')
    end

    it 'keeps the order as it is, without a trailing newline removed' do
      files[order_path] = "6\n"
      expect(sut.snapshot({})).to eq('order' => "6\n")
    end
  end

  describe 'restore' do
    let(:file) { Object.new }

    before { stub(Dude::Job::StateFile).new(path) { file } }

    it 'merges the color, label and origin, and writes the order' do
      changes = {
        'color' => 'green', 'cwd' => '/made/label',
        'originCwd' => '/made/origin'
      }
      mock(file).merge(changes)
      sut.restore(
        'color' => 'green', 'label' => '/made/label',
        'originCwd' => '/made/origin', 'order' => '6'
      )
      expect(files[order_path]).to eq('6')
    end

    it 'merges nothing and writes no order for an old row' do
      mock(file).merge({})
      sut.restore('id' => '1a2b3c4d', 'cwd' => '/fixture')
      expect(files).to be_empty
    end

    it 'merges only the label and writes no order for a row with neither' do
      changes = { 'cwd' => '/made/label' }
      mock(file).merge(changes)
      sut.restore('label' => '/made/label')
      expect(files).to be_empty
    end
  end
end
