require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/unfork'
require_relative '../../../../lib/dude/dudes/moves/trash/fork/notes'
require_relative '../../../../lib/dude/dudes/moves/trash/fork/words'

module Dude
  module Dudes
    module Moves
      describe Unfork do
        let(:sut) { described_class.new('wren', 'pine', dom, registry) }
        let(:dom) { 'plum' }
        let(:registry) { Object.new }
        let(:parentage) { Object.new }
        let(:home) { Object.new }
        let(:heir) { Object.new }
        let(:klass) { Object.new }
        let(:files) { Object.new }
        let(:row) { { 'parent' => 'otter', 'fork' => 'dew' } }
        let(:rows) { { 'wren' => row } }

        before do
          stub(registry).doms { { 'plum' => { 'path' => '/plum' } } }
          stub(registry).roster { rows }
          stub(registry).parentage { parentage }
          stub(Home).new { home }
          stub(home).path { '/plum/pine' }
        end

        describe 'with no dom and no home' do
          let(:dom) { nil }

          before do
            stub(parentage).row_of('otter') { nil }
            dont_allow(Files).mv
          end

          it('moves no file and gives no home') { expect(sut.call).to be_nil }
        end

        describe 'with a dom' do
          let(:row) { { 'parent' => 'otter', 'fork' => 'dew', 'id' => 'w1' } }
          let(:words) { Object.new }

          before do
            stub(Files).exist?('/plum/pine') { false }
            stub(Roster::Listener).for(:unfork) { klass }
            stub(Trash::Fork::Notes).new { files }
            stub(files).move('w1')
            stub(klass).new { heir }
            stub(heir).aside
            stub(heir).move
            stub(home).make
            stub(Trash::Fork::Words).new { words }
            stub(words).aside
            stub(words).move
          end

          it('gives the new home') { expect(sut.call).to eq('/plum/pine') }

          context 'when it moves the words of the fork' do
            before { mock(words).move.ordered }

            it('moves them after the home is made') { sut.call }
          end

          context 'when it sets the words of the home aside' do
            before { mock(words).aside.ordered }

            it('sets them aside before the home is made') { sut.call }
          end

          context 'when it sets aside, makes and moves' do
            before do
              mock(klass).new('otter', 'dew', '/plum/pine', 'pine') { heir }
              mock(heir).aside.ordered
              mock(home).make.ordered
              mock(heir).move.ordered
            end

            it('sets aside, makes, then moves') { sut.call }
          end

          context 'when it moves the copies of the fork' do
            before { mock(files).move('w1') }

            it('moves the copies of the fork to scratch') { sut.call }
          end
        end

        describe 'with a dom and no id' do
          before do
            stub(Files).exist?('/plum/pine') { false }
            stub(Roster::Listener).for(:unfork) { klass }
            stub(klass).new { heir }
            stub(heir).aside
            stub(heir).move
            stub(home).make
            dont_allow(Trash::Fork::Notes).new
          end

          it('moves no copy of the fork') { sut.call }
        end

        describe 'when the name is not a fork' do
          let(:row) { { 'type' => 'solo' } }

          before { dont_allow(Trash::Fork::Notes).new }

          context 'when the row is not a fork' do
            it('does nothing') { sut.call }
          end

          context 'when the name is not in the roster' do
            let(:rows) { {} }

            it('does nothing') { sut.call }
          end
        end

        describe 'with a home that is there' do
          before do
            stub(Files).exist?('/plum/pine') { true }
            stub(Roster::Listener).for(:unfork) { klass }
            stub(klass).new { heir }
            stub(heir).aside
            stub(heir).move
            dont_allow(home).make
          end

          it('moves on without making the home') { sut.call }
        end

        describe 'with no dom and a parent home' do
          let(:dom) { nil }
          let(:beside) { '/pan/.claude/dudes/pine' }
          let(:otter) { { 'home' => '/pan/.claude/dudes/otter' } }
          let(:rows) { { 'wren' => row, 'otter' => otter } }

          before do
            stub(parentage).row_of('otter') { otter }
            stub(Roster::Listener).for(:unfork) { klass }
            mock(klass).new('otter', 'dew', beside, 'pine') { heir }
            mock(heir).aside.ordered
            mock(Files).mkdir_p(beside).ordered
            mock(heir).move.ordered
          end

          it('moves it beside the parent') { expect(sut.call).to eq(beside) }

          context 'when the parent is a project folder' do
            let(:beside) { '/work/shop/.claude/dudes/pine' }
            let(:otter) { { 'home' => '/work/shop' } }

            it('moves the local into the home of a new dude') { sut.call }
          end
        end

        describe 'with no dom and a parent with no home' do
          let(:dom) { nil }
          let(:rows) { { 'wren' => row, 'otter' => {} } }

          before do
            stub(parentage).row_of('otter') { {} }
            dont_allow(Files).mkdir_p
            dont_allow(Roster::Listener).for
          end

          it('moves nothing and gives no home') { expect(sut.call).to be_nil }
        end
      end

      describe Unfork, 'when the name is not a fork' do
        let(:sut) { described_class.new('wren', 'pine', 'plum', registry) }
        let(:registry) { Object.new }
        let(:row) { { 'type' => 'solo' } }

        before { dont_allow(Roster).new }

        context 'when the row is not a fork' do
          before { stub(registry).roster { { 'wren' => row } } }

          it('does nothing') { sut.call }
        end

        context 'when the name is not in the roster' do
          before { stub(registry).roster { {} } }

          it('does nothing') { sut.call }
        end
      end

      describe Unfork, 'with a home that is there' do
        let(:sut) { described_class.new('wren', 'pine', 'plum', registry) }
        let(:registry) { Object.new }
        let(:roster) { Object.new }
        let(:home) { Object.new }
        let(:heir) { Object.new }
        let(:klass) { Object.new }
        let(:row) { { 'parent' => 'otter', 'fork' => 'dew' } }

        before do
          stub(registry).roster { { 'wren' => row } }
          stub(registry).doms { { 'plum' => { 'path' => '/plum' } } }
          stub(Roster).new { roster }
          stub(roster).unfork
          stub(Home).new { home }
          stub(home).path { '/plum/pine' }
          stub(Files).exist?('/plum/pine') { true }
          stub(Roster::Listener).for(:unfork) { klass }
          stub(klass).new { heir }
          stub(heir).aside
          stub(heir).move
          dont_allow(home).make
        end

        it('moves on without making the home') { sut.call }
      end
    end
  end
end
