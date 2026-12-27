require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/choice'

describe Dude::Dudes::Choice do
  include RR::DSL

  let(:sut) { described_class.new(registry, rows, dom, folder, homes) }
  let(:registry) { Object.new }
  let(:roster) { {} }
  let(:removed) { [] }
  let(:rows) { [] }
  let(:dom) { { 'name' => 'fig', 'path' => folder } }
  let(:folder) { '/fixture/dom/fig' }
  let(:homes) { Object.new }
  let(:home) { Object.new }
  let(:there) { false }
  let(:taken) { sut.taken?('robin') }

  before do
    stub(registry).roster { roster }
    stub(registry).removed { removed }
    stub(registry).removed_rows { {} }
    stub(homes).new(folder, 'fig', 'robin') { home }
    stub(home).path { "#{folder}/robin" }
    stub(homes).there?("#{folder}/robin") { there }
  end

  describe '#taken?' do
    it('is free when nothing has the name') { expect(taken).to be(false) }

    context 'when the roster has the name' do
      let(:roster) { { 'robin' => { 'id' => 'r1' } } }

      it('is taken') { expect(taken).to be(true) }
    end

    context 'when a live or stopped session has the name' do
      let(:rows) { [{ 'name' => 'robin', 'sessionId' => 's1' }] }

      it('is taken') { expect(taken).to be(true) }

      context 'when a removed dude has the name too' do
        let(:removed) { ['robin'] }

        it('is taken') { expect(taken).to be(true) }
      end
    end

    context 'when the home folder exists' do
      let(:there) { true }

      it('is taken') { expect(taken).to be(true) }
    end
  end
end
