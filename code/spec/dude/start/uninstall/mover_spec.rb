require_relative '../../../spec_helper'
require 'dude/start/uninstall/mover'

module Dude
  module Start
    describe Uninstall::Mover do
      let(:result) { described_class.move('/a', '/to/b') }

      before { mock(Files).mkdir_p('/to') }

      context 'when the move works' do
        before { mock(Files).mv('/a', '/to/b') }

        it('moves the file') { expect(result).to be true }
      end

      context 'when the move fails' do
        before { stub(Files).mv('/a', '/to/b') { raise Files::Gone } }

        it('says no') { expect(result).to be false }
      end
    end
  end
end
