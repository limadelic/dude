require_relative '../../spec_helper'
require_relative '../../../lib/dude/claude/titles'

Sections = Elint::Config::Sections

module Dude
  module Claude
    describe Titles do
      let(:local) { Object.new }

      before do
        stub(Sections).local { local }
        stub(local).names { ['Todo', 'Riley', 'Locals'] }
        stub(local).bullets('Todo') { { 'max' => 3 } }
        stub(local).bullets('Riley') { nil }
        stub(local).bullets('Locals') { nil }
      end

      it('todo numbered') { expect(Titles.numbered?('Todo')).to eq(true) }
      it('riley bare') { expect(Titles.numbered?('Riley')).to eq(false) }
      it('locals bare') { expect(Titles.numbered?('Locals')).to eq(false) }
      it('unknown numbered') { expect(Titles.numbered?('Notes')).to eq(true) }
    end
  end
end
