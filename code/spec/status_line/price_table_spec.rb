require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/price_table'

describe Dude::StatusLine::PriceTable do
  include RR::DSL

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

  let(:sut) { Dude::StatusLine::PriceTable.new(rates) }
  let(:opus) { 'claude-opus-4-6' }
  let(:unknown) { 'claude-unknown-model' }
  let(:warning) { output(/Unknown model: #{unknown}/).to_stderr }
  let(:input_only) { { 'input_tokens' => 1_000_000 } }
  let(:both) { { 'input_tokens' => 1_000_000, 'output_tokens' => 1_000_000 } }
  let(:halves) { { 'input_tokens' => 500_000, 'output_tokens' => 500_000 } }

  let(:every) do
    {
      'input_tokens' => 1_000_000,
      'output_tokens' => 1_000_000,
      'cache_creation_input_tokens' => 1_000_000,
      'cache_read_input_tokens' => 1_000_000
    }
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
    it('sums all token types') { expect(sut.cost(opus, every)).to eq(36.75) }
    it('uses opus for unknown') { expect(sut.cost(unknown, both)).to eq(30.0) }
    it('logs the model id') { expect { sut.cost(unknown, {}) }.to warning }
    it('missing is zero') { expect(sut.cost(opus, input_only)).to eq(5.0) }
    it('first family') { expect(sut.cost('sonnet-opus', both)).to eq(30.0) }
    it('handles empty usage') { expect(sut.cost(opus, {})).to eq(0.0) }
    it('prices fractions') { expect(sut.cost(opus, halves)).to eq(15.0) }
  end

  describe 'the default rates' do
    let(:rate_file) { Object.new }

    before do
      mock(Dude::StatusLine::RateFile).new { rate_file }
      mock(rate_file).read { rates }
    end

    let(:cost) { described_class.new.cost(opus, input_only) }

    it('come from the rate file') { expect(cost).to eq(5.0) }
  end
end
