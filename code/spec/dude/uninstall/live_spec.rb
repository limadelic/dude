require_relative '../../spec_helper'
require 'dude/uninstall/live'

module Dude
  class Uninstall
    describe Live do
      let(:child) { Shell }
      let(:command) { %w[claude agents --all --json] }
      let(:status) { Object.new }
      let(:good) { true }
      let(:out) { '[{"name":"ann"}]' }
      let(:answer) { [out, '', status] }

      before do
        stub(status).success? { good }
        stub(child).capture3(*command) { answer }
      end

      it 'has the rows of claude' do
        expect(described_class.rows).to eq([{ 'name' => 'ann' }])
      end

      context 'when claude exits non-zero' do
        let(:good) { false }

        it('has no rows') { expect(described_class.rows).to be_nil }
      end

      context 'when claude prints what is not JSON' do
        let(:out) { '{ nope' }

        it('has no rows') { expect(described_class.rows).to be_nil }
      end

      context 'when claude prints what is not a list' do
        let(:out) { '{}' }

        it('has no rows') { expect(described_class.rows).to be_nil }
      end

      context 'when claude is missing' do
        let(:answer) { nil }

        it('has no rows') { expect(described_class.rows).to be_nil }
      end
    end
  end
end
