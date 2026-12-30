require_relative '../../../spec_helper'
require 'dude/interface/pomo/order'

module Dude
  module Interface
    module Pomo
      describe Order do
        let(:sut) { described_class }

        {
          '' => 'work',
          'work' => 'work',
          'break' => 'break',
          '-sound break' => 'break',
          'break -msg' => 'break',
          'long break' => 'long break',
          'long break -msg' => 'long break'
        }.each do |words, label|
          it "takes '#{words}' as #{label}" do
            expect(sut.new(words.split).label).to eq label
          end
        end

        it 'keeps the flag order' do
          expect(sut.new(%w[-msg -sound]).flags).to eq %w[-msg -sound]
        end

        {
          '-sound break' => nil,
          '' => nil,
          '-gecko' => '-gecko',
          'sideways' => 'sideways'
        }.each do |words, unknown|
          it "finds #{unknown || 'no unknown word'} in '#{words}'" do
            expect(sut.new(words.split).unknown).to eq unknown
          end
        end

        {
          '' => 25,
          'break' => 5,
          'long break' => 15
        }.each do |words, minutes|
          it "gives the phase of #{minutes} minutes for '#{words}'" do
            expect(sut.new(words.split).phase.minutes).to eq minutes
          end
        end

        it 'gives no phase for sideways' do
          expect(sut.new(%w[sideways]).phase).to be_nil
        end

        let(:use) { 'Usage: dude pomo [work|break|long break] [-sound] [-msg]' }
        let(:error) { "pomo does not know sideways\n#{use}" }

        it 'gives the error with the usage' do
          expect(sut.new(%w[sideways]).error).to eq error
        end
      end
    end
  end
end
