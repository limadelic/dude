require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/aside/number'

module Dude
  module Dudes
    module Moves
      describe Aside::Number do
        let(:free) do
          described_class.new(registry, live, kit).free_name(name, held)
        end
        let(:registry) { Object.new }
        let(:live) { [{ 'name' => 'dude1' }] }
        let(:kit) { Object.new }
        let(:name) { 'dude' }
        let(:held) { [] }
        let(:row) { {} }
        let(:taken) { [] }
        let(:removed) { [] }

        before do
          stub(registry).removed { removed }
          stub(registry).removed_rows { { 'dude' => row } }
          stub(kit).taken?(anything, live) do |number, _live|
            taken.include?(number)
          end
          stub(Files).exist? { |path| path == '/fig/dude1' }
        end

        describe '#free_name' do
          it('gives the first number') { expect(free).to eq('dude1') }

          context 'when the number is taken' do
            let(:taken) { %w[dude1] }

            it('gives the next one') { expect(free).to eq('dude2') }

            context 'when the name has that number' do
              let(:name) { 'dude1' }

              it('counts up from it') { expect(free).to eq('dude2') }
            end
          end

          context 'when a removed dude has the number' do
            let(:removed) { %w[dude1] }

            it('gives the next one') { expect(free).to eq('dude2') }
          end

          context 'when the plan has the number' do
            let(:held) { %w[dude1] }

            it('gives the next one') { expect(free).to eq('dude2') }
          end

          context 'when the folder of the number is there' do
            let(:row) { { 'home' => '/fig/dude' } }

            it('gives the next one') { expect(free).to eq('dude2') }

            context 'when it asks for the path' do
              before { mock(Files).exist?('/fig/dude1') { true } }

              it('asks for the path') { expect(free).to eq('dude2') }
            end
          end

          context 'when the home of the name is given' do
            let(:number) { described_class.new(registry, live, kit) }
            let(:free) { number.free_name(name, held, '/fig/dude') }

            it('gives the next one') { expect(free).to eq('dude2') }
          end

          context 'when the name ends in a number of two digits' do
            let(:name) { 'dude10' }

            it('gives the first number of the base') do
              expect(free).to eq('dude1')
            end
          end

          context 'when the name has a digit inside' do
            let(:name) { 'd2ude' }

            it('keeps the digit') { expect(free).to eq('d2ude1') }
          end
        end
      end
    end
  end
end
