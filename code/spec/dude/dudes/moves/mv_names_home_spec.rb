require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/mv_names'
require_relative '../../../../lib/dude/dudes/moves/move_target'

module Dude
  module Dudes
    module Moves
      describe MvNames do
        let(:move) { MoveTarget.new('otter', 'o1', 'fig') }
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
          stub(Roster::Reader).new.with_no_args { loaded }
        end

        describe '.rename' do
          let(:yielded) { home }

          before do
            stub(Rename).new(dudes, new_name, registry, solos: {}) { rename }
            stub(rename).write { |&block| block.call(yielded) }
          end

          context 'when the home is the dude alone' do
            before do
              stub(Files).exist?(md) { true }
              stub(Files).exist?(local) { false }
              stub(Files).read(md, encoding: 'UTF-8') { "You are otter.\n" }
              mock(Files).write(md, "You are wren.\n")
            end

            it('retitles the files of the new home') { act }
          end

          context 'when another dude has the same home' do
            let(:yielded) { nil }

            before { dont_allow(Files).write }

            it('keeps the home that is shared, with no file written') { act }
          end

          context 'when a dude is renamed a second time' do
            let(:move) { MoveTarget.new('wren', 'o1', 'fig') }
            let(:new_name) { 'walt' }

            before do
              stub(Files).exist?(md) { true }
              stub(Files).exist?(local) { false }
              stub(Files).read(md, encoding: 'UTF-8') { "You are wren.\n" }
              mock(Files).write(md, "You are walt.\n")
            end

            it('retitles the files of the new home') { act }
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
