require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/notes/cat_command'
require_relative '../../../../lib/dude/helpers/notes/section_command'

module Dude
  module Helpers
    module Notes
      describe CatCommand do
        let(:sut) { described_class.new(%w[cat], registry) }
        let(:registry) { Object.new }
        let(:session) { Object.new }
        let(:sessions) { Object.new }
        let(:resolver) { Object.new }
        let(:command) { SectionCommand }
        let(:caller_name) { 'wren' }
        let(:roster) { { 'wren' => { 'dom' => 'fig', 'type' => 'solo' } } }
        let(:local) { '/home/fig/.claude/silos/wren/CLAUDE.local.md' }
        let(:path) { local }
        let(:ask) { "No local for wren: ask dude to add your row.\n" }
        let(:text) { "# wren\n\n## Rules\n" }

        before do
          stub(registry).roster { roster }
          stub(Local).the_session { sessions }
          stub(sessions).current { session }
          stub(env).claude { '/home/fig/.claude' }
          stub(session).name { caller_name }
        end

        describe '#call' do
          context 'when the verb is a section' do
            let(:sut) { described_class.new(%w[cat todo], registry) }
            let(:section) { Object.new }

            before do
              stub(command).new(['todo'], registry) { section }
              mock(section).call
            end

            it 'runs the section verb on the caller' do
              sut.call
            end

            context 'with filter words after the verb' do
              let(:sut) { described_class.new(%w[cat todo @ wren], registry) }

              before do
                mock(command).new(%w[todo @ wren], registry) { section }
              end

              it 'passes the filter words on to the section verb' do
                sut.call
              end
            end
          end

          context 'when the verb is not a section' do
            let(:sut) { described_class.new(%w[cat dom fig], registry) }

            before do
              mock(terminal).warn('Usage: dude FILTERS [COMMAND]')
              mock(terminal).exit(1) { raise SystemExit }
            end

            it 'warns the usage in one line and exits with 1' do
              expect { sut.call }.to raise_error(SystemExit)
            end
          end

          context 'when the caller has a row' do
            before do
              stub(Local).the_resolver { resolver }
              stub(resolver).path_of('wren') { path }
            end

            context 'and a local file' do
              before do
                stub(files).exist?(local) { true }
                mock(Local.text).read(local) { text }
                mock(terminal).print(text)
              end

              it('prints the whole local of the caller') { sut.call }
            end

            context 'and no local file' do
              before { stub(files).exist?(local) { false } }

              it 'aborts with the ask for a row' do
                expect_abort(ask) { sut.call }
              end
            end

            context 'and no path for the local' do
              let(:path) { nil }

              it 'aborts with the ask when the local has no path' do
                expect_abort(ask) { sut.call }
              end
            end
          end

          context 'when the caller has no row' do
            let(:caller_name) { nil }
            let(:cwd) { '/home/fig/work/plot/bed' }
            let(:texts) do
              {
                '/home/fig/.claude/CLAUDE.md' => "Home rule\n",
                '/home/fig/.claude/CLAUDE.local.md' => "Home local\n",
                '/home/fig/work/CLAUDE.local.md' => "Work local\n",
                '/home/fig/work/plot/bed/CLAUDE.md' => "Bed rule\n"
              }
            end

            before do
              stub(env).home { '/home/fig' }
              stub(env).here { cwd }
              stub(files).file? { |file| texts.key?(file) }
              stub(Local.text).read { |file| texts.fetch(file) }
            end

            context 'under the home folder' do
              before do
                mock(terminal).puts(
                  'Contents of /home/fig/.claude/CLAUDE.md:', "Home rule\n", ''
                ).ordered
                mock(terminal).puts(
                  'Contents of /home/fig/.claude/CLAUDE.local.md:',
                  "Home local\n", ''
                ).ordered
                mock(terminal).puts(
                  'Contents of /home/fig/work/CLAUDE.local.md:',
                  "Work local\n", ''
                ).ordered
                mock(terminal).puts(
                  'Contents of /home/fig/work/plot/bed/CLAUDE.md:',
                  "Bed rule\n", ''
                ).ordered
              end

              it(
                'prints the files Claude loads, home first, then root to cwd'
              ) do
                sut.call
              end
            end

            context 'with a file at the root' do
              let(:texts) { super().merge('/CLAUDE.md' => "Root rule\n") }

              before do
                mock(terminal).puts(
                  'Contents of /home/fig/.claude/CLAUDE.md:', "Home rule\n", ''
                ).ordered
                mock(terminal).puts(
                  'Contents of /home/fig/.claude/CLAUDE.local.md:',
                  "Home local\n", ''
                ).ordered
                mock(terminal).puts(
                  'Contents of /CLAUDE.md:', "Root rule\n", ''
                )
                  .ordered
                mock(terminal).puts(
                  'Contents of /home/fig/work/CLAUDE.local.md:',
                  "Work local\n", ''
                ).ordered
                mock(terminal).puts(
                  'Contents of /home/fig/work/plot/bed/CLAUDE.md:',
                  "Bed rule\n", ''
                ).ordered
              end

              it('prints the root file between the home and the work files') do
                sut.call
              end
            end

            context 'when the cwd is the home .claude folder' do
              let(:cwd) { '/home/fig/.claude' }

              before do
                mock(terminal).puts(
                  'Contents of /home/fig/.claude/CLAUDE.md:', "Home rule\n", ''
                ).ordered
                mock(terminal).puts(
                  'Contents of /home/fig/.claude/CLAUDE.local.md:',
                  "Home local\n", ''
                ).ordered
              end

              it('prints each file once') { sut.call }
            end

            context 'when no file exists' do
              let(:texts) { {} }

              before { dont_allow(terminal).puts }

              it('prints nothing and does not exit') { sut.call }
            end

            context 'when the name of the caller has no row' do
              let(:caller_name) { 'moth' }
              let(:texts) { { '/home/fig/.claude/CLAUDE.md' => "Home rule\n" } }

              before do
                mock(terminal).puts(
                  'Contents of /home/fig/.claude/CLAUDE.md:', "Home rule\n", ''
                )
              end

              it('prints the chain instead of a local') { sut.call }
            end
          end
        end
      end
    end
  end
end
