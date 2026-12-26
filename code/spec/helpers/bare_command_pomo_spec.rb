require_relative '../spec_helper'
require 'dude/helpers/bare_command'
require 'dude/helpers/sentence_command'
require 'dude/helpers/cli'

describe Dude::Helpers::BareCommand do
  def refused(*words)
    described_class.new(Dude::Sentence.new(['@', 'dew', *words])).refused?
  end

  context 'when pomo is followed by one word' do
    %w[on break].each do |word|
      it "refuses #{word}" do
        expect(refused('pomo', word)).to be true
      end
    end
  end

  context 'when pomo is followed by more than one word' do
    it 'sends the words' do
      expect(refused('pomo', 'is', 'closed')).to be false
    end
  end
end
