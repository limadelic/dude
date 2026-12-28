require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/dom'

module Dude
  module Dudes
    module Moves
      module Relocate
        describe Dom do
          let(:home) { '/h' }
          let(:path) { '/h/CLAUDE.md' }
          let(:name) { 'otter' }
          let(:old) { 'fig' }
          let(:to) { 'plum' }
          let(:exists) { true }
          let(:text) { "You are otter, a solo of fig.\nkeep me\n" }
          let(:out) { "You are otter, a solo of plum.\nkeep me\n" }
          let(:sut) { described_class.new(name, old, to, home) }

          before do
            stub(Files).file?(path) { exists }
            stub(Files).binread(path) { text }
          end

          def move = sut.call

          context 'with the old dom on the first line' do
            before { mock(Files).binwrite(path, out) }

            it('gives the first line the new dom and keeps the rest') { move }
          end

          context 'with a letter that is not ASCII in the old dom' do
            let(:old) { 'añ' }
            let(:text) { "You are otter, a solo of añ.\nkeep me\n".b }
            let(:out) { "You are otter, a solo of plum.\nkeep me\n".b }

            before { mock(Files).binwrite(path, out) }

            it('gives the first line the new dom from the binary file') { move }
          end

          context 'with a dude that has no dom' do
            let(:text) { "You are otter.\n" }
            let(:old) { nil }
            let(:out) { "You are otter, a solo of plum.\n" }

            before { mock(Files).binwrite(path, out) }

            it('adds the new dom') { move }
          end

          context 'with a first line of the new name' do
            let(:name) { 'wren' }
            let(:text) { "You are wren, a solo of fig.\n" }
            let(:out) { "You are wren, a solo of plum.\n" }

            before { mock(Files).binwrite(path, out) }

            it('gives the new name and the new dom to the first line') { move }
          end

          context 'with a first line that is not the old dom' do
            let(:text) { "You are otter, a fan of fig.\n" }

            before { dont_allow(Files).binwrite }

            it('keeps the first line') { move }
          end

          context 'with the old dom on a later line' do
            let(:text) { "keep me\nYou are otter, a solo of fig.\n" }

            before { dont_allow(Files).binwrite }

            it('keeps the text when the old dom is not on the first line') do
              move
            end
          end

          context 'with a first line of another name' do
            let(:text) { "You are wren, a solo of fig.\n" }

            before { dont_allow(Files).binwrite }

            it('keeps the first line') { move }
          end

          context 'with the line of another dude when wren moves' do
            let(:name) { 'wren' }
            let(:text) { "You are otter, a solo of fig.\n" }

            before { dont_allow(Files).binwrite }

            it('keeps the line of otter') { move }
          end

          context 'with a space after the dom' do
            let(:text) { "You are otter, a solo of fig. \n" }

            before { dont_allow(Files).binwrite }

            it('keeps the first line') { move }
          end

          context 'with a full name' do
            let(:name) { 'otter.fig' }
            let(:text) { "You are otter.fig, a solo of fig.\n" }
            let(:out) { "You are otter.fig, a solo of plum.\n" }

            before { mock(Files).binwrite(path, out) }

            it('writes the form that dude new writes') { move }
          end

          context 'with no CLAUDE.md' do
            let(:exists) { false }

            before { dont_allow(Files).binwrite }

            it('does nothing and raises no error') { move }
          end

          context 'with no home' do
            let(:home) { nil }

            before { dont_allow(Files).binwrite }

            it('does nothing with no home') { expect(move).to eq nil }
          end

          context 'with a CLAUDE.md that cannot be read' do
            let(:text) { raise Files::Refused }

            before do
              dont_allow(Files).binwrite
              mock(Terminal).puts("left: #{path}")
            end

            it('prints the path') { move }
          end

          context 'with no newline at the end of the file' do
            let(:text) { "You are otter, a solo of fig.\nno newline, é" }
            let(:out) { "You are otter, a solo of plum.\nno newline, é" }

            before { mock(Files).binwrite(path, out) }

            it('keeps the end of the file byte for byte') { move }
          end

          context 'with a move to no dom' do
            let(:to) { nil }
            let(:out) { "You are otter.\nkeep me\n" }

            before { mock(Files).binwrite(path, out) }

            it('takes the dom out of the dude') { move }
          end

          context 'with the lines that Home.files gives' do
            let(:text) { "You are otter, a solo of fig.\n" }
            let(:out) { "You are otter, a solo of plum.\n" }

            before do
              stub(Home).files('otter', 'fig') { { 'CLAUDE.md' => text } }
              stub(Home).files('otter', 'plum') { { 'CLAUDE.md' => out } }
              mock(Files).binwrite(path, out)
            end

            it('writes the first line that Home.files gives for each dom') do
              move
            end
          end

          context 'with a dude from the roster' do
            let(:dude) { Object.new }
            let(:out) { "You are otter, a solo of plum.\nkeep me\n" }

            before do
              stub(dude).name { 'otter' }
              stub(dude).dom { 'fig' }
              stub(MvNames).home_of('otter') { home }
              mock(Files).binwrite(path, out)
            end

            it('writes the file') { described_class.move(dude, 'plum') }
          end
        end
      end
    end
  end
end
