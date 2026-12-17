require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/list'

describe Dude::Silo::List do
  include RR::DSL

  let(:sut) { described_class.new(registry) }
  let(:registry) { Object.new }
  let(:dom_list) { Object.new }
  let(:dom_lines) { "beta  -  1  ~/dom/beta\nalpha  1  5  ~/dom/alpha" }
  let(:doms) do
    {
      'beta' => { 'label' => '~/dom/beta' },
      'alpha' => { 'label' => '~/dom/alpha' }
    }
  end
  let(:silos) do
    {
      'beta.one' => { 'dom' => 'beta', 'role' => 'beta role' },
      'alpha.two' => { 'dom' => 'alpha', 'role' => 'second role' },
      'alpha.one' => { 'dom' => 'alpha', 'role' => 'first role' },
      'alpha.one ⑂ fork' => { 'dom' => 'alpha', 'role' => 'fork role' },
      'alpha.bare' => { 'dom' => 'alpha' },
      'al' => { 'dom' => 'alpha', 'role' => 'prefix role' },
      'alpha ⑂ x' => { 'dom' => 'alpha', 'role' => 'orphan role' }
    }
  end

  before do
    stub(Dude::Dom::List).new { dom_list }
    stub(dom_list).call { dom_lines }
    stub(registry).load
    stub(registry).doms { doms }
    stub(registry).roster { silos }
  end

  describe '#call' do
    it 'prints each dom in registry order, then its silos in roster order' do
      expected = [
        'beta  -  1  ~/dom/beta',
        '  beta.one  beta role',
        'alpha  1  5  ~/dom/alpha',
        '  alpha.two  second role',
        '  alpha.one  first role',
        '    alpha.one ⑂ fork  fork role',
        '  alpha.bare',
        '  al  prefix role',
        '  alpha ⑂ x  orphan role'
      ]
      expect(sut.call.split("\n")).to eq(expected)
    end

    it 'prints a silo with no role as the name alone' do
      expect(sut.call.split("\n")).to include('  alpha.bare')
    end

    it 'prints a fork with no parent at silo level' do
      expect(sut.call.split("\n")).to include('  alpha ⑂ x  orphan role')
    end

    it 'loads the registry itself' do
      mock(registry).load
      sut.call
      RR.verify
    end
  end
end
