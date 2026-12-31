require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/key/section'

module Dude
  module Local
    module Key
      describe Section do
        let(:sut) { described_class.new(lines, name) }
        let(:name) { 'Locals' }
        let(:lines) { ["# Locals\n", "- a: x\n", "## Rulings\n", "- b: y\n"] }

        describe '.heading?' do
          it 'is true for a line of hashes and a space' do
            expect(described_class.heading?('## Rulings')).to be true
          end

          it 'is true for a bare hash line' do
            expect(described_class.heading?("#\n")).to be true
          end

          it 'is false for a hash glued to a word' do
            expect(described_class.heading?('#tag')).to be false
          end

          it 'is false for two hashes alone' do
            expect(described_class.heading?("##\n")).to be false
          end
        end

        describe '.headings' do
          let(:lines) { ["# A\n", "```\n", "# B\n", "```\n", "## C\n"] }
          let(:heads) { described_class.headings(lines) }

          it('skips the fenced headings') { expect(heads).to eq([0, 4]) }

          context 'when a fence never closes' do
            let(:lines) { ["# A\n", "  ```\n", "# B\n"] }

            it('keeps the heading below it') { expect(heads).to eq([0, 2]) }
          end

          context 'when a fence has four spaces' do
            let(:lines) { ["    ```\n", "# B\n", "```\n"] }

            it('reads the fence as plain') { expect(heads).to eq([1]) }
          end

          context 'when a backtick line has a backtick later' do
            let(:lines) { ["```x```\n", "# B\n"] }

            it('reads the line as plain') { expect(heads).to eq([1]) }
          end
        end

        describe '#start' do
          context 'when the name is in a code block' do
            let(:lines) { ["```\n", "# Locals\n", "```\n", "# Locals\n"] }

            it 'skips the fenced line' do
              expect(sut.start).to eq(3)
            end
          end

          context 'when the heading has trailing spaces' do
            let(:lines) { ["# Locals \n", "- a: x\n"] }

            it 'finds the heading' do
              expect(sut.start).to eq(0)
            end
          end

          context 'when the heading has two hashes' do
            let(:lines) { ["## Locals\n", "- a: x\n"] }

            it 'finds the heading' do
              expect(sut.start).to eq(0)
            end
          end

          context 'when the heading is missing' do
            let(:name) { 'Other' }

            it 'holds no start' do
              expect(sut.start).to be_nil
            end
          end

          context 'when a longer heading starts with the name' do
            let(:lines) { ["# Locals notes\n", "- a: x\n"] }

            it 'holds no start' do
              expect(sut.start).to be_nil
            end
          end

          context 'when a plain line has the name' do
            let(:lines) { ["Locals\n", "- a: x\n"] }

            it 'holds no start' do
              expect(sut.start).to be_nil
            end
          end
        end

        describe '#stop' do
          it 'stops at the next heading' do
            expect(sut.stop).to eq(2)
          end

          context 'when a bare hash line follows' do
            let(:lines) { ["# Locals\n", "- a: x\n", "#\n", "- b: y\n"] }

            it 'stops at the bare hash line' do
              expect(sut.stop).to eq(2)
            end
          end

          context 'when an indented hash line follows' do
            let(:lines) { ["# Locals\n", "- a: x\n", "  #\n", "- b: y\n"] }

            it 'runs past the indented hash line' do
              expect(sut.stop).to eq(4)
            end
          end

          context 'when a fenced heading is in the body' do
            let(:lines) do
              ["# Locals\n", "```\n", "# Other\n", "```\n", "- b: y\n"]
            end

            it 'runs past the fenced heading' do
              expect(sut.stop).to eq(5)
            end
          end

          context 'when no heading follows' do
            let(:lines) { ["# Locals\n", "- a: x\n"] }

            it 'stops at the end' do
              expect(sut.stop).to eq(2)
            end
          end
        end

        describe '#body' do
          it 'holds the rows under the heading' do
            expect(sut.body).to eq(1...2)
          end
        end
      end
    end
  end
end
