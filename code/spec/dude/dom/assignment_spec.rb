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

    it 'skips a dom with no path and takes the dom that holds the cwd' do
      doms.unshift({ 'name' => 'pine' })
      expect(sut.dom_of(row('x', '/home/user/dom/alpha/src'))).to eq('alpha')
    end

    it 'takes no dom for a cwd when every dom has no path' do
      doms.replace([{ 'name' => 'pine' }])
      expect(sut.dom_of(row('x', '/home/user/elsewhere'))).to be_nil
    end

    it 'takes no dom when neither name nor cwd matches a path boundary' do
      expect(sut.dom_of(row('gamma', '/home/user/dom/alphax'))).to be_nil
    end

    it 'takes no dom when the name only starts with a dom name' do
      expect(sut.dom_of(row('alphax'))).to be_nil
    end

    it 'takes the dom of a fork whose base is a dom after the split' do
      expect(sut.dom_of(row('alpha ⑂ beta.x'))).to eq('alpha')
    end

    context 'when the cwd is a symlink' do
      before do
        stub(File).realpath('/home/user/link/src') do
          '/home/user/dom/alpha/src'
        end
      end

      it 'resolves it to its real path under the dom' do
        expect(sut.dom_of(row('x', '/home/user/link/src'))).to eq('alpha')
      end
    end

    context 'when a dom path is a symlink' do
      before do
        stub(File).realpath('/home/user/dom/alpha') { '/mnt/real/alpha' }
      end

      it 'resolves it to its real path' do
        expect(sut.dom_of(row('x', '/mnt/real/alpha/src'))).to eq('alpha')
      end
    end

    context 'when a path cannot be resolved' do
      before { stub(File).realpath { raise Errno::ENOENT } }

      it 'keeps the path and still matches its dom' do
        expect(sut.dom_of(row('x', '/home/user/dom/beta/src'))).to eq('beta')
      end
    end

    context 'when a path fails to resolve with a system error' do
      before { stub(File).realpath { raise Errno::ENOTDIR } }

      it 'keeps the path and still matches its dom' do
        expect(sut.dom_of(row('x', '/home/user/dom/beta/src'))).to eq('beta')
      end
    end
  end
end
