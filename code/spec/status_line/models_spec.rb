require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/models'
require_relative '../examples/shared'

describe Dude::StatusLine::Models do
  include RR::DSL
  include_context 'made-up home'

  describe 'to_s' do
    let :counts do
      {}
    end

    let :transcript_path do
      '/path/to/transcript.jsonl'
    end

    let :session do
      {
        'model' => { 'id' => 'claude-opus-4-8' },
        'transcript_path' => transcript_path,
        'rate_limits' => {}
      }
    end

    let :sut do
      Dude::StatusLine::Models.new(session, {}, counts)
    end

    context 'with usage across multiple models sorted descending' do
      let :counts do
        { 'haiku' => 47, 'opus' => 12, 'sonnet' => 41 }
      end

      it 'renders each model emoji repeated by percentage divided by 10' do
        result = strip(sut.to_s)
        expect(result).to include('🐸⁵')
        expect(result).to include('🎸⁴')
        expect(result).to include('🎭¹')
      end

      it 'sorts by request count descending' do
        result = strip(sut.to_s)
        haiku_pos = result.index('🐸')
        sonnet_pos = result.index('🎸')
        opus_pos = result.index('🎭')
        expect(haiku_pos).to be < sonnet_pos
        expect(sonnet_pos).to be < opus_pos
      end

      it 'highlights current model with emoji_group' do
        result = sut.to_s
        expect(result).to include("\033[42m")
      end

      it 'uses neutral green color' do
        result = sut.to_s
        expect(result).to include("\033[32m")
      end
    end

    context 'with only one model in use' do
      let :counts do
        { 'haiku' => 100 }
      end

      it 'renders single model bar' do
        result = strip(sut.to_s)
        expect(result).to eq('🐸¹⁰')
      end
    end

    context 'with only opus in use' do
      let :counts do
        { 'opus' => 42 }
      end

      it 'renders only the opus bar in green' do
        result = sut.to_s
        expect(strip(result)).to eq('🎭¹⁰')
        expect(result).to include("\033[42m\033[97m🎭¹⁰")
      end
    end

    context 'with models having zero requests' do
      let :counts do
        { 'haiku' => 50, 'opus' => 50 }
      end

      it 'excludes models with zero requests' do
        result = strip(sut.to_s)
        expect(result).not_to include('🎸')
        expect(result).not_to include('🦄')
      end
    end

    context 'with no transcript path in session' do
      let :session do
        {
          'model' => { 'id' => 'claude-opus-4-8' },
          'rate_limits' => {}
        }
      end

      it 'returns current model emoji' do
        expect(sut.to_s).to eq('🎭')
      end
    end

    context 'with empty counts' do
      let :counts do
        {}
      end

      it 'returns current model emoji' do
        expect(sut.to_s).to eq('🎭')
      end
    end

    context 'with rounding at percentage boundary' do
      let :counts do
        { 'haiku' => 49, 'opus' => 51 }
      end

      it 'rounds percentage division by 10 correctly' do
        result = strip(sut.to_s)
        expect(result).to include('🐸⁵')
        expect(result).to include('🎭⁵')
      end
    end

    context 'when all four models have equal requests' do
      let :counts do
        { 'haiku' => 1, 'opus' => 1, 'sonnet' => 1, 'fable' => 1 }
      end

      it 'renders all four models with positive superscripts' do
        result = strip(sut.to_s)
        expect(result).to include('🐸')
        expect(result).to include('🎭')
        expect(result).to include('🎸')
        expect(result).to include('🦄')
        expect(result).not_to include('⁰')
      end
    end

    context 'when zero-request model is current' do
      let :session do
        {
          'model' => { 'id' => 'claude-opus-5' },
          'transcript_path' => transcript_path,
          'rate_limits' => {}
        }
      end

      let :counts do
        { 'haiku' => 100, 'opus' => 0 }
      end

      it 'renders only models with actual requests' do
        result = strip(sut.to_s)
        expect(result).to eq('🐸¹⁰')
        expect(result).not_to include('🎭')
      end
    end

    context 'with equal usage across all models' do
      let :counts do
        { 'haiku' => 1, 'opus' => 1, 'sonnet' => 1, 'fable' => 1 }
      end

      it 'distributes superscripts across all four models' do
        result = strip(sut.to_s)
        expect(result).to include('🐸')
        expect(result).to include('🎭')
        expect(result).to include('🎸')
        expect(result).to include('🦄')
        expect(result).not_to include('⁰')
      end
    end

    context 'with multi-digit request count' do
      let :counts do
        { 'haiku' => 100, 'opus' => 100 }
      end

      it 'renders multi-digit superscript from composition' do
        result = strip(sut.to_s)
        expect(result).to include('⁵')
      end
    end

    context 'on Enterprise (no rate_limits key in session)' do
      let :session do
        {
          'model' => { 'id' => 'claude-opus-4-8' },
          'transcript_path' => transcript_path
        }
      end

      let :counts do
        { 'haiku' => 47, 'opus' => 12, 'sonnet' => 41 }
      end

      it 'returns current model emoji only, ignoring usage counts' do
        expect(sut.to_s).to eq('🎭')
      end
    end

    context 'on Max before the first API answer' do
      let :session do
        {
          'model' => { 'id' => 'claude-opus-4-8' },
          'transcript_path' => transcript_path
        }
      end

      let :counts do
        { 'haiku' => 47, 'opus' => 12, 'sonnet' => 41 }
      end

      before do
        write_organization_type('claude_max')
      end

      it 'renders per-model usage counters' do
        result = strip(sut.to_s)
        expect(result).to include('🐸⁵')
        expect(result).to include('🎸⁴')
        expect(result).to include('🎭¹')
      end
    end

    context 'on Max before the first API answer without transcript' do
      let :session do
        {
          'model' => { 'id' => 'claude-opus-4-8' }
        }
      end

      before do
        write_organization_type('claude_max')
      end

      it 'returns current model emoji' do
        expect(sut.to_s).to eq('🎭')
      end
    end

    context 'on Personal with rate_limits key' do
      let :session do
        {
          'model' => { 'id' => 'claude-opus-4-8' },
          'transcript_path' => transcript_path,
          'rate_limits' => {}
        }
      end

      let :counts do
        { 'haiku' => 47, 'opus' => 12, 'sonnet' => 41 }
      end

      it 'renders per-model usage counters' do
        result = strip(sut.to_s)
        expect(result).to include('🐸⁵')
        expect(result).to include('🎸⁴')
        expect(result).to include('🎭¹')
      end
    end

    context 'with haiku 50, opus 10 and opus current' do
      let :counts do
        { 'haiku' => 50, 'sonnet' => 0, 'opus' => 10 }
      end

      it 'shows 8 haiku cells and 2 opus cells, opus highlighted' do
        result = sut.to_s
        expect(strip(result)).to eq('🐸⁸🎭²')
        expect(result).to include("\033[42m\033[97m🎭²")
      end
    end

    context 'with equal usage and sonnet current' do
      let :session do
        {
          'model' => { 'id' => 'claude-sonnet-4-5' },
          'transcript_path' => transcript_path,
          'rate_limits' => {}
        }
      end

      let :counts do
        { 'haiku' => 10, 'sonnet' => 10, 'opus' => 10 }
      end

      it 'shows 4, 3 and 3 cells, sonnet highlighted' do
        result = sut.to_s
        expect(strip(result)).to eq('🐸⁴🎸³🎭³')
        expect(result).to include("\033[42m\033[97m🎸³")
      end
    end
  end
end
