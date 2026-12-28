require_relative '../../spec_helper'
require 'dude/texts/local_file'

module Dude
  module Texts
    describe LocalFile do
      let(:input) { Object.new }
      let(:sut) { described_class.new(input) }
      let(:own) { Object.new }
      let!(:document) { Object.new }
      let(:recap) { Object.new }
      let(:registry) { Object.new }
      let(:resolver) { Object.new }
      let(:base) { Object.new }
      let(:file) { '/fixture/dude/CLAUDE.local.md' }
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
      let(:none) { "run this in a dude's session, with ! in front" }
      let(:unnamed) { 'No local for dude: ask dude to add your row.' }

      before do
        stub(Helpers).registry { registry }
        stub(registry).loaded { :registry }
        stub(Helpers).caller_local(:registry) { own }
        stub(Env).home { '/fixture/home' }
        stub(Local).the_resolver { resolver }
        stub(Grammar).base_section { base }
      end

      def run_with(words) = expect { sut.run(words) }

      def runs(words, from = sut) = from.run(words)

      def exits(words, msg) = run_with(words).to raise_error(SystemExit, msg)

      let(:bar) { described_class.new }

      context 'with a session local' do
        before do
          stub(own).name { 'dude' }
          stub(own).path { file }
          dont_allow(base).default
          dont_allow(resolver).path_of
        end

        context 'with hook JSON on input and no words' do
          before do
            stub(input).read { hook }
            dont_allow(Texts).document
            mock(Helpers).recap { recap }
            mock(recap).recap(hook)
          end

          it('does the recap for hook JSON') { runs([]) }
        end

        context 'with large hook JSON on input and no words' do
          before do
            stub(input).read { big_hook }
            dont_allow(Texts).document
            mock(Helpers).recap { recap }
            mock(recap).recap(big_hook)
          end

          it('does the recap for large hook JSON') { runs([]) }
        end

        context 'with hook JSON that has only cwd' do
          before do
            stub(input).read { cwd_hook }
            dont_allow(Texts).document
            mock(Helpers).recap { recap }
            mock(recap).recap(cwd_hook)
          end

          it('does the recap for hook JSON with only cwd') { runs([]) }
        end

        context 'with hook JSON that has only hook_event_name' do
          before do
            stub(input).read { event_hook }
            dont_allow(Texts).document
            mock(Helpers).recap { recap }
            mock(recap).recap(event_hook)
          end

          it('does the recap for hook JSON with only the event') { runs([]) }
        end

        context 'with text on input that is not hook JSON' do
          before do
            stub(input).read { 'not json' }
            dont_allow(Helpers).recap
            mock(Texts).document(file, no_file, cannot_file) { document }
            mock(document).run([])
          end

          it('prints the local when input is not hook JSON') { runs([]) }
        end

        context 'with a JSON number on input and no words' do
          before do
            stub(input).read { '42' }
            dont_allow(Helpers).recap
            mock(Texts).document(file, no_file, cannot_file) { document }
            mock(document).run([])
          end

          it('prints the local when input is a number') { runs([]) }
        end

        context 'with a JSON list on input and no words' do
          before do
            stub(input).read { '[1]' }
            dont_allow(Helpers).recap
            mock(Texts).document(file, no_file, cannot_file) { document }
            mock(document).run([])
          end

          it('prints the local when input is a list') { runs([]) }
        end

        context 'with no text on input' do
          before do
            stub(input).read { '' }
            dont_allow(Helpers).recap
            mock(Texts).document(file, no_file, cannot_file) { document }
            mock(document).run([])
          end

          it('prints the local when input gives nothing') { runs([]) }
        end

        context 'with words' do
          before do
            dont_allow(input).read
            mock(Texts).document(file, no_file, cannot_file) { document }
            mock(document).run(['riley'])
          end

          it('prints the session local with no input read') { runs(%w[riley]) }
        end

        context 'with no input given' do
          before do
            mock(Bar).input { input }
            mock(input).read { '' }
            mock(Texts).document(file, no_file, cannot_file) { document }
            mock(document).run([])
          end

          it('reads the bar input by default') { runs([], bar) }
        end
      end

      context 'with no session name' do
        before do
          stub(own).name { nil }
          stub(input).read { '' }
          dont_allow(base).default
          dont_allow(resolver).path_of
        end

        it('exits') { exits([], none) }
      end

      context 'with a name that has no local' do
        before do
          stub(own).name { nil }
          stub(base).default { 'dude' }
          stub(resolver).path_of('dude') { nil }
          dont_allow(input).read
        end

        it('exits with the row message') { exits(%w[riley], unnamed) }
      end

      context 'with a local under the home that does not exist' do
        let(:file) { home_file }

        before do
          stub(own).name { nil }
          stub(base).default { 'dude' }
          stub(resolver).path_of('dude') { file }
          dont_allow(input).read
          mock(Texts).document(file, no_local, cannot_read) { document }
          mock(document).run(['riley'])
        end

        it('names the missing local with the home as ~') { runs(%w[riley]) }
      end

      context 'with a local under the home that cannot be read' do
        let(:file) { home_file }

        before do
          stub(own).name { nil }
          stub(base).default { 'dude' }
          stub(resolver).path_of('dude') { file }
          dont_allow(input).read
          mock(Texts).document(file, no_local, cannot_read) { document }
          mock(document).run(['riley'])
        end

        it('names the unreadable local with the home as ~') { runs(%w[riley]) }
      end

      context 'with a local outside the home that does not exist' do
        let(:file) { '/elsewhere/walter/CLAUDE.local.md' }

        before do
          stub(own).name { nil }
          stub(base).default { 'dude' }
          stub(resolver).path_of('dude') { file }
          dont_allow(input).read
          mock(Texts).document(file, no_elsewhere, unread) { document }
          mock(document).run(['riley'])
        end

        it('names the missing local with its whole path') { runs(%w[riley]) }
      end
    end
  end
end
