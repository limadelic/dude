require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/fork_words'

module Dude
  module Dudes
    module Moves
      describe ForkWords do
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

        describe 'with words to set aside' do
          before { stub(Files).exist?(source) { true } }

          it('sets the home file aside') { mock(Bak).aside(target); sut.aside }
        end
      end
    end
  end
end
