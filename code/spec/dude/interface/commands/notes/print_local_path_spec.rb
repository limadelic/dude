require_relative '../../../../spec_helper'
require 'dude/interface/commands/notes/print_local'

module Dude
  module Interface
    module Commands
      module Notes
        describe PrintLocal do
          let(:sut) { described_class.new(input) }
          let(:input) { Object.new }
          let(:own) { Object.new }
          let(:document) { Object.new }
          let(:typed) { '' }
          let(:hook) { '{"hook_event_name":"Stop"}' }
          let(:caller_name) { nil }
          let(:caller_path) { nil }
          let(:file) { '/fixture/dude/CLAUDE.local.md' }
          let(:source) { Local::Path.new(file) }
          let(:missing) { 'no local at ~/dude/CLAUDE.local.md' }
          let(:unreadable) { 'cannot read ~/dude/CLAUDE.local.md' }
          let(:failed) do
            'no local here or above, start one with: dude set KEY WORDS'
          end

          before do
            stub(input).read { typed }
            stub(Local::CallerLocal).new(Registry::LOADED) { own }
            stub(own).name { caller_name }
            stub(own).path { caller_path }
            stub(Env).tilde(anything) { |path| path.sub('/fixture', '~') }
          end

          context 'with a session name' do
            let(:caller_name) { 'sprig' }
            let(:caller_path) { file }
            let(:file) { '/fixture/sprig/CLAUDE.local.md' }
            let(:missing) { 'no local at ~/sprig/CLAUDE.local.md' }
            let(:unreadable) { 'cannot read ~/sprig/CLAUDE.local.md' }

            before do
              dont_allow(Terminal).puts
              mock(Document).new(source, missing, unreadable) { document }
              stub(document).run(%w[todo]) { 'todo' }
            end

            it 'gives the todo to the document of the caller' do
              expect(sut.run(%w[todo])).to eq('todo')
            end

            context 'with a hook on the input' do
              let(:typed) { hook }

              before { dont_allow(RecapCommand).recap }

              it 'takes the words over the input' do
                expect(sut.run(%w[todo])).to eq('todo')
              end
            end
          end

          context 'with a session name and no local path' do
            let(:caller_name) { 'sprig' }
            let(:msg) { 'No local for sprig: ask dude to add your row.' }

            it('aborts at the block') do
              expect_abort(msg) { sut.run(%w[todo]) }
            end
          end

          context 'with no dude and a local in the folder' do
            let(:caller_path) { file }

            before do
              mock(Terminal).puts('~/dude/CLAUDE.local.md')
              mock(Document).new(source, missing, unreadable) { document }
              stub(document).run(%w[todo]) { 'todo' }
            end

            it 'gives the first line with the path, then the todo' do
              expect(sut.run(%w[todo])).to eq('todo')
            end
          end

          context 'with no dude and no local here or above' do
            it 'aborts with the command that starts one' do
              expect_abort(failed) { sut.run(%w[todo]) }
            end
          end
        end
      end
    end
  end
end
