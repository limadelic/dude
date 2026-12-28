require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/address'

module Dude
  module Dudes
    describe Address do
      let(:claude) { '/fixture/.claude' }
      let(:id) { '11111111-2222-3333-4444-555555555555' }
      let(:socket) { 'uds:/tmp/cc-socks/1689.sock' }
      let(:rows) { [{ 'sessionId' => id, 'messagingSocketPath' => socket }] }
      let(:lister) { Object.new }
      let(:named) { Object.new }
      let(:the_session) { Object.new }
      let(:label) { 'dune' }

      before do
        stub(Local).the_session { the_session }
        stub(the_session).home { claude }
        stub(Local).session(nil, claude) { lister }
        stub(lister).rows { rows }
        stub(Local).session(id, claude) { named }
        stub(named).name { label }
      end

      def call(to) = described_class.call(to)

      it('takes the name of a socket path') do
        expect(call(socket)).to eq('dune')
      end
      it('takes the name of a session id') { expect(call(id)).to eq('dune') }
      it('takes the name of an id prefix') do
        expect(call(id[0, 8])).to eq('dune')
      end
      it('drops the ref of a name') { expect(call('sage [ref]')).to eq('sage') }
      it('keeps a plain name') { expect(call('sage')).to eq('sage') }
      it('keeps a fork name') do
        expect(call('code ⑂ pomo')).to eq('code ⑂ pomo')
      end
      it('keeps an unknown socket path') do
        expect(call('uds:/x')).to eq('uds:/x')
      end

      context 'when the session has no name' do
        let(:label) { nil }

        it('keeps the socket path') { expect(call(socket)).to eq(socket) }
      end
    end
  end
end
