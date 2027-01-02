require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/jobs/place'

module Dude
  module Dudes
    describe Dom::Jobs::Place do
      describe '.inside?' do
        def inside(folder)
          described_class.inside?(folder, '/zoo')
        end

        it('takes a subfolder') { expect(inside('/zoo/sub')).to eq(true) }

        it('takes the root itself') { expect(inside('/zoo')).to eq(true) }

        it('skips a space sibling') { expect(inside('/zoo  🦁')).to eq(false) }

        it('skips a nil cwd') { expect(inside(nil)).to eq(false) }
      end

      describe '.inside? with the home as a link' do
        before do
          stub(Env).home { '/home/walter' }
          stub(Files).real('/home/walter') { '/real/walter' }
        end

        def inside(folder)
          described_class.inside?(folder, '/real/walter')
        end

        it('takes the home') { expect(inside('/real/walter')).to eq(true) }

        it('skips a sub') { expect(inside('/real/walter/src')).to eq(false) }
      end

      describe '#of' do
        let(:sut) { described_class.new('/zoo🦁', '/zoo') }

        before { stub(Files).exist? { false } }

        it('keeps the subfolder') do
          expect(sut.of('/zoo/sub')).to eq('/zoo🦁/sub')
        end

        it('gives nothing outside') { expect(sut.of('/elsewhere')).to be_nil }
      end
    end
  end
end
