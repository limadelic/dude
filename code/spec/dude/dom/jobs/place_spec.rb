require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dom/jobs/place'

module Dude
  module Dom
    module Jobs
      describe Place do
        describe '.inside?' do
          def inside(folder)
            described_class.inside?(folder, '/zoo')
          end

          it('takes a subfolder') { expect(inside('/zoo/sub')).to eq(true) }

          it('takes the root itself') { expect(inside('/zoo')).to eq(true) }

          it('skips a space sibling') { expect(inside('/zoo  🦁')).to eq(false) }

          it('skips a nil cwd') { expect(inside(nil)).to eq(false) }
        end

        describe '#of' do
          let(:sut) { described_class.new('/zoo🦁', '/zoo') }

          before { stub(files).exist? { false } }

          it('keeps the subfolder') do
            expect(sut.of('/zoo/sub')).to eq('/zoo🦁/sub')
          end

          it('gives nothing outside') { expect(sut.of('/elsewhere')).to be_nil }
        end
      end
    end
  end
end
