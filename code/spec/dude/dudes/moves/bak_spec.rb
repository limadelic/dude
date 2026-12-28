require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/bak'

module Dude
  module Dudes
    module Moves
      describe Bak do
        describe '.free' do
          subject(:free) { described_class.free('plum') }

          context 'when .bak is free' do
            before { stub(files).exist?('plum.bak') { false } }

            it('gives the .bak name') { expect(free).to eq('plum.bak') }
          end

          context 'when .bak is there' do
            before do
              stub(files).exist?('plum.bak') { true }
              stub(files).exist?('plum.bak2') { false }
            end

            it('gives the .bak2 name') { expect(free).to eq('plum.bak2') }
          end

          context 'when .bak and .bak2 are there' do
            before do
              stub(files).exist?('plum.bak') { true }
              stub(files).exist?('plum.bak2') { true }
              stub(files).exist?('plum.bak3') { false }
            end

            it('gives the next free number') { expect(free).to eq('plum.bak3') }
          end
        end

        describe '.aside' do
          subject(:moved) { described_class.aside('plum') }

          context 'when the file is there and .bak is free' do
            before do
              stub(files).exist?('plum') { true }
              stub(files).exist?('plum.bak') { false }
              mock(files).mv('plum', 'plum.bak')
            end

            it('moves the file to .bak') { expect(moved).to eq('plum.bak') }
          end

          context 'when the file is there and .bak is there' do
            before do
              stub(files).exist?('plum') { true }
              stub(files).exist?('plum.bak') { true }
              stub(files).exist?('plum.bak2') { false }
              dont_allow(files).mv('plum', 'plum.bak')
              mock(files).mv('plum', 'plum.bak2')
            end

            it('moves the file to .bak2') { expect(moved).to eq('plum.bak2') }
          end

          context 'when the file is not there' do
            before do
              stub(files).exist?('plum') { false }
              dont_allow(files).mv
            end

            it('moves nothing') { expect(moved).to be_nil }
          end
        end
      end
    end
  end
end
