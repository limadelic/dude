require_relative '../spec_helper'
require 'dude/uninstall'

module Dude
  class Uninstall
    describe Uninstall do
      let(:sut) { described_class.new(steps) }
      let(:steps) { Object.new }
      let(:left) { [] }
      let(:fault) { nil }
      let(:folder) { '/f' }
      let(:went) { "dude state went to #{folder}" }
      let(:line) { 'Nothing of dude stayed.' }

      before do
        stub(files).mktmpdir('dude_uninstall') { folder }
        stub(steps).run('/f', []) do |_, notes|
          notes.concat(left)
          raise fault if fault
        end
        mock(terminal).puts(went).ordered
        mock(terminal).puts(line).ordered
      end

      it 'prints the folder and says nothing stayed' do
        sut.run
      end

      context 'when files stay' do
        let(:left) { %w[a b a] }
        let(:line) { 'Stayed: a; b; your files and Claude Code' }

        it 'names each one time' do
          sut.run
        end
      end

      context 'when a part fails' do
        let(:left) { ['a'] }
        let(:fault) { IOError.new('boom') }
        let(:rest) { 'the rest (uninstall stopped)' }
        let(:line) { "Stayed: a; #{rest}; your files and Claude Code" }

        before do
          dont_allow(Mover).move
          mock(terminal).warn('dude uninstall stopped: boom')
        end

        it 'keeps the notes so far and names the rest' do
          sut.run
        end

        it 'says why' do
          sut.run
        end

        it('moves no file') { sut.run }
      end

      describe '.run' do
        let(:session) { Object.new }

        before do
          stub(env).home { '/u' }
          stub(Local).the_session { session }
          stub(session).home { '/h' }
          stub(Steps).new('/h', '/u/dom') { steps }
        end

        it 'takes the home of the session and the dom folder' do
          described_class.run
        end
      end
    end
  end
end
