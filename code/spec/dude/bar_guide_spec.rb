require_relative '../spec_helper'
require 'dude/status_line/section_builder'
require 'dude/status_line/spend_cache'

describe Dude::StatusLine::SectionBuilder do
  include RR::DSL
  include_context 'made-up home'

  let(:builder) { described_class.new({}, nil, 0, 0, {}) }

  def save_spend(spend)
    FileUtils.mkdir_p(File.expand_path('~/.claude'))
    cache = Dude::StatusLine::SpendCache.new
    cache.send(:write_cache, spend: spend, limit: nil)
  end

  describe 'under DUDE_GUIDE' do
    around do |example|
      ENV['DUDE_GUIDE'] = '1'
      example.run
    ensure
      ENV.delete('DUDE_GUIDE')
    end

    before do
      dont_allow(Dude::StatusLine::AnthropicToken).fetch
      dont_allow(Dude::StatusLine::AnthropicSpendClient).new
    end

    it 'bar usage shows nothing with no saved spend' do
      expect(builder.build(['usage']).compact).to eq []
    end

    it 'bar shows its other pieces with no saved spend' do
      expect(builder.build(%w[context usage]).compact.size).to eq 1
    end

    it 'bar usage shows the saved spend with no new read' do
      save_spend(12.5)

      expect(builder.build(['usage']).compact).to eq ['🌞 $12.50', '🌛 $12.50']
    end
  end

  describe 'without DUDE_GUIDE' do
    it 'still asks the token reader for an enterprise account' do
      mock(Dude::StatusLine::AnthropicToken).fetch { '' }
      dont_allow(Dude::StatusLine::AnthropicSpendClient).new

      expect(builder.build(['usage']).compact).to eq []
    end
  end
end
