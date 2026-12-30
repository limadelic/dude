require_relative '../../../spec_helper'
require_relative "../../../../lib/dude/start/commit/tests_runner"

module Dude
  module Start
    module Commit
      describe TestsRunner, '#pass?' do
        let(:check) { Object.new }
        let(:bundle) { Object.new }
        let(:files) { %w[spec/foo_spec.rb] }

        def check_gives(command, result)
          mock(Check).new(command) { check }
          mock(check).pass? { result }
        end

        def bundle_gives(words)
          mock(Bundle).new { bundle }
          mock(bundle).prefix { words }
        end

        context 'with ruby' do
          let(:sut) { described_class.new(files, :ruby) }

          before { bundle_gives %w[bundle exec] }

          context 'when rspec passes' do
            before { check_gives %w[bundle exec rspec spec/foo_spec.rb], true }

            it('passes when rspec passes') { expect(sut.pass?).to eq true }
          end

          context 'when rspec fails' do
            before { check_gives %w[bundle exec rspec spec/foo_spec.rb], false }

            it('fails when rspec fails') { expect(sut.pass?).to eq false }
          end

          context 'with no platform' do
            let(:sut) { described_class.new(files) }

            before { check_gives %w[bundle exec rspec spec/foo_spec.rb], true }

            it('runs rspec with no platform') { expect(sut.pass?).to eq true }
          end

          context 'with two files' do
            let(:files) { %w[spec/a_spec.rb spec/b_spec.rb] }

            before { check_gives %w[bundle exec rspec] + files, true }

            it('runs rspec on two files in order') do
              expect(sut.pass?).to eq true
            end
          end
        end

        context 'with elixir' do
          let(:sut) { described_class.new(files, :elixir) }

          before do
            dont_allow(Bundle).new
            check_gives %w[mix test spec/foo_spec.rb], true
          end

          it('passes when mix test passes') { expect(sut.pass?).to eq true }
        end

        context 'with dotnet' do
          let(:sut) { described_class.new(files, :dotnet) }

          before do
            dont_allow(Bundle).new
            check_gives %w[dotnet test], true
          end

          it('passes when dotnet test passes') { expect(sut.pass?).to eq true }
        end

        context 'with node' do
          let(:sut) { described_class.new(files, :node) }

          before do
            dont_allow(Bundle).new
            check_gives %w[npm test], true
          end

          it('passes when npm test passes') { expect(sut.pass?).to eq true }
        end
      end
    end
  end
end
