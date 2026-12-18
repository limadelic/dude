require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/list'

describe Dude::Dom::List do
  include RR::DSL

  let(:sut) { described_class.new(registry, store, agents) }
  let(:registry) { Object.new }
  let(:store) { Object.new }
  let(:agents) { Object.new }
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
  let(:live) do
    [
      { 'name' => 'alpha.one', 'cwd' => '/home/user/elsewhere' },
      { 'name' => 'alpha ⑂ fork', 'cwd' => '/home/user/elsewhere' },
      { 'name' => 'gamma', 'cwd' => '/home/user/elsewhere' }
    ]
  end

  before do
    stub(File).realpath { |path| path }
    stub(store).load { doms }
    stub(agents).rows { live }
  end

  describe '#call' do
    it 'lists each dom in saved order' do
      expect(sut.call.lines.map { |line| line[/\S+/] }).to eq(%w[beta alpha])
    end

    it 'counts the live rows of each dom, forks included' do
      expect(sut.call.lines.map { |line| line.split[2] }).to eq(%w[0 2])
    end

    it 'counts the rows it is given without reading its own' do
      dont_allow(agents).rows
      expect(sut.call(live.first(1)).lines.map { |line| line.split[2] })
        .to eq(%w[0 1])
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
