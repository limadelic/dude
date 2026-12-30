require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/listener'

module Dude
  module Dudes
    describe Roster::Listener do
      Listener = Roster::Listener
      let(:fork) { Object.new }
      let(:none) { Roster::Nobody }

      before { Listener.hear(fork: none, other: none) }

      context 'when nothing hears' do
        let(:made) { Listener.for(:fork).new('otter ⑂ kit') }

        it('has nobody for fork') { expect(Listener.for(:fork)).to be none }
        it('makes nothing') { expect(made.make).to be_nil }
        it('drops nothing') { expect(made.drop).to be_nil }
        it('calls nothing') { expect(made.call).to be_nil }
        it('sets nothing aside') { expect(made.aside).to be_nil }
        it('moves nothing') { expect(made.move).to be_nil }
      end

      context 'when a class hears fork' do
        before { Listener.hear(fork: fork) }

        it('gives that class') { expect(Listener.for(:fork)).to be fork }

        context 'when another event is heard' do
          before { Listener.hear(other: none) }

          it('keeps fork') { expect(Listener.for(:fork)).to be fork }
        end
      end
    end
  end
end
