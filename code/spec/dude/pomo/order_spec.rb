require_relative '../../spec_helper'
require 'dude/pomo/order'

describe Dude::Pomo::Order do
  ORDER = Dude::Pomo::Order
  let(:typed) { ORDER.new(%w[-msg -sound]) }

  {
    [] => 'work',
    %w[work] => 'work',
    %w[break] => 'break',
    %w[long break] => 'long break',
    %w[-sound break] => 'break',
    %w[break -msg] => 'break',
    %w[long break -msg] => 'long break'
  }.each do |words, label|
    it("label of #{words}") { expect(ORDER.new(words).label).to eq label }
  end

  {
    [] => true,
    %w[-sound] => false,
    %w[-msg] => true,
    %w[-sound -msg] => false
  }.each do |words, sound|
    it("sound of #{words}") { expect(ORDER.new(words).sound?).to eq sound }
  end

  {
    [] => true,
    %w[-sound] => true,
    %w[-msg] => false,
    %w[-sound -msg] => false
  }.each do |words, msg|
    it("msg of #{words}") { expect(ORDER.new(words).msg?).to eq msg }
  end

  it('keeps the flag order') { expect(typed.flags).to eq %w[-msg -sound] }

  {
    %w[-sound break] => nil,
    [] => nil,
    %w[-gecko] => '-gecko',
    %w[sideways] => 'sideways'
  }.each do |words, bad|
    it("unknown of #{words}") { expect(ORDER.new(words).unknown).to eq bad }
  end

  it('gives the error with the usage') do
    expect(ORDER.new(%w[sideways]).error)
      .to eq "ERROR: pomo does not know sideways\n#{ORDER::USAGE}"
  end
end
