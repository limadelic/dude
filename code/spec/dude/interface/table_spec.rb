require_relative '../../spec_helper'
require_relative '../../../lib/dude/interface/table'

module Dude
  module Interface
    describe Table do
      let(:sut) { described_class.new(paths) }
      let(:paths) do
        { 'nags' => 'dudes/talk/loops/nag_list', 'ghost' => 'no/such_file' }
      end

      describe '#words' do
        it 'lists the words in order' do
          expect(sut.words).to eq(%w[nags ghost])
        end
      end

      describe '#key?' do
        it 'knows a listed word' do
          expect(sut.key?('nags')).to be true
        end

        it 'does not know an unlisted word' do
          expect(sut.key?('loops')).to be false
        end
      end

      describe '#[]' do
        it 'gives the class of the path' do
          expect(sut['nags'].name).to eq('Dude::Dudes::Talk::Loops::NagList')
        end

        it 'fails for an unlisted word' do
          expect { sut['loops'] }.to raise_error(KeyError)
        end
      end

      describe 'loading' do
        it 'requires nothing when built' do
          expect { described_class.new(paths) }.not_to raise_error
        end

        it 'requires the file at the first lookup' do
          expect { sut['ghost'] }.to raise_error(LoadError)
        end
      end
    end
  end
end
