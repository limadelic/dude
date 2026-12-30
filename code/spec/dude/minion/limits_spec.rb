require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion/limits'

module Dude
  describe Minion::Limits do
    subject(:limit) { described_class.new(timeout).of(name, dom) }

    let(:timeout) do
      {
        'default' => 7,
        'dudes' => { 'otter' => 3 },
        'doms' => { 'fig' => 10 }
      }
    end
    let(:name) { 'otter' }
    let(:dom) { 'fig' }

    it('is the time of the dude') { expect(limit).to eq [3, 'otter'] }

    context 'with a dom and no name' do
      let(:name) { nil }

      it('is the time of the dom') { expect(limit).to eq [10, 'dom fig'] }
    end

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

    describe '#renamed' do
      subject(:moved) do
        described_class.new(timeout).renamed('otter', 'crow')
      end

      let(:expected) { timeout.merge('dudes' => { 'crow' => 3 }) }

      it('moves the time of the dude') { expect(moved).to eq expected }

      context 'with the new name set already' do
        let(:timeout) { { 'dudes' => { 'otter' => 3, 'crow' => 9 } } }
        let(:expected) { { 'dudes' => { 'crow' => 3 } } }

        it('moves the time over') { expect(moved).to eq expected }
      end

      context 'with no time of the dude' do
        let(:timeout) { { 'dudes' => { 'wren' => 4 } } }

        it('is the same') { expect(moved).to eq timeout }
      end

      context 'with no timeout' do
        let(:timeout) { nil }

        it('is empty') { expect(moved).to eq({}) }
      end
    end

    describe '#without' do
      subject(:left) { described_class.new(timeout).without(kind, name) }

      context 'with a dude that has a time' do
        let(:kind) { :dude }
        let(:name) { 'otter' }
        let(:expected) { timeout.merge('dudes' => {}) }

        it('takes the time of the dude away') { expect(left).to eq expected }
      end

      context 'with a dom that has a time' do
        let(:kind) { :dom }
        let(:name) { 'fig' }
        let(:expected) { timeout.merge('doms' => {}) }

        it('takes the time of the dom away') { expect(left).to eq expected }
      end

      context 'with the default' do
        let(:kind) { :default }
        let(:name) { nil }
        let(:expected) { timeout.except('default') }

        it('takes the default away') { expect(left).to eq expected }
      end

      context 'with a dude of no time' do
        let(:kind) { :dude }
        let(:name) { 'crow' }

        it('is the same') { expect(left).to eq timeout }
      end
    end

    describe '#with' do
      subject(:changed) { described_class.new(timeout).with(kind, name, 9) }

      context 'with a dude of no time' do
        let(:kind) { :dude }
        let(:name) { 'crow' }
        let(:expected) do
          timeout.merge('dudes' => { 'otter' => 3, 'crow' => 9 })
        end

        it('adds the time of the dude') { expect(changed).to eq expected }
      end

      context 'with a dude that has a time' do
        let(:kind) { :dude }
        let(:name) { 'otter' }
        let(:expected) { timeout.merge('dudes' => { 'otter' => 9 }) }

        it('replaces the time of the dude') { expect(changed).to eq expected }
      end

      context 'with a dom' do
        let(:kind) { :dom }
        let(:name) { 'plum' }
        let(:expected) do
          timeout.merge('doms' => { 'fig' => 10, 'plum' => 9 })
        end

        it('adds the time of the dom') { expect(changed).to eq expected }
      end

      context 'with the default' do
        let(:kind) { :default }
        let(:name) { nil }
        let(:expected) { timeout.merge('default' => 9) }

        it('sets the default') { expect(changed).to eq expected }
      end

      context 'with a dude and no timeout' do
        let(:timeout) { nil }
        let(:kind) { :dude }
        let(:name) { 'otter' }
        let(:expected) { { 'dudes' => { 'otter' => 9 } } }

        it('adds the time of the dude') { expect(changed).to eq expected }
      end

      context 'with no timeout' do
        let(:timeout) { nil }
        let(:kind) { :default }
        let(:name) { nil }

        it('is the default only') { expect(changed).to eq('default' => 9) }
      end
    end
  end
end
