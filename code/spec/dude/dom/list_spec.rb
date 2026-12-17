require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/list'

describe Dude::Dom::List do
  include RR::DSL

  let(:sut) { described_class.new(registry, store) }
  let(:registry) { Object.new }
  let(:store) { Object.new }
  let(:doms) do
    [
      {
        'name' => 'beta',
        'label' => "~/dom/beta🏝\uFE0F",
        'path' => '/home/user/dom/beta'
      },
      {
        'name' => 'alpha',
        'label' => '~/dom/alpha🅰',
        'path' => '/home/user/dom/alpha',
        'don' => 'alpha'
      }
    ]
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
    stub(store).load { doms }
    stub(registry).roster { silos }
  end

  describe '#call' do
    it 'lists each dom in saved order' do
      expect(sut.call.lines.map { |line| line[/\S+/] }).to eq(%w[beta alpha])
    end

    it 'counts the silos of each dom, forks included' do
      expect(sut.call.lines.map { |line| line.split[2] }).to eq(%w[0 2])
    end

    it 'shows a dash for a dom with no don' do
      expect(sut.call.lines.first.split[1]).to eq('-')
    end

    it 'puts the label last, even one with U+FE0F' do
      labels = sut.call.lines.map { |line| line.split.last }
      expect(labels).to eq(["~/dom/beta🏝\uFE0F", '~/dom/alpha🅰'])
    end

    it 'aligns the ASCII columns when a label has U+FE0F' do
      expect(sut.call.lines.map { |line| line.index(/\d/) }.uniq.size).to eq(1)
    end
  end
end
