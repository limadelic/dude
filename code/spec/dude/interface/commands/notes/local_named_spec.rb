require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/notes/local_named'

module Dude
  module Interface
    module Commands
      module Notes
        describe LocalNamed do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[@ ox local] }
          let(:registry) { Object.new }
          let(:selection) { Object.new }
          let(:document) { Object.new }
          let(:path) { '/fig/ox/CLAUDE.local.md' }
          let(:source) { Local::Path.new(path) }
          let(:missing) { 'no local at /fig/ox/CLAUDE.local.md' }

          before do
            stub(Target::Selection).new(words, registry) { selection }
            stub(selection).dude_names { ['ox'] }
            stub(Local::Resolver).path_of('ox') { path }
          end

          describe '#call' do
            context 'when the local is there' do
              before do
                mock(Document).new(source, missing, missing) { document }
                mock(document).run([])
              end

              it 'runs the document of the local for the whole text' do
                sut.call
              end
            end

            context 'when two dudes have names' do
              let(:second) { Object.new }
              let(:fig_path) { '/fig/fig/CLAUDE.local.md' }
              let(:fig_source) { Local::Path.new(fig_path) }
              let(:fig_missing) { 'no local at /fig/fig/CLAUDE.local.md' }

              before do
                stub(selection).dude_names { %w[ox fig] }
                stub(Local::Resolver).path_of('fig') { fig_path }
                mock(Document).new(source, missing, missing) do
                  document
                end.ordered
                mock(document).run([]).ordered
                mock(Document).new(fig_source, fig_missing, fig_missing) do
                  second
                end.ordered
                mock(second).run([]).ordered
              end

              it 'runs the document of each local in the order of the names' do
                sut.call
              end
            end

            context 'when the dude has no row' do
              let(:refusal) { raise_error(Refusal, 'ox has no local') }

              before do
                stub(selection).dude_names { ['ox'] }
                stub(Local::Resolver).path_of('ox') { nil }
              end

              it('says it has no local') { expect { sut.call }.to refusal }
            end

            context 'when the local file is missing' do
              before { stub(Files).file?(path) { false } }

              it 'aborts with where the local should be' do
                expect_abort("#{missing}\n") { sut.call }
              end
            end

            context 'when the local file cannot be read' do
              before do
                stub(Files).file?(path) { true }
                stub(Files).binread(path) { raise Files::Refused }
              end

              it 'aborts with the same words when unreadable' do
                expect_abort("#{missing}\n") { sut.call }
              end
            end

            context 'when the local is under the home folder' do
              before do
                stub(Env).home { '/fig' }
                stub(Files).file?(path) { false }
              end

              it 'shows the path of the missing local with a tilde' do
                expect_abort("no local at ~/ox/CLAUDE.local.md\n") { sut.call }
              end
            end
          end
        end
      end
    end
  end
end
