require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/dom/jobs/place'

module Dude
  module Dudes
    module Dom
      module Jobs
        describe Place do
          describe '.inside?' do
            def inside(folder)
              described_class.inside?(folder, '/zoo')
            end

            let(:sibling) { inside('/zoo  🦁') }

            it('takes a subfolder') { expect(inside('/zoo/sub')).to eq(true) }

            it('takes the root itself') { expect(inside('/zoo')).to eq(true) }

            it('skips a space sibling') { expect(sibling).to eq(false) }

            it('skips a nil cwd') { expect(inside(nil)).to eq(false) }
          end

          describe '.inside? with the home as a link' do
            before do
              stub(Env).home { '/home/walter' }
              stub(Files).real('/home/walter') { '/real/walter' }
            end

            let(:sub) { '/real/walter/src' }

            def inside(folder)
              described_class.inside?(folder, '/real/walter')
            end

            it('takes the home') { expect(inside('/real/walter')).to eq(true) }

            it('skips a sub') { expect(inside(sub)).to eq(false) }
          end

          describe '#of' do
            let(:sut) { described_class.new('/zoo🦁', '/zoo') }
            let(:subfolder) { sut.of('/zoo/sub') }
            let(:outside) { sut.of('/elsewhere') }

            before { stub(Files).exist? { false } }

            it('keeps the subfolder') { expect(subfolder).to eq '/zoo🦁/sub' }

            it('gives nothing outside') { expect(outside).to be_nil }

            it('no path') { expect(Place.new('z', nil).of('/z')).to be_nil }
          end
        end
      end
    end
  end
end
