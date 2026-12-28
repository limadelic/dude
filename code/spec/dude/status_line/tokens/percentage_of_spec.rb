require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/tokens/percentage'

module Dude
  module StatusLine
    module Tokens
      describe Percentage do
        let(:session) do
          { 'context_window' => { 'context_window_size' => 200_000 } }
        end

        describe '#of with compact window' do
          let(:sut) { described_class.new(session, '200000') }

          it('takes the share of the threshold') do
            expect(sut.of(83_500)).to eq(50)
          end

          it('takes zero tokens as zero') { expect(sut.of(0)).to eq(0) }

          it('caps the share at 100') { expect(sut.of(200_000)).to eq(100) }
        end

        describe '#of without compact window' do
          let(:sut) { described_class.new(session, '0') }
          let(:zero_size) do
            { 'context_window' => { 'context_window_size' => 0 } }
          end
          let(:zero) { described_class.new(zero_size, '0') }
          let(:empty) { described_class.new({}, '0') }

          it('shares the window') { expect(sut.of(86_000)).to eq(43) }

          it('rounds the share') { expect(sut.of(65_200)).to eq(33) }

          it('takes the default for zero') { expect(zero.of(50_000)).to eq(25) }

          it('takes the default window') { expect(empty.of(1000)).to eq(1) }
        end

        describe '#of with no context window and env window' do
          let(:none) { described_class.new({}, '100000') }

          it('takes the env window') { expect(none.of(50_000)).to eq(74) }
        end
      end
    end
  end
end
