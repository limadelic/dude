require_relative '../spec_helper'
require_relative '../../lib/dude/bar_state'

describe Dude::BarState do
  it 'maps brain to context' do
    expect(described_class.name_of('brain')).to eq('context')
  end

  it 'keeps other words' do
    expect(described_class.name_of('pomo')).to eq('pomo')
  end
end
