require_relative '../../spec_helper'
require 'dude/pomo/alert'
require 'dude/pomo/phase'

describe Dude::Pomo::Alert do
  include RR::DSL

  let(:pick) { ->(texts) { texts.first } }
  let(:alert) { described_class.new(%w[-sound], pick: pick) }

  {
    [] => %w[afplay osascript],
    %w[-sound] => %w[osascript],
    %w[-msg] => %w[afplay],
    %w[-sound -msg] => []
  }.each do |flags, names|
    it "runs #{names} with the flags #{flags}" do
      expect(described_class.new(flags).calls('work').map(&:first)).to eq names
    end
  end

  {
    'work' => 'REFRESH 🔋',
    'break' => 'FOCUS 🎯',
    'long break' => 'FOCUS 🎯'
  }.each do |label, text|
    it "shows the first text of #{label} alert as #{text}" do
      expect(alert.calls(label).last.last).to include("TIME TO #{text}")
    end
  end

  it 'shows the title of the pomo' do
    expect(alert.calls('work').last.last).to include('with title "🍅  POMO"')
  end

  it 'gives up after 300 seconds' do
    expect(alert.calls('work').last.last).to include('giving up after 300')
  end

  it 'hands the sound to the child' do
    mock(Dude::Child).capture2('afplay', described_class::SOUND)
    described_class.new(%w[-msg]).ring(Dude::Pomo::Phase.first)
  end
end
