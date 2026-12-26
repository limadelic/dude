require_relative '../../spec_helper'
require_relative '../../../lib/dude/pomo/pomo'

describe Dude::Pomo::Pomo do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:future) { Time.now.to_i + 100 }
  let(:content) { "default|#{future}" }

  before do
    stub(File).exist? { true }
    stub(File).read { content }
  end

  def strip(s)
    s.gsub(/\e\[[0-9;]*m/, '')
  end

  describe '#to_s' do
    it 'returns nil when no file' do
      stub(File).exist? { false }

      expect(sut.to_s).to be_nil
    end

    it 'returns nil when expired' do
      stub(File).read { "default|#{Time.now.to_i - 100}" }

      expect(sut.to_s).to be_nil
    end

    it 'returns nil when transitioning' do
      stub(File).read { "transitioning|#{future}" }

      expect(sut.to_s).to be_nil
    end

    it 'renders active default timer with tomato' do
      stub(File).read { "default|#{Time.now.to_i + 1500}" }

      expect(sut.to_s).to include('🍅')
    end

    it 'renders active default timer with red color' do
      stub(File).read { "default|#{Time.now.to_i + 1500}" }

      expect(sut.to_s).to include("\e[31m")
    end

    it 'renders active default timer with progress bar' do
      stub(File).read { "default|#{Time.now.to_i + 1500}" }

      expect(strip(sut.to_s)).to match(/░{9}/)
    end

    it 'renders a pause as paused in red, with no bar' do
      stub(File).read { "paused|#{future}|2" }

      expect([strip(sut.to_s), sut.to_s.include?("\e[31m")])
        .to eq(
          ['🍅 paused', true]
        )
    end

    it 'renders active break timer with apple' do
      stub(File).read { "break|#{future}" }

      expect(sut.to_s).to include('🍏')
    end

    it 'renders active break timer with green color' do
      stub(File).read { "break|#{future}" }

      expect(sut.to_s).to include("\e[32m")
    end

    it 'renders long break with apple' do
      stub(File).read { "long break|#{future}" }

      expect(sut.to_s).to include('🍏')
    end

    it 'renders long break with green color' do
      stub(File).read { "long break|#{future}" }

      expect(sut.to_s).to include("\e[32m")
    end

    it 'shows progress near completion' do
      stub(File).read { "default|#{Time.now.to_i + 10}" }

      expect(strip(sut.to_s)).to match(/█+/)
    end

    it 'renders unknown timer type' do
      stub(File).read { "unknown|#{future}" }

      expect(sut.to_s).not_to be_nil
    end
  end

  describe 'a long break' do
    [
      [0, '░░░░░░░░░'],
      [4, '██░░░░░░░'],
      [8, '█████░░░░'],
      [12, '███████░░']
    ].each do |min, cells|
      it "fills #{cells} after #{min} minutes" do
        stub(File).read { "long break|#{Time.now.to_i + 900 - (min * 60)}|1" }

        expect(strip(sut.to_s)).to eq("🍏 #{cells}")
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
      it "fills #{cells} after #{min} minutes" do
        stub(File).read { "default|#{Time.now.to_i + 1500 - (min * 60)}" }

        expect(strip(sut.to_s)).to eq("🍅 #{cells}")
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
      it "fills #{cells} after #{min} minutes" do
        stub(File).read { "break|#{Time.now.to_i + 300 - (min * 60)}" }

        expect(strip(sut.to_s)).to eq("🍏 #{cells}")
      end
    end
  end
end
