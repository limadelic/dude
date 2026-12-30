require_relative '../../../spec_helper'
require 'dude/start/commit/linter'

module Dude
  module Start
    module Commit
      describe Linter, '#pass?' do
        let(:check) { Object.new }
        let(:bundle) { Object.new }
        let(:files) { %w[lib/foo.rb] }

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

          context 'when rubocop passes' do
            before { check_gives %w[bundle exec rubocop lib/foo.rb], true }

            it('passes when rubocop passes') { expect(sut.pass?).to eq true }
          end

          context 'when rubocop fails' do
            before { check_gives %w[bundle exec rubocop lib/foo.rb], false }

            it('fails when rubocop fails') { expect(sut.pass?).to eq false }
          end

          context 'with no platform' do
            let(:sut) { described_class.new(files) }

            before { check_gives %w[bundle exec rubocop lib/foo.rb], true }

            it('runs rubocop with no platform') { expect(sut.pass?).to eq true }
          end

          context 'with two files' do
            let(:files) { %w[lib/a.rb lib/b.rb] }

            before { check_gives %w[bundle exec rubocop] + files, true }

            it('runs rubocop on two files in order') do
              expect(sut.pass?).to eq true
            end
          end
        end

        context 'with elixir' do
          let(:sut) { described_class.new(files, :elixir) }

          before do
            dont_allow(Bundle).new
            check_gives %w[mix credo lib/foo.rb], true
          end

          it('passes when credo passes') { expect(sut.pass?).to eq true }
        end

        context 'with dotnet' do
          let(:sut) { described_class.new(files, :dotnet) }

          before do
            dont_allow(Bundle).new
            check_gives %w[dotnet format --verify-no-changes], true
          end

          it('passes on dotnet format') { expect(sut.pass?).to eq true }
        end

        context 'with node' do
          let(:sut) { described_class.new(files, :node) }

          before do
            dont_allow(Bundle).new
            check_gives %w[npm run lint], true
          end

          it('passes when npm lint passes') { expect(sut.pass?).to eq true }
        end
      end
    end
  end
end
