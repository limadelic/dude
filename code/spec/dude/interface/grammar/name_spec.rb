require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/grammar/name'

module Dude
  module Interface
    module Grammar
      describe Name do
        describe '.good?' do
          it 'takes a plain name' do
            expect(described_class.good?('lime')).to be(true)
          end

          it 'takes a name with a dot' do
            expect(described_class.good?('lime.birch')).to be(true)
          end

          it 'takes a fork name of two good parts' do
            expect(described_class.good?('lime ⑂ feat')).to be(true)
          end

          it 'refuses an empty name' do
            expect(described_class.good?('')).to be(false)
          end

          [
            'rob-in', 'robin*', 'rob in', 'lime ⑂', 'rob⑂in', 'rob@in',
            'lime ⑂ rob-in', 'lime ⑂ ', '-rm'
          ].each do |name|
            it "refuses the name #{name.inspect}" do
              expect(described_class.good?(name)).to be(false)
            end
          end

          %w[solo fork dom color].each do |word|
            it "refuses the keyword #{word}" do
              expect(described_class.good?(word)).to be(false)
            end
          end
        end
      end
    end
  end
end
