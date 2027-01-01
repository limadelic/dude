require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/dom/branch'

module Dude
  module Dudes
    module Dom
      describe Branch do
        let(:fork) { 'oak ⑂ sprout' }
        let(:feat) { 'fig ⑂ feat' }
        let(:dew) { 'fig ⑂ dew' }

        def named?(name, query) = Branch.fork_named?(name, query)

        describe '.parent' do
          it('gives the parent') { expect(Branch.parent(fork)).to eq('oak') }
          it('gives nil for a dom') do
            expect(Branch.parent('oak')).to be_nil
          end
        end

        describe '.fork?' do
          it('is true for a fork') { expect(Branch.fork?(fork)).to be true }
          it('is false for a dom') do
            expect(Branch.fork?('oak')).to be false
          end
        end

        describe '.fork_named?' do
          it('matches the full name') { expect(named?(fork, fork)).to be true }
          it('matches the label') { expect(named?(fork, 'sprout')).to be true }
          it('leaves out the parent') do
            expect(named?(fork, 'oak')).to be false
          end
          it('leaves out a dom') { expect(named?('oak', 'oak')).to be false }
          it('matches a label glob') { expect(named?(feat, 'fe*')).to be true }
          it('matches a full name glob') do
            expect(named?(feat, 'fig*')).to be true
          end
          it('leaves out a dew fork') { expect(named?(dew, 'fe*')).to be false }
        end

        describe '.label' do
          it('gives the label of a fork') do
            expect(Branch.label(fork)).to eq('sprout')
          end
          it('gives the name of a dom') do
            expect(Branch.label('oak')).to eq('oak')
          end
        end
      end
    end
  end
end
