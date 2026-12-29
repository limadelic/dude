require_relative '../../../spec_helper'
require 'dude/uninstall/dudes'

module Dude
  class Uninstall
    class Dudes
      describe Disk do
        let(:sut) { described_class.new('/h', '/f', mover) }
        let(:mover) { Object.new }
        let(:links) { [] }
        let(:there) { [] }

        before do
          stub(Files).symlink?('/h/dudes') { links.include?('/h/dudes') }
          stub(Files).symlink?('/h/ann') { links.include?('/h/ann') }
          stub(Files).exist?('/h/ann') { there.include?('/h/ann') }
        end

        describe '#linked?' do
          it('is false for a folder') { expect(sut.linked?).to be(false) }

          context 'with a link' do
            let(:links) { ['/h/dudes'] }

            it('is true') { expect(sut.linked?).to be(true) }
          end
        end

        describe '#absent?' do
          it('is true for no file') do
            expect(sut.absent?('/h/ann')).to be(true)
          end

          it('is false for no path') { expect(sut.absent?('')).to be(false) }

          context 'with a home' do
            let(:there) { ['/h/ann'] }

            it('is false for a home') do
              expect(sut.absent?('/h/ann')).to be(false)
            end
          end

          context 'with a broken link' do
            let(:links) { ['/h/ann'] }

            it('is false for a link') do
              expect(sut.absent?('/h/ann')).to be(false)
            end
          end
        end

        describe '#move' do
          before { mock(mover).move('/x/ann', '/f/dudes/ann') { :moved } }

          it('moves the home') do
            expect(sut.move('ann', '/x/ann')).to eq(:moved)
          end
        end

        describe '#tidy' do
          let(:empty) { true }
          let(:exist) { true }

          before do
            stub(Files).directory?('/h/dudes') { exist }
            stub(Files).empty?('/h/dudes') { empty }
          end

          context 'with an empty folder' do
            before { mock(Files).rmdir('/h/dudes') { :gone } }

            it('removes it') { expect(sut.tidy).to eq(:gone) }
          end

          context 'with something in it' do
            let(:empty) { false }

            it('keeps it') { expect(sut.tidy).to be_nil }
          end

          context 'with no folder' do
            let(:exist) { false }

            before { dont_allow(Files).rmdir }

            it('removes nothing with no folder') { expect(sut.tidy).to be_nil }
          end
        end

        context 'with the default mover' do
          let(:sut) { described_class.new('/h', '/f') }

          before { mock(Mover).move('/x', '/f/dudes/a') { :moved } }

          it('moves with Mover') { expect(sut.move('a', '/x')).to eq(:moved) }
        end
      end
    end
  end
end
