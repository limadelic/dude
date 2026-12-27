require_relative '../../spec_helper'
require 'dude/pomo/alert'

describe Dude::Pomo::Alert do
  include RR::DSL

  let(:pick) { Object.new }
  let(:alert) { described_class.new(%w[-sound], pick: pick) }
  let(:work) { phase('work') }

  before { stub(pick).call { |texts| texts.first } }

  def phase(label)
    Object.new.tap { |obj| stub(obj).break? { label != 'work' } }
  end

  {
    [] => %w[afplay osascript],
    %w[-sound] => %w[osascript],
    %w[-msg] => %w[afplay],
    %w[-sound -msg] => []
  }.each do |flags, names|
    it "runs #{names} with the flags #{flags}" do
      expect(described_class.new(flags).calls(work).map(&:first)).to eq names
    end
  end

  {
    'work' => 'REFRESH 🔋',
    'break' => 'FOCUS 🎯',
    'long break' => 'FOCUS 🎯'
  }.each do |label, text|
    it "shows the first text of #{label} alert as #{text}" do
      expect(alert.calls(phase(label)).last.last).to include("TIME TO #{text}")
    end
  end

  it 'shows the title of the pomo' do
    expect(alert.calls(work).last.last).to include('with title "🍅  POMO"')
  end

  it 'gives up after 300 seconds' do
    expect(alert.calls(work).last.last).to include('giving up after 300')
  end

  context 'with the sound to the child' do
    before do
      mock(Dude::Launch::Child)
        .capture2('afplay', '/System/Library/Sounds/Glass.aiff')
    end

    it 'hands the sound to the child' do
      described_class.new(%w[-msg]).ring(work)
    end
  end
end
