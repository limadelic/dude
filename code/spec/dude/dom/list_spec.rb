require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/list'

describe Dude::Dom::List do
  include RR::DSL

  let(:sut) { described_class.new(registry) }
  let(:registry) { Object.new }
  let(:doms) do
    {
      'alpha' => { 'label' => '~/dom/alpha🅰', 'don' => 'alpha' },
      'beta' => { 'label' => '~/dom/beta🅱' }
    }
  end
  let(:silos) do
    {
      'one' => { 'dom' => 'alpha' },
      'one ⑂ fork' => { 'dom' => 'alpha' },
      'two' => { 'dom' => 'gamma' }
    }
  end

  before do
    stub(registry).load
    stub(registry).doms { doms }
    stub(registry).roster { silos }
  end

  describe '#call' do
    it 'lists each dom in roster order' do
      expect(sut.call.lines.map { |line| line[/\S+/] }).to eq(%w[alpha beta])
    end

    it 'counts the silos of each dom, forks included' do
      expect(sut.call.lines.map { |line| line.split.last }).to eq(%w[2 0])
    end

    it 'shows a dash for a dom with no don' do
      expect(sut.call.lines.last.split[2]).to eq('-')
    end

    it 'aligns the columns' do
      expect(sut.call.lines.map { |line| line.index('~') }.uniq.size).to eq(1)
    end
  end
end
