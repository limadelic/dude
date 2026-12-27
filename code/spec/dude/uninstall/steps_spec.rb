require_relative '../../spec_helper'
require 'dude/uninstall/steps'

describe Dude::Uninstall::Steps do
  include RR::DSL

  let(:parts) { Dude::Uninstall }
  let(:cleanup) { Object.new }
  let(:dudes) { Object.new }
  let(:rest) { Object.new }
  let(:record) { false }
  let(:keep) { [] }
  let(:tidied) { [] }
  let(:notes) { ['old'] }
  let(:all) { %w[old settings dudes parked bars state tidy 6] }

  def part(note) = Object.new.tap { |it| stub(it).run { [note] } }

  before do
    stub(parts::SettingsCleanup)
      .new('/h/settings.json', '/h/dude/settings.json', '/f') { cleanup }
    stub(cleanup).run { ['settings'] }
    stub(cleanup).record_left? { record }
    stub(parts::Dudes).at('/h', '/f', '/d', %w[old settings]) do |*, given|
      given << 'dudes'
      dudes
    end
    stub(dudes).run { ['ann'] }
    stub(described_class::Parked).new('/h', '/f', ['ann']) { part('parked') }
    stub(described_class::Bars).new('/h', '/f') { part('bars') }
    stub(parts::StateFiles).new('/h', '/f', keep: keep) { part('state') }
    stub(described_class::Rest).new('/h') { rest }
    stub(rest).tidy { tidied << 'tidy' }
    stub(rest).run { |given| [*tidied, given.size.to_s] }
    described_class.new('/h', '/d').run('/f', notes)
  end

  it 'runs each part and keeps the notes in order' do
    expect(notes).to eq(all)
  end

  context 'when a line of the record is still in the settings' do
    let(:record) { true }
    let(:keep) { ['dude/settings.json'] }

    it('keeps the record') { expect(notes).to include('state') }
  end
end
