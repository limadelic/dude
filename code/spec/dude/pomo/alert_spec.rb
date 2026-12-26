require_relative '../../spec_helper'
require 'dude/pomo/alert'

describe Dude::Pomo::Alert do
  include RR::DSL

  let(:calls) { [] }
  let(:shown) { [] }
  let(:work) { Object.new }
  let(:brk) { Object.new }
  let(:long) { Object.new }

  before do
    stub(work).label { 'work' }
    stub(brk).label { 'break' }
    stub(long).label { 'long break' }
    stub(Dude::Child).capture2 do |*argv|
      calls << argv.first
      shown << argv.last
    end
  end

  it 'plays the sound, then shows the dialog' do
    described_class.new.ring(work)
    expect(calls).to eq(['afplay', 'osascript'])
  end

  it 'leaves the sound out when sound is off' do
    described_class.new(sound: false).ring(work)
    expect(calls).to eq(['osascript'])
  end

  it 'leaves the dialog out when msg is off' do
    described_class.new(msg: false).ring(work)
    expect(calls).to eq(['afplay'])
  end

  it 'calls nothing when both are off' do
    described_class.new(sound: false, msg: false).ring(work)
    expect(calls).to eq([])
  end

  it 'shows a break text after work' do
    described_class.new(sound: false).ring(work)
    expect(described_class::BREAK_MSGS.any? { |w| shown.last.include?(w) })
      .to be(true)
  end

  it 'shows a work text after a break' do
    described_class.new(sound: false).ring(brk)
    expect(described_class::WORK_MSGS.any? { |w| shown.last.include?(w) })
      .to be(true)
  end

  it 'shows a work text after a long break' do
    described_class.new(sound: false).ring(long)
    expect(described_class::WORK_MSGS.any? { |w| shown.last.include?(w) })
      .to be(true)
  end

  it 'gives up after 300 seconds' do
    described_class.new(sound: false).ring(work)
    expect(shown.last).to include('giving up after 300')
  end
end
