require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/start/commit/platform_detector'

module Dude
  module Start
    module Commit
      describe PlatformDetector do
        let(:unknown) do
          "TCR only supports .rb, .ex, .exs, .cs, .ts, .js files\n"
        end
        let(:mixed) { "TCR files must be the same platform\n" }
        let(:empty) { "TCR requires at least one file\n" }

        def detect(files)
          described_class.detect(files)
        rescue SystemExit => e
          e.message
        end

        def abort_of(files, message)
          expect_abort(message) { described_class.detect(files) }
        end

        describe '.detect' do
          {
            ['app.rb'] => :ruby,
            ['app.rb', 'lib.rb'] => :ruby,
            ['app.ex'] => :elixir,
            ['test.exs'] => :elixir,
            ['app.ex', 'test.exs'] => :elixir,
            ['app.cs'] => :dotnet,
            ['index.ts'] => :node,
            ['index.js'] => :node,
            ['index.ts', 'utils.js'] => :node
          }.each do |files, platform|
            it(files.join(' ')) { expect(detect(files)).to eq platform }
          end

          it('unknown extension') { abort_of(['app.py'], unknown) }
          it('upper case extension') { abort_of(['APP.RB'], unknown) }
          it('mixed platforms') { abort_of(['app.rb', 'app.ex'], mixed) }
          it('empty files list') { abort_of([], empty) }
        end
      end
    end
  end
end
