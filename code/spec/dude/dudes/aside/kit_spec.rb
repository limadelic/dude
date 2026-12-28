require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/aside'

module Dude
  module Dudes
    class Aside
      class Kit
        describe Kit do
          let(:sut) { described_class.new(registry, settings:) }
          let(:settings) { Object.new }
          let(:registry) { Object.new }
          let(:helper) { Object.new }
          let(:names) { Object.new }

          describe '#live' do
            before do
              stub(Loops).agents { helper }
              stub(helper).rows('--all') { ['row'] }
            end

            it('gives every session') { expect(sut.live).to eq(['row']) }
          end

          describe '#taken?' do
            let(:live) { ['row'] }

            before do
              stub(Birth).name_taken('fig', registry, live) { helper }
              mock(helper).call { true }
            end

            it('asks for the name') do
              expect(sut.taken?('fig', live)).to be(true)
            end
          end

          describe '#there?' do
            before { mock(files).exist?('/fig') { true } }

            it('asks for the path') { expect(sut.there?('/fig')).to be(true) }
          end

          describe '#move' do
            let(:dudes) { [Named.new('dude')] }
            let(:move) { sut.move('dude', 'fig') }

            before do
              stub(Moves).rename(dudes, 'fig', registry, settings:) do
                helper
              end
              mock(helper).shared_home? { true }.ordered
              mock(helper).call.ordered
            end

            it('renames him, tells of a shared home') do
              expect(move).to be(true)
            end
          end

          describe '#home' do
            before do
              mock(Moves).names_class { names }
              stub(names).removed_home('dude') { '/fig/dude' }
            end

            it('gives the removed home') do
              expect(sut.home('dude')).to eq('/fig/dude')
            end
          end

          describe '#retitle' do
            before do
              mock(Moves).mv_names('/fig/dude', 'dude', 'fig') { helper }
              mock(helper).call
            end

            it('retitles the home') { sut.retitle('/fig/dude', 'dude', 'fig') }
          end

          describe '#mark_was' do
            let(:marked) { sut.mark_was('fig', 'dude') }

            before do
              stub(Roster).new { helper }
              mock(helper).mark_was('fig', 'dude') { 'fig' }
            end

            it('writes the old name') { expect(marked).to eq('fig') }
          end
        end
      end
    end
  end
end
