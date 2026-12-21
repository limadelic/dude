class SimplePriceTable
  def cost(model, usage)
    1.5
  end
end

module Examples
  module Shared
    require_relative '../../lib/dude/status_line/runner'

    RSpec.shared_context 'band spec setup' do
      let(:session_data) { {} }
    end

    RSpec.shared_context 'made-up home' do
      around do |example|
        original = ENV.fetch('HOME', nil)
        Dir.mktmpdir do |home|
          ENV['HOME'] = home
          FileUtils.mkdir_p(Dude::StatusLine::StatusFile.home)
          example.run
        end
      ensure
        ENV['HOME'] = original
      end

      def write_claude_json(content)
        File.write(File.join(ENV.fetch('HOME'), '.claude.json'), content)
      end

      def write_organization_type(type)
        organization = { 'organizationType' => type }
        write_claude_json(JSON.generate('oauthAccount' => organization))
      end
    end

    RSpec.shared_examples 'color threshold' do |low, mid, high|
      it 'is green at low threshold' do
        expect(output_at_percentage(low)).to include("\e[32m")
      end

      it 'is yellow at mid threshold' do
        expect(output_at_percentage(mid)).to include("\e[38;5;226m")
      end

      it 'is red at high threshold' do
        expect(output_at_percentage(high)).to include("\e[31m")
      end
    end

    RSpec.shared_context 'StatusLine helpers' do
      let(:session) { mock_session('opus', 25).to_json }
      let(:activity) { mock_activity }

      def mock_session(model = 'opus', context = 25)
        {
          'model' => { 'id' => "claude-#{model}-4-6" },
          'context_window' => { 'used_percentage' => context },
          'rate_limits' => {
            'five_hour' => { 'used_percentage' => 10, 'resets_at' => 1000000 },
            'seven_day' => { 'used_percentage' => 5, 'resets_at' => 2000000 }
          }
        }
      end

      def default_models
        {
          'claude-haiku-4-5' => {
            'metrics' => {
              'successful_requests' => 50,
              'spend' => 0.5
            }
          },
          'claude-opus-4-6' => {
            'metrics' => {
              'successful_requests' => 30,
              'spend' => 15.0
            }
          },
          'claude-sonnet-4-6' => {
            'metrics' => {
              'successful_requests' => 20,
              'spend' => 4.0
            }
          }
        }
      end

      def mock_activity(spend: 10.0, models: nil)
        m = models || default_models
        {
          'results' => [
            {
              'metrics' => { 'spend' => spend },
              'breakdown' => { 'models' => m }
            }
          ]
        }
      end
    end
  end
end
