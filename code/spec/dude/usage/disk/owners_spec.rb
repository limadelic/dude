require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/usage/disk/owners'

module Dude
  module Usage
    module Disk
      describe Owners do
        let(:dudes) { { 'donny' => {}, 'walter' => { 'id' => 'abcd1234-ef' } } }
        let(:owners) { described_class.new(dudes) }

        context 'by the name of the folder past a row with no id' do
          before { dont_allow(Files).read }

          it('knows the dude without reading the state') do
            expect(owners.of('/fig/abcd1234')).to eq('walter')
          end
        end

        context 'with no state for the folder' do
          before { stub(Files).read { raise Files::Gone } }

          it('has none for others') do
            expect(owners.of('/fig/bowling12')).to eq('-')
          end

          it('has none for a short name') do
            expect(owners.of('/fig/abcd')).to eq('-')
          end
        end

        context 'with a folder named by the first session of a cleared dude' do
          let(:dudes) { { 'walter' => { 'id' => 'f00dcafe-now' } } }

          before do
            stub(Files).read('/fig/7d3e9a10/state.json') do
              '{"sessionId":"old","resumeSessionId":"f00dcafe-now"}'
            end
          end

          it('knows the dude by the resume session') do
            expect(owners.of('/fig/7d3e9a10')).to eq('walter')
          end
        end

        context 'with a row id equal to the first session of the folder' do
          let(:dudes) { { 'walter' => { 'id' => 'f00dcafe-old' } } }

          before do
            stub(Files).read('/fig/7d3e9a10/state.json') do
              '{"sessionId":"f00dcafe-old","resumeSessionId":"f00dcafe-now"}'
            end
          end

          it('knows the dude by the first session') do
            expect(owners.of('/fig/7d3e9a10')).to eq('walter')
          end
        end
      end
    end
  end
end
