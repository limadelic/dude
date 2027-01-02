require_relative '../../spec_helper'
require_relative '../../../lib/dude/start/boot'
require_relative '../../../lib/dude/claude/cli'

module Dude
  module Start
    describe Boot do
      NoAccess = Claude::Failure::NoAccess
      let(:encoding) { Object.new }
      let(:cli) { Object.new }
      let(:argv) { ['walter'] }
      let(:sut) { described_class.new(argv, encoding: encoding) }
      subject(:boot) { sut.run { cli } }

      context 'when the cli starts' do
        before do
          mock(encoding).default_external = 'UTF-8'
          mock(cli).start(['walter'])
          stub(Terminal).exit
        end

        it('sets the default external encoding to UTF-8') { boot }

        context 'when no exit is wanted' do
          before { dont_allow(Terminal).exit }

          it('does not exit with a status') { boot }
        end
      end

      context 'when the argv is not UTF-8' do
        let(:argv) { ['walter ⑂ fix'.b] }

        before do
          mock(encoding).default_external = 'UTF-8'
          mock(cli).start(['walter ⑂ fix'])
        end

        it('gives the words to the cli in UTF-8') { boot }
      end

      context 'when the argv is US-ASCII with UTF-8 bytes' do
        let(:argv) { ["walter \xE2\x91\x82 fix".force_encoding('US-ASCII')] }

        before do
          mock(encoding).default_external = 'UTF-8'
          mock(cli).start(['walter ⑂ fix'])
        end

        it('gives the words to the cli as valid UTF-8') { boot }
      end

      context 'when a word is frozen' do
        let(:argv) { ['walter'.freeze] }

        before do
          mock(encoding).default_external = 'UTF-8'
          mock(cli).start(['walter'])
        end

        it('gives the frozen word to the cli') { boot }
      end

      context 'when the start raises Interrupt' do
        before do
          mock(encoding).default_external = 'UTF-8'
          mock(cli).start(['walter']) { raise Interrupt }
          mock(Terminal).exit(130)
        end

        it('exits 130 when the start raises Interrupt') { boot }
      end

      context 'when the block raises Interrupt' do
        subject(:boot) { sut.run { raise Interrupt } }

        before do
          mock(encoding).default_external = 'UTF-8'
          mock(Terminal).exit(130)
        end

        it('exits 130 on Interrupt while loading') { boot }
      end

      context 'when the block raises LoadError' do
        subject(:boot) { sut.run { raise LoadError, 'x' } }

        before { mock(encoding).default_external = 'UTF-8' }

        it('lets a LoadError out') { expect { boot }.to raise_error(LoadError) }
      end

      context 'when the start raises a Refusal' do
        before do
          mock(encoding).default_external = 'UTF-8'
          mock(cli).start(['walter']) { raise Refusal, 'name one' }
          mock(Terminal).abort('name one')
        end

        it('aborts with the text of a Refusal') { boot }
      end

      context 'when the start raises Claude::Failure::Missing' do
        let(:text) do
          'claude is not on PATH, install it from https://code.claude.com ' \
            'and open a new terminal'
        end

        before do
          mock(encoding).default_external = 'UTF-8'
          mock(cli).start(['walter']) { raise Claude::Failure::Missing }
          mock(Terminal).abort(text)
        end

        it('aborts with the text of Claude::Failure::Missing') { boot }
      end

      context 'when the start is denied a write' do
        let(:access) { Object.new }

        before do
          stub(access).message { 'closed' }
          mock(encoding).default_external = 'UTF-8'
          mock(cli).start(['walter']) do
            raise Files::Refused, '/home/walter/.claude'
          end
          mock(NoAccess).new(is_a(Files::Refused)) { access }
          mock(Terminal).abort('closed')
        end

        it('aborts with the sentence of the no access') { boot }
      end

      context 'with no encoding given' do
        let(:sut) { described_class.new(argv) }

        before do
          mock(Encoding).default_external = 'UTF-8'
          mock(cli).start(['walter'])
        end

        it('sets the encoding on Encoding') { boot }
      end
    end
  end
end
