require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/address'

describe Dude::Dudes::Address do
  include RR::DSL

  let(:claude) { '/fixture/.claude' }
  let(:id) { '7ac22365-0d71-4ee9-b1ac-ee823b8fe09e' }
  let(:socket) { 'uds:/tmp/cc-socks/1689.sock' }
  let(:rows) { [{ 'sessionId' => id, 'messagingSocketPath' => socket }] }
  let(:lister) { Object.new }
  let(:named) { Object.new }
  let(:label) { 'dune' }

  before do
    stub(Dude::Local::Session).home { claude }
    stub(Dude::Local::Session).new(nil, claude) { lister }
    stub(lister).rows { rows }
    stub(Dude::Local::Session).new(id, claude) { named }
    stub(named).name { label }
  end

  def call(to) = described_class.call(to)

  it('takes the name of a socket path') { expect(call(socket)).to eq('dune') }
  it('takes the name of a session id') { expect(call(id)).to eq('dune') }
  it('takes the name of an id prefix') { expect(call(id[0, 8])).to eq('dune') }
  it('drops the ref of a name') { expect(call('sage [ref]')).to eq('sage') }
  it('keeps a plain name') { expect(call('sage')).to eq('sage') }
  it('keeps a fork name') { expect(call('code ⑂ pomo')).to eq('code ⑂ pomo') }
  it('keeps an unknown socket path') { expect(call('uds:/x')).to eq('uds:/x') }

  context 'when the session has no name' do
    let(:label) { nil }

    it('keeps the socket path') { expect(call(socket)).to eq(socket) }
  end
end
