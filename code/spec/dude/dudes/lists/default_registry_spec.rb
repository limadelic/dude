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
          mock(Roster::Reader).new { real }
          mock(real).load
        end

        it('loads a Reader') { described_class.new(agents, store) }

        context 'when the agents are left out' do
          before do
            mock(Claude::Agents).new { agents }
            mock(Dom::Store).new { store }
            mock(Claude::Job::Reader).new { jobs }
          end

          it('loads the Agents') { described_class.new }
        end

        context 'when the store is left out' do
          before do
            mock(Dom::Store).new { store }
            mock(Claude::Job::Reader).new { jobs }
          end

          it('loads the Store') { described_class.new(agents) }
        end

        context 'when the jobs are left out' do
          before { mock(Claude::Job::Reader).new { jobs } }

          it('loads the Reader') { described_class.new(agents, store) }
        end
      end
    end
  end
end
