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

  it 'shows the first break text after work' do
    expect(alert.calls('work').last.last).to include('TIME TO REFRESH 🔋')
  end

  it 'shows the first work text after a break' do
    expect(alert.calls('break').last.last).to include('TIME TO FOCUS 🎯')
  end

  it 'shows the first work text after a long break' do
    expect(alert.calls('long break').last.last).to include('TIME TO FOCUS 🎯')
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
