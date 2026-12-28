require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/helpers/acts/family'

module Dude
  module Helpers
    module Acts
      describe Family do
        let(:sut) { described_class.new('plum', registry, mover) }
        let(:registry) { Object.new }
        let(:mover) { Object.new }
        let(:reed) { Target::MoveTarget.new('reed', 'r1', 'fig') }
        let(:crow) { Target::MoveTarget.new('crow', 'c1', 'fig') }
        let(:set) { [reed] }
        let(:moved) { [reed, crow] }
        let(:roster) do
          {
            'reed' => { 'id' => 'r1', 'dom' => 'fig' },
            'crow' => { 'id' => 'c1', 'dom' => 'fig', 'parent' => 'reed' },
            'wren' => { 'id' => 'w1', 'dom' => 'oak', 'parent' => 'reed' }
          }
        end
        let(:doms) do
          {
            'fig' => { 'label' => '~/dom/fig🔴' },
            'plum' => { 'label' => '~/dom/plum🎳' }
          }
        end
        let(:reed_line) { 'moved reed: dom/fig🔴 → dom/plum🎳' }
        let(:crow_line) { 'moved crow: dom/fig🔴 → dom/plum🎳' }
        let(:run) { set.each { |dude| sut.move(dude) } }

        before do
          stub(registry).roster { roster }
          stub(registry).doms { doms }
        end

        def mock_moves(*lines)
          moved.zip(lines).each do |dude, line|
            mock(mover).move(dude).ordered
            mock(Terminal).puts(line).ordered
          end
        end

        describe 'a parent with a fork in its dom' do
          before { mock_moves(reed_line, crow_line) }

          it(
            'moves both with a line for each and leaves a fork of another dom'
          ) do
            run
          end
        end

        describe 'a parent with a removed fork' do
          let(:roster) { super().tap { |rows| rows['crow']['removed'] = true } }

          before { mock_moves(reed_line, crow_line) }

          it('moves both with a line for each') { run }
        end

        describe 'a parent with a fork that has no dom' do
          let(:tern) { { 'id' => 't1', 'parent' => 'reed', 'fork' => 'tern' } }
          let(:roster) { super().merge('tern' => tern) }
          let(:moved) { [reed, crow, target] }
          let(:target) { Target::MoveTarget.new('tern', 't1', 'fig') }

          before do
            mock_moves(reed_line, crow_line, 'moved tern: dom/fig🔴 → dom/plum🎳')
          end

          it('moves the fork too with a line for it') { run }
        end

        describe 'a parent and its fork in one set' do
          let(:set) { [reed, crow] }

          before { mock_moves(reed_line, crow_line) }

          it('moves each once with one line') { run }
        end

        describe 'a parent and its fork after a rename' do
          let(:pine) { Target::MoveTarget.new('pine', 'r1', 'fig') }
          let(:dew) { Target::MoveTarget.new(fork, 'd1', 'fig') }
          let(:set) { [pine] }
          let(:moved) { [pine, dew] }
          let(:fork) { 'pine ⑂ dew' }
          let(:roster) do
            {
              'pine' => { 'id' => 'r1', 'dom' => 'fig' },
              fork => { 'id' => 'd1', 'dom' => 'fig', 'parent' => 'pine' }
            }
          end

          before do
            mock_moves(
              'moved pine: dom/fig🔴 → dom/plum🎳',
              'moved pine ⑂ dew: dom/fig🔴 → dom/plum🎳'
            )
          end

          it('moves the fork by its new name') { run }
        end

        describe 'a fork that is its own parent' do
          let(:roster) do
            { 'reed' => { 'id' => 'r1', 'dom' => 'fig', 'parent' => 'reed' } }
          end
          let(:moved) { [reed] }

          before { mock_moves(reed_line) }

          it('moves it once with one line') { run }
        end
      end
    end
  end
end
