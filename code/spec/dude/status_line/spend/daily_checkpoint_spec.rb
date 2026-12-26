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
  let(:written) { [] }
  let(:saved) { JSON.parse(written.last) }

  before do
    stub(File).exist?(path) { !file.nil? }
    stub(File).read(path) { text }
    stub(File).write(tmp, is_a(String)) { |_, data| written << data }
    stub(File).rename(tmp, path)
  end

  describe '#read' do
    it 'returns empty hash when no file' do
      expect(sut.read).to eq({})
    end

    context 'with checkpoint data' do
      let(:file) do
        { 'spent' => 42, 'date' => '2026-06-03', 'color' => 'green' }
      end

      it 'returns spent and date only' do
        expect(sut.read).to eq({ spent: 42, date: '2026-06-03' })
      end
    end

    context 'with only spent' do
      let(:file) { { 'spent' => 7 } }

      it 'returns only the key in the file' do
        expect(sut.read).to eq({ spent: 7 })
      end
    end

    context 'with only a date' do
      let(:file) { { 'date' => '2026-06-03' } }

      it 'returns only the key in the file' do
        expect(sut.read).to eq({ date: '2026-06-03' })
      end
    end

    context 'with corrupted JSON' do
      let(:file) { {} }
      let(:text) { 'invalid json' }

      it 'returns empty hash' do
        expect(sut.read).to eq({})
      end
    end

    context 'with lock values in the file' do
      let(:file) { locked }
      let(:wanted) do
        {
          spent: 100, date: '2026-06-15',
          month_spend_at_day_start: 500, days_left: 16
        }
      end

      it 'reads the checkpoint and the lock values' do
        expect(sut.read).to eq(wanted)
      end
    end
  end

  describe '#write' do
    context 'with no file' do
      before { sut.write(spent: 10, date: '2026-06-03') }

      it 'writes the checkpoint' do
        expect(saved).to eq({ 'spent' => 10, 'date' => '2026-06-03' })
      end
    end

    context 'with no file, in order' do
      let(:save) { sut.write(spent: 10, date: '2026-06-03') }

      before do
        mock(File).write(tmp, is_a(String)).ordered
        mock(File).rename(tmp, path).ordered
      end

      it('writes to tmp, then renames') { save }
    end

    context 'with a file' do
      let(:file) { { 'color' => 'green', 'other' => 'value' } }
      let(:wanted) do
        {
          'color' => 'green', 'other' => 'value',
          'spent' => 15, 'date' => '2026-06-04'
        }
      end

      before { sut.write(spent: 15, date: '2026-06-04') }

      it 'keeps other keys and writes the checkpoint' do
        expect(saved).to eq(wanted)
      end
    end

    context 'with an old checkpoint' do
      let(:file) { { 'spent' => 5, 'date' => '2026-06-02' } }

      before { sut.write(spent: 20, date: '2026-06-03') }

      it 'overwrites the checkpoint' do
        expect(saved).to eq({ 'spent' => 20, 'date' => '2026-06-03' })
      end
    end

    context 'with old lock values in the file' do
      let(:file) { locked }
      let(:wanted) do
        {
          'spent' => 150, 'date' => '2026-06-16',
          'month_spend_at_day_start' => 480, 'days_left' => 15
        }
      end

      before do
        sut.write(
          spent: 150, date: '2026-06-16',
          month_spend_at_day_start: 480, days_left: 15
        )
      end

      it 'takes fresh lock values on new day' do
        expect(saved).to eq(wanted)
      end
    end

    context 'with new lock values' do
      let(:wanted) do
        {
          'spent' => 75, 'date' => '2026-06-15',
          'month_spend_at_day_start' => 500, 'days_left' => 16
        }
      end

      before { sut.write(spent: 75, date: '2026-06-15', **lock) }

      it 'writes the checkpoint with lock values' do
        expect(saved).to eq(wanted)
      end
    end

    context 'without lock values' do
      before { sut.write(spent: 90, date: '2026-06-15') }

      it 'omits lock values' do
        expect(saved).to eq({ 'spent' => 90, 'date' => '2026-06-15' })
      end
    end

    context 'with no path given' do
      let(:sut) { described_class.new }

      before do
        stub(Dir).home { '/home/dude' }
        sut.write(spent: 5, date: '2026-06-03')
      end

      it 'writes the default status file' do
        expect(saved).to eq({ 'spent' => 5, 'date' => '2026-06-03' })
      end
    end
  end
end
