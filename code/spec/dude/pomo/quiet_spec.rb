require_relative '../../spec_helper'
require 'dude/pomo/quiet'

describe Dude::Pomo::Quiet do
  def at(hour, min = 0, sec = 0)
    described_class.new(Time.local(2026, 12, 25, hour, min, sec).to_i)
  end

  it 'is not lunch at 11:59:59' do
    expect(at(11, 59, 59).lunch?).to be(false)
  end

  it 'is lunch at 12:00:00' do
    expect(at(12).lunch?).to be(true)
  end

  it 'is lunch at 12:59:59' do
    expect(at(12, 59, 59).lunch?).to be(true)
  end

  it 'is neither lunch nor evening at 13:00:00' do
    expect([at(13).lunch?, at(13).evening?]).to eq([false, false])
  end

  it 'is not evening at 16:19:59' do
    expect(at(16, 19, 59).evening?).to be(false)
  end

  it 'is evening at 16:20:00' do
    expect(at(16, 20).evening?).to be(true)
  end

  it 'is evening at 17:05' do
    expect(at(17, 5).evening?).to be(true)
  end

  it 'is evening at 23:59' do
    expect(at(23, 59).evening?).to be(true)
  end

  it 'ends lunch at 13:00 of the same day' do
    expect(at(12, 10).lunch_end).to eq(Time.local(2026, 12, 25, 13).to_i)
  end
end
