require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/assignment'

describe Dude::Dom::Assignment do
  include RR::DSL

  let(:sut) { described_class.new(doms) }
  let(:doms) do
    [
      { 'name' => 'alpha', 'path' => '/home/user/dom/alpha' },
      { 'name' => 'beta', 'path' => '/home/user/dom/beta' }
    ]
  end

  before { stub(File).realpath { |path| path } }

  describe '#dom_of' do
    def row(name, cwd = '/home/user/elsewhere')
      { 'name' => name, 'cwd' => cwd }
    end

    it 'takes the dom named by the row over the dom of its cwd' do
      expect(sut.dom_of(row('beta', '/home/user/dom/alpha'))).to eq('beta')
    end

    it 'takes the dom of a fork by its base name' do
      expect(sut.dom_of(row('beta.kent ⑂ feature'))).to eq('beta')
    end

    it 'takes the dom of the longest path that holds the cwd' do
      doms.unshift({ 'name' => 'root', 'path' => '/home/user/dom' })
      expect(sut.dom_of(row('x', '/home/user/dom/alpha/src'))).to eq('alpha')
    end

    it 'takes the first dom in order when two share a path' do
      doms.replace(
        [
          { 'name' => 'first', 'path' => '/home/user/dom/shared' },
          { 'name' => 'second', 'path' => '/home/user/dom/shared' }
        ]
      )
      expect(sut.dom_of(row('x', '/home/user/dom/shared/src'))).to eq('first')
    end

    it 'takes no dom when neither name nor cwd matches a path boundary' do
      expect(sut.dom_of(row('gamma', '/home/user/dom/alphax'))).to be_nil
    end

    it 'keeps a path that cannot be resolved and still matches its dom' do
      stub(File).realpath { raise Errno::ENOENT }
      expect(sut.dom_of(row('x', '/home/user/dom/beta/src'))).to eq('beta')
    end
  end
end
