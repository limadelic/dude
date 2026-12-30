require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/notes/plan_command'

module Dude
  module Interface
    module Commands
      module Notes
        describe PlanCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { ['@', 'lana', 'plan', id] }
          let(:id) { 'matrix' }
          let(:names) { ['lana'] }
          let(:registry) { Object.new }
          let(:selection) { Object.new }
          let(:file) { Object.new }
          let(:path) { '/data/lana/plans/matrix.md' }
          let(:there) { true }
          let(:text) { "# how\n" }
          let(:reader) { Object.new }
          let(:colors) { Object.new }

          before do
            stub(Target::Selection).new(words, registry) { selection }
            stub(selection).dude_names { names }
            stub(registry).roster { {} }
            stub(Local::PlanFile).new('lana', id) { file }
            stub(file).path { path }
            stub(Files).file?(path) { there }
            stub(Files).binread(path) { text }
          end

          def run = expect { sut.call }

          describe '#call' do
            context 'with the id in the Plans' do
              before { mock(Terminal).print(text) }

              it('prints the file as it is') { sut.call }
            end

            context 'with an id that no plan names' do
              let(:id) { 'nope' }
              let(:path) { nil }
              let(:message) { 'no plan named nope' }

              it 'aborts with no plan named the id' do
                expect_abort(message) { sut.call }
              end
            end

            context 'with no id' do
              let(:words) { %w[@ lana plan] }

              before do
                mock(Terminal).warn(Helpers::Usage::TEXT)
                mock(Terminal).exit(1) { raise SystemExit }
              end

              it('prints the usage line and exits') do
                run.to raise_error(SystemExit)
              end
            end

            context 'with rm as the id' do
              let(:id) { 'rm' }
              let(:text) { "# rm\n" }

              before { mock(Terminal).print(text) }

              it('reads rm as the id and not as the command') { sut.call }
            end

            context 'with no name in the session of a dude' do
              let(:words) { %w[plan matrix] }
              let(:own) { Object.new }

              before do
                stub(Grammar::Names::SectionName).default { nil }
                stub(Helpers::CallerLocal).new(registry) { own }
                stub(own).name { 'lana' }
                stub(own).path { '/data/lana/lana.md' }
                mock(Terminal).print(text)
              end

              it('takes the plans of that dude') { sut.call }
            end

            context 'with a file that is not there' do
              let(:there) { false }
              let(:path) { File.expand_path('~/.claude/plans/matrix.md') }
              let(:message) { 'no file at ~/.claude/plans/matrix.md' }

              it 'aborts with the file shown with a tilde' do
                expect_abort(message) { sut.call }
              end
            end

            context 'with two owners' do
              let(:names) { ['lana', 'mars'] }
              let(:mars) { Object.new }
              let(:mars_path) { '/data/mars/plans/matrix.md' }

              before do
                stub(Claude::Job::Reader).new { reader }
                stub(reader).call { [] }
                stub(Dudes::Lists::SessionColors).new([]) { colors }
                stub(colors).tint('lana', nil) { 'LANA' }
                stub(colors).tint('mars', nil) { 'MARS' }
                stub(Local::PlanFile).new('mars', id) { mars }
                stub(mars).path { mars_path }
                stub(Files).file?(mars_path) { true }
                stub(Files).binread(mars_path) { "# mars\n" }
              end

              context 'with a file for each' do
                before do
                  mock(Terminal).print("LANA\n").ordered
                  mock(Terminal).print("# how\n").ordered
                  mock(Terminal).print("MARS\n").ordered
                  mock(Terminal).print("# mars\n").ordered
                end

                it('prints each file under its heading') { sut.call }
              end

              context 'with no file for one of them' do
                before do
                  stub(Files).file?(mars_path) { false }
                  mock(Terminal).print("LANA\n").ordered
                  mock(Terminal).print("# how\n").ordered
                  mock(Terminal).puts("no file at #{mars_path}").ordered
                end

                it(
                  'puts the failure with no heading for that owner'
                ) { sut.call }
              end
            end
          end
        end
      end
    end
  end
end
