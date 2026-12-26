require_relative '../../spec_helper'
require 'dude/pomo/order'

describe Dude::Pomo::Order do
  let(:sut) { described_class }

  it 'takes no words as work' do
    expect(sut.new([]).label).to eq 'work'
  end

  it 'takes work as work' do
    expect(sut.new(%w[work]).label).to eq 'work'
  end

  it 'takes break as break' do
    expect(sut.new(%w[break]).label).to eq 'break'
  end

  it 'takes -sound break as break' do
    expect(sut.new(%w[-sound break]).label).to eq 'break'
  end

  it 'takes break -msg as break' do
    expect(sut.new(%w[break -msg]).label).to eq 'break'
  end

  it 'takes long break as long break' do
    expect(sut.new(%w[long break]).label).to eq 'long break'
  end

  it 'takes long break -msg as long break' do
    expect(sut.new(%w[long break -msg]).label).to eq 'long break'
  end

  it 'keeps the flag order' do
    expect(sut.new(%w[-msg -sound]).flags).to eq %w[-msg -sound]
  end

  it 'finds no unknown word in -sound break' do
    expect(sut.new(%w[-sound break]).unknown).to be_nil
  end

  it 'finds no unknown word in no words' do
    expect(sut.new([]).unknown).to be_nil
  end

  it 'finds -gecko as unknown' do
    expect(sut.new(%w[-gecko]).unknown).to eq '-gecko'
  end

  it 'finds sideways as unknown' do
    expect(sut.new(%w[sideways]).unknown).to eq 'sideways'
  end

  it 'gives the work phase of 25 minutes' do
    expect(sut.new([]).phase.minutes).to eq 25
  end

  it 'gives the break phase of 5 minutes' do
    expect(sut.new(%w[break]).phase.minutes).to eq 5
  end

  it 'gives the long break phase of 15 minutes' do
    expect(sut.new(%w[long break]).phase.minutes).to eq 15
  end

  it 'gives no phase for sideways' do
    expect(sut.new(%w[sideways]).phase).to be_nil
  end

  it 'gives the error with the usage' do
    expect(sut.new(%w[sideways]).error)
      .to eq "ERROR: pomo does not know sideways\n#{sut::USAGE}"
  end
end
