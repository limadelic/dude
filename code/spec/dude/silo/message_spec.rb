require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/message'

describe Dude::Silo::Message do
  include RR::DSL

  let(:sut) { described_class.new('nag', text) }
  let(:text) { 'run CronDelete with id 146042a8' }
  let(:sent) { [] }
  let(:command) { ['zsh', '-ic', 'azor "$1" "$2"', 'azor'] }

  before do
    stub(sut).system { |*args| sent << args; true }
  end

  describe 'call' do
    it 'sends the text to the silo through azor' do
      sut.call
      expect(sent).to eq([command + ['nag', text]])
    end
  end
end
