require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/index'

module Dude
  module Local
    describe Section::Index do
      let(:sut) { described_class.new(text) }
      let(:text) { "# Locals\n\n- pro: #{entry}\n" }

      describe '.local?' do
        it 'is false for plain words' do
          expect(described_class.local?('Pro work goes here.')).to be false
        end

        it 'is true for a path ending in md' do
          expect(described_class.local?('pro/CLAUDE.local.md')).to be true
        end

        it 'is false for a path not ending in md' do
          expect(described_class.local?('pro/notes.txt')).to be false
        end
      end

      describe '#locals' do
        context 'when the row is plain words' do
          let(:entry) { 'Pro work goes here.' }

          it 'holds no local' do
            expect(sut.locals).to eq({})
          end
        end

        context 'when the row is a path ending in md' do
          let(:entry) { 'pro/CLAUDE.local.md' }

          it 'holds the row' do
            expect(sut.locals).to eq('pro' => entry)
          end
        end
      end

      describe '#rows' do
        let(:text) { "# Locals\n\n- zoo.bob ⑂ pr (every fork): pr/x.md\n" }

        it('strips the note') { expect(sut.rows.keys).to eq(['zoo.bob ⑂ pr']) }

        context 'when the headings are Other, Locals and Notes' do
          let(:text) do
            "# Other\n\n- a: x\n\n# Locals\n\n- b: y\n\n" \
            "# Notes\n\n- c: z\n"
          end

          it('takes only the Locals row') { expect(sut.rows).to eq('b' => 'y') }
        end
      end

      describe '#key' do
        let(:text) { "# Locals\n\n- zoo.bob ⑂ <pr>: pr/CLAUDE.local.md\n" }

        it 'takes the row whose placeholder matches the name' do
          expect(sut.key(['zoo.bob ⑂ 1'])).to eq('zoo.bob ⑂ <pr>')
        end

        context 'when the row has a suffix after the placeholder' do
          let(:text) { "# Locals\n\n- zoo.bob ⑂ <pr>-x: pr/CLAUDE.local.md\n" }

          it 'holds no key when the name runs past the suffix' do
            expect(sut.key(['zoo.bob ⑂ 1-xy'])).to be_nil
          end
        end

        context 'when the row has no placeholder' do
          let(:text) { "# Locals\n\n- zoo.bob: pr/CLAUDE.local.md\n" }

          it('takes the bare row') do
            expect(sut.key(['zoo.bob'])).to eq('zoo.bob')
          end
        end

        context 'when a bare row and a placeholder row both match' do
          let(:text) do
            "# Locals\n\n- zoo.bob ⑂ <pr>: pr/CLAUDE.local.md\n" \
          "- zoo.bob: pr/CLAUDE.local.md\n"
          end
          let(:candidates) { ['zoo.bob ⑂ 1', 'zoo.bob'] }

          it('prefers the bare row') do
            expect(sut.key(candidates)).to eq 'zoo.bob'
          end
        end

        it 'holds no key when the placeholder part is empty' do
          expect(sut.key(['zoo.bob ⑂ '])).to be_nil
        end

        it 'holds no key when the dot in the row is another character' do
          expect(sut.key(['zooxbob ⑂ 1'])).to be_nil
        end
      end

      describe '#line' do
        let(:text) do
          "# Locals\n\n- zoo.bob ⑂ pr (every zoo.bob fork): " \
          "pr/CLAUDE.local.md\n"
        end

        it 'takes the line of the row whose note is stripped' do
          expect(sut.line('zoo.bob ⑂ pr')).to eq(3)
        end

        context 'when the row has no placeholder' do
          let(:text) { "# Locals\n\n- zoo.bob: pr/CLAUDE.local.md\n" }

          it('takes the bare row line') { expect(sut.line('zoo.bob')).to eq 3 }
        end

        context 'when a row with the same key is above the Locals heading' do
          let(:text) do
            "- zoo.bob: wrong.md\n# Locals\n\n- zoo.bob: pr/CLAUDE.local.md\n"
          end

          it('takes the section line') { expect(sut.line('zoo.bob')).to eq 4 }
        end
      end

      describe 'the Locals heading at either level' do
        let(:text) { "## Locals\n\n- zoo.bob ⑂ pr: pr/CLAUDE.local.md\n" }

        it 'holds the rows' do
          expect(sut.locals).to eq('zoo.bob ⑂ pr' => 'pr/CLAUDE.local.md')
        end

        it 'takes the line of the row' do
          expect(sut.line('zoo.bob ⑂ pr')).to eq(3)
        end
      end

      describe 'a section end that Locals also reads' do
        context 'when a bare hash line ends the Locals section' do
          let(:text) { "# Locals\n- a: x\n#\n- b: y\n" }

          it 'holds no local row after the hash line' do
            expect(sut.rows).to eq('a' => 'x')
          end
        end

        context 'when the Locals heading has a trailing space' do
          let(:text) { "# Locals \n- a: x\n## Rulings\n- b: y\n" }

          it 'holds only the Locals row as a row' do
            expect(sut.rows).to eq('a' => 'x')
          end
        end
      end
    end
  end
end
