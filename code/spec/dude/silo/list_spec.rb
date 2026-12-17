require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/list'

describe Dude::Silo::List do
  include RR::DSL

  let(:sut) { described_class.new(registry) }
  let(:registry) { Object.new }
  let(:dom_list) { Object.new }
  let(:dom_lines) { "alpha  1  3  ~/dom/alpha\nbeta  -  0  ~/dom/beta" }
  let(:doms) do
    {
      'alpha' => { 'label' => '~/dom/alpha' },
      'beta' => { 'label' => '~/dom/beta' }
    }
  end
  let(:silos) do
    {
      'alpha.one' => { 'dom' => 'alpha', 'role' => 'first role' },
      'alpha.one ⑂ fork' => { 'dom' => 'alpha', 'role' => 'fork role' },
      'alpha.two' => { 'dom' => 'alpha', 'role' => 'second role' }
    }
  end

  before do
    stub(Dude::Dom::List).new { dom_list }
    stub(dom_list).call { dom_lines }
    stub(registry).doms { doms }
    stub(registry).roster { silos }
  end

  describe '#call' do
    it 'prints each dom line, then its silos with forks under their silo' do
      expected = [
        'alpha  1  3  ~/dom/alpha',
        '  alpha.one  first role',
        '    alpha.one ⑂ fork  fork role',
        '  alpha.two  second role',
        'beta  -  0  ~/dom/beta'
      ]
      expect(sut.call.split("\n")).to eq(expected)
    end
  end
end
