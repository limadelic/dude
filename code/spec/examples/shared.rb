module Examples
  module Shared
    require_relative '../../lib/dude/status_line/runner'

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

    RSpec.shared_context 'StatusLine helpers' do
      let(:session) { mock_session('opus', 25).to_json }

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
    end
  end
end
