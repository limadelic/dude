require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/helpers/notes/eli/local_lines'

module Dude
  module Helpers
    module Notes
      module Eli
        describe LocalLines do
          let(:sut) { described_class.new(registry) }
          let(:run) { expect { sut.call } }
          let(:registry) { Object.new }
          let(:roster) do
            { 'moth.wasp' => { 'dom' => 'moth', 'type' => 'solo' } }
          end
          let(:session) { Object.new }
          let(:sessions) { Object.new }
          let(:resolver) { Object.new }
          let(:block_class) { Object.new }
          let(:name) { 'moth.wasp' }
          let(:path) { '/fixture/wasp/CLAUDE.local.md' }
          let(:argv) { ['local', path] }
          let(:eli_argv) { Object.new }

          before do
            stub(registry).roster { roster }
            stub(Local).the_session { sessions }
            stub(sessions).current { session }
            stub(session).name { name }
            stub(Local).the_resolver { resolver }
            stub(resolver).path_of(name) { path }
            stub(Dudes).eli_argv(roster) { eli_argv }
            stub(eli_argv).call(name, path) { argv }
            stub(Files).exist?(path) { true }
          end

          describe '#call' do
            context 'when the local is clean' do
              before { stub(Dude.eli).local(argv) { 0 } }

              it('returns 0') { expect(sut.call).to eq 0 }
            end

            context 'when the local has hits' do
              before { stub(Dude.eli).local(argv) { 1 } }

              it('returns 1') { expect(sut.call).to eq 1 }
            end

            context 'when the local file is missing' do
              let(:message) { 'no local at /fixture/wasp/CLAUDE.local.md' }

              before do
                stub(Files).exist?(path) { false }
                mock(Terminal).abort(message) do
                  raise SystemExit.new(1, message)
                end
              end

              it('aborts at the path') do
                run.to raise_error(SystemExit, message)
              end

              it('exits 1') { run.to raise_error(having_attributes(status: 1)) }
            end

            context 'when the session has no roster row' do
              let(:path) { nil }
              let(:message) { 'No local: ask dude.' }

              before do
                stub(Local).block_class { block_class }
                stub(block_class).missing(name) { 'No local: ask dude.' }
                mock(Terminal).abort(message) do
                  raise SystemExit.new(1, message)
                end
              end

              it('asks for a row') { run.to raise_error(SystemExit, message) }

              it('exits 1') { run.to raise_error(having_attributes(status: 1)) }
            end

            context 'when the session has no name' do
              let(:name) { nil }

              before do
                mock(resolver).path_of('dude') { path }
                stub(eli_argv).call('dude', path) { argv }
              end

              context 'when the local of dude is clean' do
                before { mock(Dude.eli).local(argv) { 0 } }

                it('checks the local of dude') { expect(sut.call).to eq 0 }
              end

              context 'when the local file is missing under the home' do
                let(:path) { '/fixture/fig/CLAUDE.local.md' }
                let(:message) { 'no local at ~/fig/CLAUDE.local.md' }

                before do
                  stub(Env).home { '/fixture' }
                  stub(Files).exist?(path) { false }
                  mock(Terminal).abort(message) do
                    raise SystemExit.new(1, message)
                  end
                end

                it('aborts with a tilde') do
                  run.to raise_error(SystemExit, message)
                end

                it('exits 1') do
                  run.to raise_error(having_attributes(status: 1))
                end
              end

              context 'when the dude has no roster row' do
                let(:path) { nil }
                let(:message) { 'no dude named dude' }

                before do
                  mock(Terminal).abort(message) do
                    raise SystemExit.new(1, message)
                  end
                end

                it('aborts with the dude') do
                  run.to raise_error(SystemExit, message)
                end

                it('exits 1') do
                  run.to raise_error(having_attributes(status: 1))
                end
              end
            end
          end
        end
      end
    end
  end
end
