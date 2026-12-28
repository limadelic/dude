require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/price_table'

module Dude
  module StatusLine
    describe PriceTable do
      let(:rates) do
        {
          'opus' => {
            'input' => 5,
            'output' => 25,
            'cache_creation' => 6.25,
            'cache_read' => 0.5
          },
          'sonnet' => {
            'input' => 3,
            'output' => 15,
            'cache_creation' => 3.75,
            'cache_read' => 0.3
          },
          'haiku' => {
            'input' => 1,
            'output' => 5,
            'cache_creation' => 1.25,
            'cache_read' => 0.1
          }
        }
      end

      let(:rate_file) { Object.new }
      let(:sut) { described_class.new }
      let(:opus) { 'claude-opus-4-6' }
      let(:unknown) { 'claude-unknown-model' }
      let(:input_only) { { 'input_tokens' => 1_000_000 } }
      let(:both) do
        { 'input_tokens' => 1_000_000, 'output_tokens' => 1_000_000 }
      end
      let(:halves) { { 'input_tokens' => 500_000, 'output_tokens' => 500_000 } }

      let(:every) do
        {
          'input_tokens' => 1_000_000,
          'output_tokens' => 1_000_000,
          'cache_creation_input_tokens' => 1_000_000,
          'cache_read_input_tokens' => 1_000_000
        }
      end

      before do
        mock(RateFile).new.with_no_args { rate_file }
        mock(rate_file).read.with_no_args { rates }
      end

      describe '#cost' do
        [
          ['opus input', 'opus', 'input_tokens', 5],
          ['opus output', 'opus', 'output_tokens', 25],
          ['opus cache write', 'opus', 'cache_creation_input_tokens', 6.25],
          ['opus cache read', 'opus', 'cache_read_input_tokens', 0.5],
          ['sonnet input', 'sonnet', 'input_tokens', 3],
          ['sonnet output', 'sonnet', 'output_tokens', 15],
          ['sonnet cache write', 'sonnet', 'cache_creation_input_tokens', 3.75],
          ['sonnet cache read', 'sonnet', 'cache_read_input_tokens', 0.3],
          ['haiku input', 'haiku', 'input_tokens', 1],
          ['haiku output', 'haiku', 'output_tokens', 5],
          ['haiku cache write', 'haiku', 'cache_creation_input_tokens', 1.25],
          ['haiku cache read', 'haiku', 'cache_read_input_tokens', 0.1]
        ].each do |name, family, token, wanted|
          model = "claude-#{family}-4-6"
          it(name) { expect(sut.cost(model, token => 1_000_000)).to eq(wanted) }
        end

        it('sums input and output') { expect(sut.cost(opus, both)).to eq(30.0) }
        it('sums all token types') do
          expect(sut.cost(opus, every)).to eq(36.75)
        end
        it('missing is zero') { expect(sut.cost(opus, input_only)).to eq(5.0) }
        it('handles empty usage') { expect(sut.cost(opus, {})).to eq(0.0) }
        it('prices fractions') { expect(sut.cost(opus, halves)).to eq(15.0) }

        context 'with an unknown model' do
          before { mock(terminal).warn("Unknown model: #{unknown}") }

          it('uses opus for unknown') do
            expect(sut.cost(unknown, both)).to eq 30.0
          end
          it('logs the model id') { sut.cost(unknown, {}) }
        end
      end
    end
  end
end
