require_relative '../../../spec_helper'
require 'dude/status_line/spend/daily_checkpoint'

describe Dude::StatusLine::Spend::DailyCheckpoint do
  include RR::DSL
  let(:path) { '/home/dude/.claude/status.json' }
  let(:tmp) { path + '.tmp' }
  let(:sut) { described_class.new(path) }
  let(:file) { nil }
  let(:text) { JSON.generate(file) }
  let(:locked) do
    {
      'spent' => 100, 'date' => '2026-06-15',
      'month_spend_at_day_start' => 500, 'days_left' => 16
    }
  end
  let(:lock) { { month_spend_at_day_start: 500, days_left: 16 } }

  before do
    stub(File).exist?(path) { !file.nil? }
    stub(File).read(path) { text }
  end

  describe '#read' do
    subject(:read) { sut.read }

    it('returns empty hash when no file') { expect(read).to eq({}) }

    context 'with checkpoint data' do
      let(:file) do
        { 'spent' => 42, 'date' => '2026-06-03', 'color' => 'green' }
      end
      let(:wanted) { { spent: 42, date: '2026-06-03' } }

      it('returns spent and date only') { expect(read).to eq(wanted) }
    end

    context 'with only spent' do
      let(:file) { { 'spent' => 7 } }
      let(:wanted) { { spent: 7 } }

      it('returns only spent') { expect(read).to eq(wanted) }
    end

    context 'with only a date' do
      let(:file) { { 'date' => '2026-06-03' } }
      let(:wanted) { { date: '2026-06-03' } }

      it('returns only the date') { expect(read).to eq(wanted) }
    end

    context 'with lock values in the file' do
      let(:file) { locked }
      let(:wanted) do
        {
          spent: 100, date: '2026-06-15',
          month_spend_at_day_start: 500, days_left: 16
        }
      end

      it('reads all four values') { expect(read).to eq(wanted) }
    end
  end

  describe '#write' do
    subject(:write_now) { sut.write(spent: 10, date: '2026-06-03') }

    def saves(data)
      mock(File).write(tmp, JSON.generate(data))
      mock(File).rename(tmp, path)
    end

    context 'with no file' do
      let(:wanted) { { 'spent' => 10, 'date' => '2026-06-03' } }

      before do
        dont_allow(File).read.with_any_args
        saves(wanted)
      end

      it('writes the checkpoint') { write_now }
    end

    context 'with no file, in order' do
      let(:wanted) { { 'spent' => 10, 'date' => '2026-06-03' } }

      before do
        dont_allow(File).read.with_any_args
        mock(File).write(tmp, JSON.generate(wanted)).ordered
        mock(File).rename(tmp, path).ordered
      end

      it('writes to tmp, then renames') { write_now }
    end

    context 'with a file' do
      let(:file) { { 'color' => 'green', 'other' => 'value' } }
      let(:wanted) do
        {
          'color' => 'green', 'other' => 'value',
          'spent' => 15, 'date' => '2026-06-04'
        }
      end

      subject(:write_now) { sut.write(spent: 15, date: '2026-06-04') }

      before { saves(wanted) }

      it('keeps other keys and writes the checkpoint') { write_now }
    end

    context 'with an old checkpoint' do
      let(:file) { { 'spent' => 5, 'date' => '2026-06-02' } }
      let(:wanted) { { 'spent' => 20, 'date' => '2026-06-03' } }

      subject(:write_now) { sut.write(spent: 20, date: '2026-06-03') }

      before { saves(wanted) }

      it('overwrites the checkpoint') { write_now }
    end

    context 'with old lock values in the file' do
      let(:file) { locked }
      let(:wanted) do
        {
          'spent' => 150, 'date' => '2026-06-16',
          'month_spend_at_day_start' => 480, 'days_left' => 15
        }
      end

      subject(:write_now) do
        sut.write(
          spent: 150, date: '2026-06-16',
          month_spend_at_day_start: 480, days_left: 15
        )
      end

      before { saves(wanted) }

      it('takes fresh lock values on new day') { write_now }
    end

    context 'with new lock values' do
      let(:wanted) do
        {
          'spent' => 75, 'date' => '2026-06-15',
          'month_spend_at_day_start' => 500, 'days_left' => 16
        }
      end

      subject(:write_now) { sut.write(spent: 75, date: '2026-06-15', **lock) }

      before do
        dont_allow(File).read.with_any_args
        saves(wanted)
      end

      it('writes the checkpoint with lock values') { write_now }
    end

    context 'without lock values' do
      let(:wanted) { { 'spent' => 90, 'date' => '2026-06-15' } }

      subject(:write_now) { sut.write(spent: 90, date: '2026-06-15') }

      before do
        dont_allow(File).read.with_any_args
        saves(wanted)
      end

      it('omits lock values') { write_now }
    end

    context 'with no path given' do
      let(:sut) { described_class.new }
      let(:wanted) { { 'spent' => 5, 'date' => '2026-06-03' } }

      subject(:write_now) { sut.write(spent: 5, date: '2026-06-03') }

      before do
        stub(Dir).home { '/home/dude' }
        dont_allow(File).read.with_any_args
        saves(wanted)
      end

      it('writes the default status file') { write_now }
    end
  end
end
