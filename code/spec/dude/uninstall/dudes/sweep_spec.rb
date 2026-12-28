require_relative '../../../spec_helper'
require 'dude/uninstall/dudes'

describe Dude::Uninstall::Dudes::Sweep do
  include RR::DSL

  let(:sut) { described_class.new('/h', '/f', '/d', notes, roster) }
  let(:notes) { ['first'] }
  let(:roster) { Object.new }
  let(:dom) { Object.new }
  let(:links) { Object.new }
  let(:orders) { Object.new }
  let(:leftover) { Object.new }
  let(:doms) { { 'fig' => {} } }
  let(:rows) { { 'ann' => { 'id' => 's1' }, 'bob' => {}, 'cat' => {} } }
  let(:gone) { rows.slice('ann', 'bob') }

  before do
    stub(roster).doms { doms }
    stub(Dude::Uninstall::DomLinks)
      .new('/d', '/f', doms, rows, gone.keys) { dom }
    stub(Dude::Uninstall::Dudes::Links).new(dom, roster) { links }
    stub(links).run(gone.keys) { ['link'] }
    stub(Dude::Uninstall::JobOrders).new('/h', '/f', ['s1']) { orders }
    stub(orders).run { ['order'] }
    stub(Dude::Uninstall::Leftover).new('/h', notes, Dude::Files) { leftover }
    stub(leftover).run(rows) { ["left after #{notes.size}"] }
    sut.run(rows, gone)
  end

  it 'notes the links, the orders, then what is left' do
    expect(notes).to eq(['first', 'link', 'order', 'left after 3'])
  end

  context 'when nobody went' do
    let(:gone) { {} }

    it 'asks for no orders' do
      expect(notes).to eq(['first', 'link', 'left after 2'])
    end
  end
end
