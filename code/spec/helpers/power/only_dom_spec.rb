require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/only_dom'

describe Dude::Helpers::Power::OnlyDom do
  include RR::DSL

  it 'names the dom of dom plum rm' do
    expect(described_class.new(%w[dom plum rm]).name).to eq 'plum'
  end

  it 'names the dom of dom plum -rm' do
    expect(described_class.new(%w[dom plum -rm]).name).to eq 'plum'
  end

  it 'gives nil for two doms' do
    expect(described_class.new(%w[dom plum dom fig]).name).to be_nil
  end

  it 'gives nil for a minus dom' do
    expect(described_class.new(%w[-dom plum]).name).to be_nil
  end

  it 'gives nil for a dude' do
    expect(described_class.new(%w[@ otter]).name).to be_nil
  end

  it 'gives nil for the word dom alone' do
    expect(described_class.new(%w[dom]).name).to be_nil
  end

  let(:row) { Object.new }

  it 'gives the dom row of the dom with the registry' do
    mock(Dude::Dom::Retirement).new('plum', 'reg') { row }
    expect(described_class.new(%w[dom plum]).row('reg')).to be row
  end

  it 'gives no row for a dude' do
    expect(described_class.new(%w[@ otter]).row('reg')).to be_nil
  end
end
