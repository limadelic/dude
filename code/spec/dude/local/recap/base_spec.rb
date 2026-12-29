require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/base'
require_relative '../../../../lib/dude/status_line/format'

module Dude
  module Local
    module Recap
      describe Base do
        let(:file) { Object.new }
        let(:session) { 'sid' }
        let(:base) { described_class.new(session, file) }
        let(:status) do
          { 'base' => { 'sid' => 10, 'other' => 20 }, 'color' => 'green' }
        end
        let(:kept) { { 'base' => { 'other' => 20 }, 'color' => 'green' } }

        before do
          stub(file).home { '/fig' }
          stub(file).load('/fig') { status }
        end

        context 'when the session has a base' do
          before { mock(file).save('/fig', kept) }

          it('removes only that base') { base.forget }

          context 'when no file is given' do
            let(:file) { StatusLine::StatusFile }
            let(:base) { described_class.new(session) }

            it('removes it in the status file') { base.forget }
          end
        end

        context 'when there is nothing to forget' do
          before { dont_allow(file).save }

          context 'when the session has no base' do
            let(:session) { 'new' }

            it('writes no status') { base.forget }
          end

          context 'when the base is the old number form' do
            let(:status) { { 'base' => 10 } }

            it('writes no status') { base.forget }
          end

          context 'when the status file is missing' do
            let(:status) { {} }

            it('writes no status') { base.forget }
          end
        end
      end
    end
  end
end
