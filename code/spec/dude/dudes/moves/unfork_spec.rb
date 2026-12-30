require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/unfork'

module Dude
  module Dudes
    module Moves
      describe Unfork do
        let(:sut) { described_class.new('wren', 'pine', nil, registry) }
        let(:registry) { Object.new }
        let(:roster) { Object.new }

        before do
          stub(registry).roster do
            { 'wren' => { 'parent' => 'otter', 'fork' => 'dew' } }
          end
          mock(Roster).new { roster }
          mock(roster).unfork('dudes', 'pine', nil)
          dont_allow(Files).mv
        end

        it('frees the row with no home and moves no file') { sut.call }
      end

      describe Unfork, 'with a dom' do
        let(:sut) { described_class.new('wren', 'pine', 'plum', registry) }
        let(:registry) { Object.new }
        let(:roster) { Object.new }
        let(:home) { Object.new }
        let(:heir) { Object.new }
        let(:klass) { Object.new }

        before do
          stub(registry).roster do
            {
              'wren' => { 'parent' => 'otter', 'fork' => 'dew' },
              'otter' => { 'home' => '/fig/otter' }
            }
          end
          stub(registry).doms { { 'plum' => { 'path' => '/plum' } } }
          stub(Roster).new { roster }
          stub(roster).unfork
          stub(Home).new { home }
          stub(home).path { '/plum/pine' }
          stub(Files).exist?('/plum/pine') { false }
          stub(Roster::Listener).for(:unfork) { klass }
          mock(klass).new('/fig/otter', 'dew', '/plum/pine') { heir }
          mock(heir).aside.ordered
          mock(home).make.ordered
          mock(heir).move.ordered
        end

        it('sets aside, makes, then moves') { sut.call }
      end
    end
  end
end
