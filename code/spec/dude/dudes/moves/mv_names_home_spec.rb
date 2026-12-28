require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/mv_names'
require_relative '../../../../lib/dude/helpers/target/move_target'

module Dude
  module Dudes
    module Moves
      describe MvNames do
        let(:move) do
          move_target('otter', 'o1', 'fig')
        end
        let(:dudes) { [move] }
        let(:new_name) { 'wren' }
        let(:home) { "/fig/#{new_name}" }
        let(:md) { "#{home}/CLAUDE.md" }
        let(:local) { "#{home}/CLAUDE.local.md" }
        let(:registry) { Object.new }
        let(:rows) { {} }
        let(:removed) { {} }
        let(:loaded) { Object.new }
        let(:rename) { Object.new }
        let(:act) { described_class.rename(dudes, new_name, registry) }

        before do
          stub(loaded).roster { rows }
          stub(loaded).removed_rows { removed }
          stub(Transcript).registry.with_no_args { loaded }
        end

        describe '.rename' do
          before do
            stub(rename).shared_home? { false }
            stub(Rename).new(dudes, new_name, registry) { rename }
            mock(rename).write { rows.store(new_name, { 'home' => home }) }
          end

          context 'when the home is the dude alone' do
            before do
              mock(loaded).load
              stub(files).exist?(md) { true }
              stub(files).exist?(local) { false }
              stub(files).read(md, encoding: 'UTF-8') { "You are otter.\n" }
              mock(files).write(md, "You are wren.\n")
            end

            it('gives the new name the home of the new name') { act }
          end

          context 'when another dude has the same home' do
            before do
              stub(rename).shared_home? { true }
              dont_allow(files).write
            end

            it('keeps the home that is shared, with no file written') { act }
          end

          context 'when a dude is renamed a second time' do
            let(:move) do
              move_target('wren', 'o1', 'fig')
            end
            let(:new_name) { 'walt' }

            before do
              mock(loaded).load
              stub(files).exist?(md) { true }
              stub(files).exist?(local) { false }
              stub(files).read(md, encoding: 'UTF-8') { "You are wren.\n" }
              mock(files).write(md, "You are walt.\n")
            end

            it('gives the new name the home of the new name') { act }
          end
        end

        describe '.removed_home' do
          let(:removed) { { 'walter' => { 'home' => '/fig/walter' } } }
          let(:gone) { described_class.removed_home('walter') }

          before { mock(loaded).load }

          it('gives the home of a removed dude') do
            expect(gone).to eq('/fig/walter')
          end
        end
      end
    end
  end
end
