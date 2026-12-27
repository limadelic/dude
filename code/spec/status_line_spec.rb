require_relative 'spec_helper'
require_relative '../lib/dude/status_line/runner'
require_relative 'examples/fresh_usage_cache'
require_relative 'examples/shared'

describe Dude::StatusLine::Runner do
  include RR::DSL
  include_context 'fresh usage cache'
  include_context 'StatusLine helpers'
  include_context 'made-up home'

  let(:sut) { Dude::StatusLine::Runner.new(input) }
  let(:pomo) { Object.new }
  let(:input) { session }

  before do
    stub(pomo).to_s { nil }
    stub(Dude::Pomo::Pomo).new { pomo }
  end

  describe 'Structure and order' do
    it 'includes brain context section' do
      output = screen_of { sut.run }

      expect(strip(output)).to include('🧠')
    end

    it 'includes rate limit sun emoji' do
      output = screen_of { sut.run }

      expect(strip(output)).to include('🌞')
    end

    it 'ends the line without the dudes list' do
      dude = Object.new
      stub(dude).icon { '🎳' }
      stub(dude).messages { 0 }
      stub(dude).context { 0 }
      stub(dude).is_current? { false }
      stub(dude).is_abiding? { true }

      output = screen_of { sut.run }

      expect(strip(output)).not_to include('🎳')
    end

    it 'has context before rate limits' do
      output = screen_of { sut.run }
      stripped = strip(output)

      expect(stripped.index('🧠')).to be < stripped.index('🌞')
    end
  end

  describe 'Error handling' do
    before { stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' } }

    context 'with invalid JSON input' do
      let(:input) { 'bad' }

      it 'handles gracefully' do
        output = screen_of { sut.run }

        expect(output).not_to be_empty
      end
    end

    context 'with empty JSON' do
      let(:input) { '{}' }

      it 'handles gracefully' do
        output = screen_of { sut.run }

        expect(output).not_to be_empty
      end
    end
  end
end
