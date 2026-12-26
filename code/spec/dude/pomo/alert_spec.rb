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

  {
    [] => %w[afplay osascript],
    %w[-sound] => %w[osascript],
    %w[-msg] => %w[afplay],
    %w[-sound -msg] => []
  }.each do |flags, played|
    it("calls #{played} with the flags #{flags}") do
      described_class.new(flags).ring(work)
      expect(calls).to eq played
    end
  end

  it 'shows a break text after work' do
    described_class.new(%w[-sound]).ring(work)
    expect(described_class::BREAK_MSGS.any? { |w| shown.last.include?(w) })
      .to be(true)
  end

  it 'shows a work text after a break' do
    described_class.new(%w[-sound]).ring(brk)
    expect(described_class::WORK_MSGS.any? { |w| shown.last.include?(w) })
      .to be(true)
  end

  it 'shows a work text after a long break' do
    described_class.new(%w[-sound]).ring(long)
    expect(described_class::WORK_MSGS.any? { |w| shown.last.include?(w) })
      .to be(true)
  end

  it 'gives up after 300 seconds' do
    described_class.new(%w[-sound]).ring(work)
    expect(shown.last).to include('giving up after 300')
  end
end
