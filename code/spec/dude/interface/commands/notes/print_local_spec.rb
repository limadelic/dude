require_relative '../../../../spec_helper'
require 'dude/interface/commands/notes/print_local'

module Dude
  module Interface
    module Commands
      module Notes
        describe PrintLocal do
          let(:input) { Object.new }
          let(:sut) { described_class.new(input) }
          let(:own) { Object.new }
          let!(:document) { Object.new }
          let(:file) { '/fixture/dude/CLAUDE.local.md' }
          let(:source) { Local::Path.new(file) }
          let(:home_source) { Local::Path.new(home_file) }
          let(:home_file) { '/fixture/home/lanes/walter/CLAUDE.local.md' }
          let(:hook) { '{"hook_event_name":"SessionStart","cwd":"/tmp"}' }
          let(:cwd_hook) { '{"cwd":"/tmp"}' }
          let(:event_hook) { '{"hook_event_name":"SessionStart"}' }
          let(:big_hook) { hook.chop + ',"pad":"' + ('x' * 200_000) + '"}' }
          let(:no_local) { 'no local at ~/lanes/walter/CLAUDE.local.md' }
          let(:cannot_read) { 'cannot read ~/lanes/walter/CLAUDE.local.md' }
          let(:no_file) { 'no local at /fixture/dude/CLAUDE.local.md' }
          let(:cannot_file) { 'cannot read /fixture/dude/CLAUDE.local.md' }
          let(:no_elsewhere) { 'no local at /elsewhere/walter/CLAUDE.local.md' }
          let(:unread) { 'cannot read /elsewhere/walter/CLAUDE.local.md' }
          let(:failed) do
            'no local here or above, start one with: dude set KEY WORDS'
          end

          before do
            stub(Local::CallerLocal).new(Registry::LOADED) { own }
            stub(Env).home { '/fixture/home' }
          end

          def run_with(words) = expect { sut.run(words) }

          def runs(words, from = sut) = from.run(words)

          def exits(words, msg)
            run_with(words).to raise_error(SystemExit, msg)
          end

          let(:bar) { described_class.new }

          context 'with a session local' do
            before do
              stub(own).name { 'dude' }
              stub(own).path { file }
            end

            context 'with hook JSON on input and no words' do
              before do
                stub(input).read { hook }
                dont_allow(Document).new
                mock(RecapCommand).recap(hook)
              end

              it('does the recap for hook JSON') { runs([]) }
            end

            context 'with large hook JSON on input and no words' do
              before do
                stub(input).read { big_hook }
                dont_allow(Document).new
                mock(RecapCommand).recap(big_hook)
              end

              it('does the recap for large hook JSON') { runs([]) }
            end

            context 'with hook JSON that has only cwd' do
              before do
                stub(input).read { cwd_hook }
                dont_allow(Document).new
                mock(RecapCommand).recap(cwd_hook)
              end

              it('does the recap for hook JSON with only cwd') { runs([]) }
            end

            context 'with hook JSON that has only hook_event_name' do
              before do
                stub(input).read { event_hook }
                dont_allow(Document).new
                mock(RecapCommand).recap(event_hook)
              end

              it(
                'does the recap for hook JSON with only the event'
              ) { runs([]) }
            end

            context 'with text on input that is not hook JSON' do
              before do
                stub(input).read { 'not json' }
                dont_allow(RecapCommand).recap
                mock(Document).new(source, no_file, cannot_file) { document }
                mock(document).run([])
              end

              it('prints the local when input is not hook JSON') { runs([]) }
            end

            context 'with a JSON number on input and no words' do
              before do
                stub(input).read { '42' }
                dont_allow(RecapCommand).recap
                mock(Document).new(source, no_file, cannot_file) { document }
                mock(document).run([])
              end

              it('prints the local when input is a number') { runs([]) }
            end

            context 'with a JSON list on input and no words' do
              before do
                stub(input).read { '[1]' }
                dont_allow(RecapCommand).recap
                mock(Document).new(source, no_file, cannot_file) { document }
                mock(document).run([])
              end

              it('prints the local when input is a list') { runs([]) }
            end

            context 'with no text on input' do
              before do
                stub(input).read { '' }
                dont_allow(RecapCommand).recap
                mock(Document).new(source, no_file, cannot_file) { document }
                mock(document).run([])
              end

              it('prints the local when input gives nothing') { runs([]) }
            end

            context 'with words' do
              before do
                dont_allow(input).read
                mock(Document).new(source, no_file, cannot_file) { document }
                mock(document).run(['riley'])
              end

              it(
                'prints the session local with no input read'
              ) { runs(%w[riley]) }
            end

            context 'with no input given' do
              before do
                mock(Terminal).read { '' }
                mock(Document).new(source, no_file, cannot_file) { document }
                mock(document).run([])
              end

              it('reads the bar input by default') { runs([], bar) }
            end
          end

          context 'with no session name and no local above' do
            before do
              stub(own).name { nil }
              stub(own).path { nil }
              stub(input).read { '' }
            end

            it('exits with the command that starts a local') do
              exits(%w[riley], failed)
            end
          end

          context 'with no session name and a folder local' do
            before do
              stub(own).name { nil }
              stub(own).path { home_file }
              dont_allow(input).read
              mock(Terminal).puts('~/lanes/walter/CLAUDE.local.md')
              mock(Document).new(home_source, no_local, cannot_read) do
                document
              end
              mock(document).run(['riley']) { 'riley' }
            end

            it('prints the path and then the section') do
              expect(runs(%w[riley])).to eq('riley')
            end
          end

          context 'with a folder local outside the home' do
            let(:file) { '/elsewhere/walter/CLAUDE.local.md' }

            before do
              stub(own).name { nil }
              stub(own).path { file }
              dont_allow(input).read
              mock(Terminal).puts('/elsewhere/walter/CLAUDE.local.md')
              mock(Document).new(source, no_elsewhere, unread) { document }
              mock(document).run(['riley'])
            end

            it(
              'names the missing local with its whole path'
            ) { runs(%w[riley]) }
          end

          describe '#run with no words and no session' do
            before do
              stub(own).name { nil }
              stub(own).path { nil }
              stub(input).read { '' }
            end

            it 'exits with the command that starts a local' do
              exits([], failed)
            end

            context 'with a hook event name on the input' do
              before do
                stub(input).read { hook }
                dont_allow(Document).new
                mock(RecapCommand).recap(hook) { 'recapped' }
              end

              it 'recaps a hook event on the input' do
                expect(runs([], sut)).to eq('recapped')
              end
            end

            context 'with a cwd on the input' do
              before do
                stub(input).read { cwd_hook }
                dont_allow(Document).new
                mock(RecapCommand).recap(cwd_hook) { 'recapped' }
              end

              it 'recaps the payload with a cwd' do
                expect(runs([], sut)).to eq('recapped')
              end
            end

            context 'with the input class left out' do
              let(:sut) { described_class.new }

              before do
                stub(Terminal).read { hook }
                dont_allow(Document).new
                mock(RecapCommand).recap(hook) { 'recapped' }
              end

              it 'reads the input from the input class' do
                expect(runs([], sut)).to eq('recapped')
              end
            end

            context 'with a json that is no hook' do
              before do
                stub(input).read { '{"name":"x"}' }
                dont_allow(RecapCommand).recap
              end

              it 'exits on a json that is no hook' do
                exits([], failed)
              end
            end

            context 'with text that is no json' do
              before do
                stub(input).read { 'todo' }
                dont_allow(RecapCommand).recap
              end

              it 'exits on text that is no json' do
                exits([], failed)
              end
            end
          end
        end
      end
    end
  end
end
