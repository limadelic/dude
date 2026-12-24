require_relative 'spec_helper'
require_relative '../lib/dude/status_line/runner'
require_relative 'helpers/fresh_usage_cache'
require_relative 'examples/shared'

describe Dude::StatusLine::Runner do
  include RR::DSL
  include_context 'fresh usage cache'
  include_context 'StatusLine helpers'
  include_context 'made-up home'

  let(:sut) { Dude::StatusLine::Runner.new(session_input, activity: activity_data) }
  let(:pomo_instance) { Object.new }
  let(:session_input) { session }
  let(:activity_data) { activity }

  before do
    stub(pomo_instance).to_s { nil }
    stub(Dude::Pomo::Pomo).new { pomo_instance }
  end

  describe 'Structure and order' do
    it 'includes brain context section' do
      output = capture_output { sut.run }

      expect(strip(output)).to include('🧠')
    end

    it 'includes rate limit sun emoji' do
      output = capture_output { sut.run }

      expect(strip(output)).to include('🌞')
    end

    it 'ends the line without the dudes list' do
      dude = Object.new
      stub(dude).icon { '🎳' }
      stub(dude).messages { 0 }
      stub(dude).context { 0 }
      stub(dude).is_current? { false }
      stub(dude).is_abiding? { true }
      stub(Dude::Dudes::Dudes).new { Struct.new(:all).new([dude]) }

      output = capture_output { sut.run }

      expect(strip(output)).not_to include('🎳')
    end

    it 'has context before rate limits' do
      output = capture_output { sut.run }
      stripped = strip(output)

      expect(stripped.index('🧠')).to be < stripped.index('🌞')
    end
  end

  describe 'Error handling' do
    context 'with invalid JSON input' do
      let(:session_input) { 'bad' }

      it 'handles gracefully' do
        output = capture_output { sut.run }

        expect(output).not_to be_empty
      end
    end

    context 'with empty JSON' do
      let(:session_input) { '{}' }

      it 'handles gracefully' do
        output = capture_output { sut.run }

        expect(output).not_to be_empty
      end
    end
  end
end
