require_relative '../../spec_helper'
require_relative '../../../lib/dude/pomo/pomo'

describe Dude::Pomo::Pomo do
  include RR::DSL

  let(:now) { 1_000_000 }
  let(:state) { Object.new }
  let(:reading) { ['default', now + 1500, 1] }
  let(:sut) { described_class.new(state: state, now: now) }

  before { stub(state).read { reading } }

  def strip(s)
    s.gsub(/\e\[[0-9;]*m/, '')
  end

  describe '#to_s' do
    context 'with no file' do
      let(:reading) { nil }

      it 'returns nil when no file' do
        expect(sut.to_s).to be_nil
      end
    end

    context 'when expired' do
      let(:reading) { ['default', now - 100, 1] }

      it 'returns nil when expired' do
        expect(sut.to_s).to be_nil
      end
    end

    context 'with an active default timer' do
      it 'renders the default timer as a red tomato' do
        expect(sut.to_s).to eq("\e[31m🍅 ░░░░░░░░░\e[0m")
      end

      it 'renders the default timer bar empty at the start' do
        expect(strip(sut.to_s)).to eq('🍅 ░░░░░░░░░')
      end
    end

    context 'when progress is near completion' do
      let(:reading) { ['default', now + 10, 1] }

      it 'shows progress near completion' do
        expect(strip(sut.to_s)).to eq('🍅 █████████')
      end
    end

    context 'when paused' do
      let(:reading) { ['paused', now + 100, 2] }

      it 'renders a pause as red paused text' do
        expect(sut.to_s).to eq("\e[31m🍅 paused\e[0m")
      end
    end

    context 'with an active break timer' do
      let(:reading) { ['break', now + 100, 1] }

      it 'renders the break timer as a green apple' do
        expect(sut.to_s).to eq("\e[32m🍏 ██████░░░\e[0m")
      end
    end

    context 'with a long break timer' do
      let(:reading) { ['long break', now + 100, 1] }

      it 'renders the long break as a green apple' do
        expect(sut.to_s).to eq("\e[32m🍏 ████████░\e[0m")
      end
    end

    context 'with an unknown timer type' do
      let(:reading) { ['unknown', now + 100, 1] }

      it 'renders an unknown timer type as a red tomato' do
        expect(sut.to_s).to eq("\e[31m🍅 ████████░\e[0m")
      end
    end
  end

  describe 'a long break' do
    [
      [0, '░░░░░░░░░'],
      [4, '██░░░░░░░'],
      [8, '█████░░░░'],
      [12, '███████░░']
    ].each do |min, cells|
      context "after #{min} minutes" do
        let(:reading) { ['long break', now + 900 - (min * 60), 1] }

        it "fills #{cells}" do
          expect(strip(sut.to_s)).to eq("🍏 #{cells}")
        end
      end
    end
  end

  describe 'a work session' do
    [
      [0, '░░░░░░░░░'],
      [8, '███░░░░░░'],
      [16, '██████░░░'],
      [24, '█████████']
    ].each do |min, cells|
      context "after #{min} minutes" do
        let(:reading) { ['default', now + 1500 - (min * 60), 1] }

        it "fills #{cells}" do
          expect(strip(sut.to_s)).to eq("🍅 #{cells}")
        end
      end
    end
  end

  describe 'a break' do
    [
      [0, '░░░░░░░░░'],
      [1, '██░░░░░░░'],
      [2, '████░░░░░'],
      [4, '███████░░']
    ].each do |min, cells|
      context "after #{min} minutes" do
        let(:reading) { ['break', now + 300 - (min * 60), 1] }

        it "fills #{cells}" do
          expect(strip(sut.to_s)).to eq("🍏 #{cells}")
        end
      end
    end
  end

  describe 'defaults' do
    context 'without a state' do
      before { stub(Dude::Pomo::State).new { state } }

      it 'reads the state it builds by default' do
        expect(strip(described_class.new(now: now).to_s)).to eq('🍅 ░░░░░░░░░')
      end
    end

    context 'without a clock' do
      let(:reading) { ['default', now - 100, 1] }

      before { stub(Time).now { Time.at(now) } }

      it 'takes the time from the clock by default' do
        expect(described_class.new(state: state).to_s).to be_nil
      end
    end
  end
end
