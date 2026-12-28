require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion/limits'

describe Dude::Minion::Limits do
  subject(:limit) { described_class.new(timeout).of(name, dom) }

  let(:timeout) {
    { 'default' => 7, 'dudes' => { 'otter' => 3 }, 'doms' => { 'fig' => 10 } }
  }
  let(:name) { 'otter' }
  let(:dom) { 'fig' }

  it('is the time of the dude') { expect(limit).to eq [3, 'otter'] }

  context 'with a dude of no time' do
    let(:name) { 'crow' }

    it('is the time of the dom') { expect(limit).to eq [10, 'dom fig'] }

    context 'with no dom' do
      let(:dom) { nil }

      it('is the default') { expect(limit).to eq [7, 'default'] }
    end

    context 'with a dom of no time' do
      let(:dom) { 'plum' }

      it('is the default') { expect(limit).to eq [7, 'default'] }
    end
  end

  context 'with no timeout' do
    let(:timeout) { nil }
    let(:name) { 'crow' }

    it('is 5 minutes') { expect(limit).to eq [5, 'default'] }
  end

  context 'with no default' do
    let(:timeout) { { 'doms' => {} } }
    let(:name) { 'crow' }

    it('is 5 minutes') { expect(limit).to eq [5, 'default'] }
  end
end
