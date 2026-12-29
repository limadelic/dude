require_relative '../../spec_helper'
require 'dude/texts/local_file'
require 'dude/grammar/section_name'

module Dude
  module Texts
    describe LocalFile do
      let(:sut) { described_class.new(input) }
      let(:input) { Object.new }
      let(:own) { Object.new }
      let(:document) { Object.new }
      let(:typed) { '' }
      let(:hook) { '{"hook_event_name":"Stop"}' }
      let(:caller_name) { nil }
      let(:caller_path) { nil }
      let(:section) { 'dude' }
      let(:file) { '/fixture/dude/CLAUDE.local.md' }
      let(:missing) { 'no local at ~/dude/CLAUDE.local.md' }
      let(:unreadable) { 'cannot read ~/dude/CLAUDE.local.md' }
      let(:failed) { "run this in a dude's session, with ! in front" }

      before do
        stub(input).read { typed }
        stub(Helpers::CallerLocal).new(Helpers::Registry::LOADED) { own }
        stub(own).name { caller_name }
        stub(own).path { caller_path }
        stub(Grammar::SectionName).default { section }
        stub(Homes).tilde(anything) { |path| path.sub('/fixture', '~') }
      end

      context 'with a session name' do
        let(:caller_name) { 'sprig' }
        let(:caller_path) { file }
        let(:file) { '/fixture/sprig/CLAUDE.local.md' }
        let(:missing) { 'no local at ~/sprig/CLAUDE.local.md' }
        let(:unreadable) { 'cannot read ~/sprig/CLAUDE.local.md' }

        before do
          dont_allow(Local::Resolver).path_of
          mock(Document).new(file, missing, unreadable) { document }
          stub(document).run(%w[todo]) { 'todo' }
        end

        it 'gives the todo to the document of the caller' do
          expect(sut.run(%w[todo])).to eq('todo')
        end

        context 'with a hook on the input' do
          let(:typed) { hook }

          before { dont_allow(Helpers::Notes::RecapCommand).recap }

          it 'takes the words over the input' do
            expect(sut.run(%w[todo])).to eq('todo')
          end
        end
      end

      context 'with a session name and no local path' do
        let(:caller_name) { 'sprig' }
        let(:caller_path) { nil }
        let(:msg) { 'No local for sprig: ask dude to add your row.' }
        let(:run) { sut.run(%w[todo]) }

        it('aborts at the block') { expect_abort(msg) { run } }
      end

      context 'in a plain shell' do
        before do
          stub(Local::Resolver).path_of('dude') { file }
          mock(Document).new(file, missing, unreadable) { document }
          stub(document).run(%w[todo]) { 'todo' }
        end

        it 'gives the todo to the document of dude' do
          expect(sut.run(%w[todo])).to eq('todo')
        end
      end

      context 'in a plain shell of the moss section' do
        let(:section) { 'moss' }
        let(:file) { '/fixture/moss/CLAUDE.local.md' }
        let(:missing) { 'no local at ~/moss/CLAUDE.local.md' }
        let(:unreadable) { 'cannot read ~/moss/CLAUDE.local.md' }

        before do
          stub(Local::Resolver).path_of('moss') { file }
          mock(Document).new(file, missing, unreadable) { document }
          stub(document).run(%w[todo]) { 'todo' }
        end

        it 'gives the todo to the document of the section' do
          expect(sut.run(%w[todo])).to eq('todo')
        end
      end

      context 'in a plain shell with no local for dude' do
        let(:message) { 'No local for dude: ask dude to add your row.' }

        before do
          stub(Local::Resolver).path_of('dude') { nil }
          dont_allow(Document).new
        end

        it 'aborts with no local for dude' do
          expect_abort(message) { sut.run(%w[todo]) }
        end
      end

      context 'with no session and no default' do
        let(:section) { nil }

        before { dont_allow(Local::Resolver).path_of }

        it 'refuses with the session' do
          expect { sut.run(%w[todo]) }.to raise_error(Dudes::NoDude, failed)
        end
      end

      describe '#run with no words' do
        before { dont_allow(Local::Resolver).path_of }

        it 'refuses with the session in a plain shell' do
          expect { sut.run([]) }.to raise_error(Dudes::NoDude, failed)
        end

        context 'with a hook event name on the input' do
          let(:typed) { hook }

          before do
            mock(Helpers::Notes::RecapCommand).recap(hook) { 'recapped' }
          end

          it 'recaps a hook event on the input' do
            expect(sut.run([])).to eq('recapped')
          end
        end

        context 'with a cwd on the input' do
          let(:typed) { '{"cwd":"/fixture"}' }

          before do
            mock(Helpers::Notes::RecapCommand).recap(typed) { 'recapped' }
          end

          it 'recaps the payload with a cwd' do
            expect(sut.run([])).to eq('recapped')
          end
        end

        context 'with the input class left out' do
          let(:sut) { described_class.new }
          let(:typed) { hook }

          before do
            mock(Bar::Input).new { input }
            mock(Helpers::Notes::RecapCommand).recap(hook) { 'recapped' }
          end

          it 'reads the input from the input class' do
            expect(sut.run([])).to eq('recapped')
          end
        end

        context 'with a json that is no hook' do
          let(:typed) { '{"name":"x"}' }

          before { dont_allow(Helpers::Notes::RecapCommand).recap }

          it 'refuses with the session on a json that is no hook' do
            expect { sut.run([]) }.to raise_error(Dudes::NoDude, failed)
          end
        end

        context 'with text that is no json' do
          let(:typed) { 'todo' }

          before { dont_allow(Helpers::Notes::RecapCommand).recap }

          it 'refuses with the session on text that is no json' do
            expect { sut.run([]) }.to raise_error(Dudes::NoDude, failed)
          end
        end
      end
    end
  end
end
