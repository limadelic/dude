require_relative '../../../../spec_helper'
require 'dude/interface/commands/notes/document'
require 'dude/local/path'

module Dude
  module Interface
    module Commands
      module Notes
        describe Document do
          let(:file) { '/fixture/CLAUDE.local.md' }
          let(:exists) { true }
          let(:content) { text }
          let(:text) { "# Local\n\n## Riley\n\nkeep it\n\n## Todo\n\n- one\n" }
          let(:riley) { "## Riley\n\nkeep it\n" }
          let(:no_nope) { 'no section named nope' }
          let(:cannot) { 'cannot read' }
          let(:no_riley) { 'no section named riley' }
          let(:source) { Local::Path.new(file) }
          let(:sut) { described_class.new(source, 'no local', cannot) }

          before do
            stub(Files).file?(file) { exists }
            stub(Files).binread(file) { content }
          end

          def exits(words, msg) = expect_abort(msg) { sut.run(words) }

          def found(words) = sut.found?(words)

          def whole(words) = sut.found?(words, whole: true)

          context 'with no words' do
            before { mock(Terminal).print(text) }

            it('prints the whole local') { sut.run([]) }
          end

          context 'with the riley section numbered' do
            let(:sut) do
              described_class.new(source, 'no local', cannot, numbered: true)
            end
            let(:text) { "## Riley\n\n- one\n\n| a |\n\n- two\n" }
            let(:numbered) { "## Riley\n\n1  one\n\n| a |\n\n2  two\n" }

            before { mock(Terminal).puts(numbered) }

            it('numbers the items through a table') { sut.run(%w[riley]) }
          end

          context 'with the riley section' do
            before { mock(Terminal).puts(riley) }

            it('prints one section') { sut.run(%w[riley]) }
            it('prints by part') { sut.run(%w[ril]) }
            it('prints by a middle part') { sut.run(%w[ley]) }
            it('prints in any case') { sut.run(%w[RILEY]) }
          end

          it('finds a section') { expect(found(%w[riley])).to be true }

          it('finds a part in any case') { expect(found(%w[RIL])).to be true }

          it('finds no part as a whole') { expect(whole(%w[ril])).to be false }

          it('finds no missing section') { expect(found(%w[nope])).to be false }

          it('aborts') { exits(%w[nope], no_nope) }

          context 'with a section taken' do
            it { expect(sut.take(%w[riley]).last.join).to eq "#{riley}\n" }
          end

          context 'with a title that is part of another' do
            let(:text) { "## Rule\n\nshort\n\n## Rules\n\nlong\n" }
            let(:short) { "## Rule\n\nshort\n" }

            before { mock(Terminal).puts(short) }

            it('prints the exact') { sut.run(%w[rule]) }
          end

          context 'with two sections that match' do
            let(:text) { "## Rules\n\n## Rulers\n" }
            let(:both) { 'more than one section named rule: Rules, Rulers' }

            it('aborts on two') { exits(%w[rule], both) }
            it('finds none of two') { expect(found(%w[rule])).to be false }
          end

          context 'with a section at the end and no newline' do
            let(:text) { "# Local\n\n## Riley\n\nkeep it" }

            before { mock(Terminal).puts("## Riley\n\nkeep it") }

            it('ends with newline') { sut.run(%w[riley]) }
          end

          context 'with a heading inside a fence' do
            let(:text) { "```\ncode\n## Riley\n```\n" }

            it('is not a section') { exits(%w[riley], no_riley) }
          end

          context 'with a section after a fence' do
            let(:text) { "```\n## Todo\n```\n\n## Riley\n\nkeep it\n" }

            before { mock(Terminal).puts(riley) }

            it('finds after a fence') { sut.run(%w[riley]) }
          end

          context 'with a fence mark inside a line' do
            let(:text) { "x ```\n## Riley\n\nkeep it\n" }

            before { mock(Terminal).puts(riley) }

            it('opens no fence') { sut.run(%w[riley]) }
          end

          context 'with an indented fence' do
            let(:text) { "  ```\n## Riley\n  ```\n\n## Todo\n" }

            it('opens an indented fence') { exits(%w[riley], no_riley) }
          end

          context 'with a tilde fence of three' do
            let(:text) { "~~~\n## Riley\n~~~\n\n## Todo\n" }

            it('opens a tilde fence') { exits(%w[riley], no_riley) }
          end

          context 'with an indented fence closed by its mark' do
            let(:text) { "  ```\n  code\n  ```\n\n## Riley\n\nkeep it\n" }

            before { mock(Terminal).puts(riley) }

            it('shows past a fence') { sut.run(%w[riley]) }
          end

          context 'with a line that ends in the mark' do
            let(:text) { "```\nend ```\n## Riley\n\nkeep it\n```\n" }

            let(:no_close) { exits(%w[riley], no_riley) }

            it('does not close on a mark at the end') { no_close }
          end

          context 'with a longer closing mark' do
            let(:text) { "```\ncode\n````\n\n## Riley\n\nkeep it\n" }

            before { mock(Terminal).puts(riley) }

            it('shows past long mark') { sut.run(%w[riley]) }
          end

          context 'with an emoji in a heading' do
            let(:content) { "# 🌊 Riley\n\nkeep it\n".b }
            let(:words) { ['🌊', 'Riley'] }

            before { mock(Terminal).puts(content) }

            it('finds an emoji heading') { sut.run(words) }
          end

          context 'with a bad byte in a title' do
            let(:content) { "## Rule\xFF\n\n## Rules\n".b }
            let(:bad) { "more than one section named rule: Rule\uFFFD, Rules" }

            let(:run_rule) { expect_abort(bad) { sut.run(%w[rule]) } }

            it('replaces a bad byte') { run_rule }
          end

          context 'with sub sections' do
            let(:text) { "# Top\n\n## Sub\n\nbody\n\n# Other\n\nx\n" }
            let(:top) { "# Top\n\n## Sub\n\nbody\n" }

            before { mock(Terminal).puts(top) }

            it('keeps the sub sections') { sut.run(%w[top]) }
          end

          context 'with several words' do
            let(:text) { "# Plan Mode\n\nx\n\n# Plan Notes\n\n# Mode Notes\n" }
            let(:mode) { "# Plan Mode\n\nx\n" }

            before { mock(Terminal).puts(mode) }

            it('joins the words') { sut.run(%w[plan mode]) }
          end

          context 'with a bad byte' do
            let(:content) { "# Bad\n\nBad byte: \xFF here.\n".b }

            before { mock(Terminal).puts(content) }

            it('prints it as it is') { sut.run(%w[bad]) }
          end

          context 'with a bad byte and an emoji' do
            let(:content) { "# Bad\n\nBad byte: \xFF here. 🌊\n".b }

            before { mock(Terminal).print(content) }

            it('prints the whole file') { sut.run([]) }
          end

          context 'with a fence inside a section' do
            let(:text) { "# Fenced\n\n```\n# not a heading\n```\n\n# After\n" }
            let(:fenced) { "# Fenced\n\n```\n# not a heading\n```\n" }

            before { mock(Terminal).puts(fenced) }

            it('keeps the fence') { sut.run(%w[fenced]) }
          end

          context 'with a fence closed by another mark' do
            let(:text) { "```\n~~~\n```\n\n# After\n\n- later\n" }
            let(:tail) { "# After\n\n- later\n" }

            before { mock(Terminal).puts(tail) }

            it('closes with same mark') { sut.run(%w[after]) }
          end

          context 'with a fence closed by a shorter mark' do
            let(:text) do
              "# Fenced\n\n````\n```\n# not a heading\n````\n\n# After\n"
            end
            let(:fenced) { "# Fenced\n\n````\n```\n# not a heading\n````\n" }

            before { mock(Terminal).puts(fenced) }

            it('needs a long mark') { sut.run(%w[fenced]) }
          end

          context 'with text after the closing mark' do
            let(:text) { "```\n```ruby\n# not a heading\n```\n" }
            let(:missing) { 'no section named not a heading' }

            it('does not close the fence') { exits(%w[not a heading], missing) }
          end

          context 'with items cut by number' do
            let(:text) do
              "# Top\n\n- one\n- two\n\n## Sub\n\n- three\n\n# Other\n"
            end
            let(:cut) { "# Top\n\n- two\n\n## Sub\n\n\n# Other\n" }
            let(:got) { sut.cut(%w[top], [3, 1]) }

            it('cuts by number in any order') { expect(got).to eq cut }
          end

          context 'with a bullet with rows cut' do
            let(:text) { "# Top\n\n- one\n  row\n- two\n" }
            let(:got) { sut.cut(%w[top], [1]) }

            it('cuts its rows too') { expect(got).to eq "# Top\n\n- two\n" }
          end

          context 'with a cut that is missing' do
            let(:text) { "# Top\n\n- one\n- two\n" }

            def cut_exits(words, numbers, msg)
              expect_abort(msg) { sut.cut(words, numbers) }
            end

            it('aborts on a missing number') do
              cut_exits(%w[top], [9], 'no item 9 in Top')
            end

            it('aborts on zero') { cut_exits(%w[top], [0], 'no item 0 in Top') }
            it('aborts on no section') { cut_exits(%w[nope], [1], no_nope) }
          end

          context 'with no file' do
            let(:exists) { false }

            it('says missing') { exits([], 'no local') }
            it('finds no riley') { expect(found(%w[riley])).to be false }

            it { expect_abort('no local') { sut.take(%w[riley]) } }
            it { expect_abort('no local') { sut.cut(%w[riley], [1]) } }
          end

          context 'with a file that cannot be read' do
            let(:content) { raise Files::Refused }

            it('says unreadable') { exits([], cannot) }
          end
        end
      end
    end
  end
end
