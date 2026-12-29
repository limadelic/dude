require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/list'

module Dude
  module Dudes
    module Lists
      describe List do
        let(:real) { Object.new }
        let(:agents) { Object.new }
        let(:store) { Object.new }
        let(:jobs) { Object.new }

        before do
          mock(Transcript::DudeRegistry).new { real }
          mock(real).load
        end

        it('loads a DudeRegistry') { described_class.new(agents, store) }

        context 'when the agents are left out' do
          before do
            mock(Loops::Agents).new { agents }
            mock(Dom::Store).new { store }
            mock(Job::Reader).new { jobs }
          end

          it('loads the Agents') { described_class.new }
        end

        context 'when the store is left out' do
          before do
            mock(Dom::Store).new { store }
            mock(Job::Reader).new { jobs }
          end

          it('loads the Store') { described_class.new(agents) }
        end

        context 'when the jobs are left out' do
          before { mock(Job::Reader).new { jobs } }

          it('loads the Reader') { described_class.new(agents, store) }
        end
      end
    end
  end
end
