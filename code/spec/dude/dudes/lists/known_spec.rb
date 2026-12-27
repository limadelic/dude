require 'spec_helper'
require 'dude/dudes/lists/known'

describe Dude::Dudes::Lists::Known do
  include RR::DSL

  let(:registry) { Object.new }
  let(:parked) { Object.new }
  let(:agents) { Object.new }
  let(:known) { described_class.new(registry) }
  let(:rows) { [] }
  let(:parked_names) { {} }
  let(:known_names) { [] }
  let(:dropped) { [] }
  let(:removed_rows) { {} }

  before do
    stub(Dude::Dudes::Sleep::Parked).new.with_no_args { parked }
    stub(parked).read { parked_names }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { rows }
    stub(registry).known { known_names }
    stub(registry).removed { dropped }
    stub(registry).removed_rows { removed_rows }
  end

  context 'with a session that has no name' do
    let(:rows) { [{ 'name' => 'dude' }, { 'sessionId' => 'x' }] }

    it('skips a nameless session') { expect(known.names).to eq(%w[dude]) }
  end

  context 'with a name only the parked list has' do
    let(:parked_names) { { 'napper' => {} } }

    it('keeps parked names') { expect(known.names).to eq(%w[napper]) }
  end

  context 'with a removed name' do
    let(:known_names) { ['dude'] }
    let(:dropped) { ['dude'] }
    let(:removed_rows) { { 'dude' => { 'id' => 'own' } } }

    context 'when another live session has the name' do
      let(:rows) do
        [{ 'name' => 'dude', 'sessionId' => 'other', 'state' => 'idle' }]
      end

      it('keeps the name in the names') { expect(known.names).to eq(%w[dude]) }

      it('keeps the name in the pool') { expect(known.pool).to eq(%w[dude]) }
    end

    context 'when only his own job has the name, working' do
      let(:rows) do
        [{ 'name' => 'dude', 'sessionId' => 'own', 'state' => 'busy' }]
      end

      it('leaves the name out of the pool') { expect(known.pool).to eq([]) }
    end

    context 'when only his own job has the name, stopped' do
      let(:rows) do
        [{ 'name' => 'dude', 'sessionId' => 'own', 'state' => 'stopped' }]
      end

      it('leaves the name out of the pool') { expect(known.pool).to eq([]) }
    end

    context 'when another session has the name but is stopped' do
      let(:rows) do
        [{ 'name' => 'dude', 'sessionId' => 'other', 'state' => 'stopped' }]
      end

      it('leaves the name out of the pool') { expect(known.pool).to eq([]) }
    end

    context 'when no live session has the name' do
      it('leaves the name out of the pool') { expect(known.pool).to eq([]) }
    end
  end
end
