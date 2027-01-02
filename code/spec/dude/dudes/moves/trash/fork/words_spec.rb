require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/dudes/moves/trash/fork/words'

module Dude
  module Dudes
    module Moves
      describe Trash::Fork::Words do
        let(:sut) { described_class.new('w1', 'otter', 'pine', nil, '/plum') }
        let(:source) { '/forks/w1/CLAUDE.md' }
        let(:target) { '/plum/CLAUDE.md' }

        before { stub(Env).forks { '/forks' } }

        describe 'with no words' do
          before do
            stub(Files).exist?(source) { false }
            dont_allow(Files).mv
            dont_allow(Bak).aside
          end

          it('moves nothing') { sut.move }

          it('sets nothing aside') { sut.aside }
        end

        describe 'with words' do
          before do
            stub(Files).exist?(source) { true }
            stub(Files).binread(target) { "You are otter.\nmy words\n" }
            mock(Files).mv(source, target).ordered
            mock(Files).write(target, "You are pine.\nmy words\n").ordered
          end

          it('moves the words in and names the new dude') { sut.move }
        end

        describe 'with a parent that has a non-ASCII name' do
          let(:sut) { described_class.new('w1', 'café', 'pine', nil, '/plum') }

          before do
            stub(Files).exist?(source) { true }
            stub(Files).mv(source, target)
            stub(Files).binread(target) { "You are café.\nmy words\n".b }
            mock(Files).write(target, "You are pine.\nmy words\n")
          end

          it('names the new dude in UTF-8') { sut.move }
        end

        describe 'with words that are not UTF-8' do
          before do
            stub(Files).exist?(source) { true }
            stub(Files).mv(source, target)
            stub(Files).binread(target) { "\xFF\n".b }
            dont_allow(Files).write
          end

          it('leaves the words as they are') { sut.move }
        end

        describe 'with words to set aside' do
          before do
            stub(Files).exist?(source) { true }
            mock(Bak).aside(target)
          end

          it('sets the home file aside') { sut.aside }
        end
      end
    end
  end
end
