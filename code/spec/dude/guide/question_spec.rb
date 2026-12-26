require 'dude/guide/question'

RSpec.describe Dude::Guide::Question do
  let(:question) { described_class.new(-> { @now }) }
  let!(:code) do
    @now = 5
    question.ask('dude new', 'text')
  end

  it 'gives the text one time' do
    expect(question.take('dude new', code)).to eq 'text'
    expect(question.take('dude new', code)).to be_nil
  end

  it 'is good for one minute' do
    @now = 65
    expect(question.take('dude new', code)).to eq 'text'
  end

  it 'is over after one minute' do
    @now = 65.1
    expect(question.take('dude new', code)).to be_nil
    @now = 5
    expect(question.take('dude new', code)).to be_nil
  end

  it 'spends the code of another line' do
    expect(question.take('dude new walter', code)).to be_nil
    expect(question.take('dude new', code)).to be_nil
  end

  it 'keeps the open question when the code is unknown' do
    expect(question.take('dude new', 'x')).to be_nil
    expect(question.take('dude new', code)).to eq 'text'
  end

  it 'keeps the open question when no code is sent' do
    expect(question.take('dude new', nil)).to be_nil
    expect(question.take('dude new', code)).to eq 'text'
  end

  it 'ends the old question with a new one' do
    fresh = question.ask('dude new', 'fresh')
    expect(question.take('dude new', code)).to be_nil
    expect(question.take('dude new', fresh)).to eq 'fresh'
  end

  it 'takes no code when no question is open' do
    expect(described_class.new.take('dude new', '')).to be_nil
  end
end
